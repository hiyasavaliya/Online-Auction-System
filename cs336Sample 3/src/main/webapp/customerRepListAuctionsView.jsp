<%@ page language="java" contentType="text/html; charset=UTF-8"
         pageEncoding="UTF-8" import="java.sql.*" %>
<%@ include file="dbconfig.jspf" %>

<%-- Small HTML escape helper --%>
<%!
    public static String escapeHtml(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }
%>

<%
    // Only customer reps can see this
    String user = (String) session.getAttribute("user");
    String role = (String) session.getAttribute("currentRole");
    if (user == null || !"customer_rep".equals(role)) {
        response.sendRedirect("login.jsp");
        return;
    }

    // Read parameters from GET form
    String mode = request.getParameter("mode"); // all/title/author/language/seller/type/bid/endtime
    String q = request.getParameter("q");
    String sort = request.getParameter("sort");
    String dir = request.getParameter("dir"); // asc or desc
    String status = request.getParameter("status"); // open/closed/all

    // Defaults
    if (mode == null) mode = "all";
    if (q == null) q = "";
    if (sort == null) sort = "end";
    if (dir == null) dir = "desc";
    if (status == null) status = "all";

    // Whitelist sort -> map to column
    String orderBy;
    if ("title".equals(sort)) {
        orderBy = "p.name";
    } else if ("author".equals(sort)) {
        orderBy = "p.author";
    } else if ("language".equals(sort)) {
        orderBy = "p.language";
    } else if ("type".equals(sort)) {
        orderBy = "type";
    } else if ("seller".equals(sort)) {
        orderBy = "e.user_name";
    } else if ("bid".equals(sort)) {
        orderBy = "a.current_bid";
    } else if ("endtime".equals(sort)) {
        orderBy = "a.end_datetime";
    } else {
        orderBy = "a.end_datetime";
        sort = "endtime";
    }

    // Whitelist direction
    String orderDir = "DESC";
    if ("asc".equalsIgnoreCase(dir)) orderDir = "ASC";

    Connection con = null;
    PreparedStatement ps = null;
    ResultSet rs = null;
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>All Auctions - Customer Rep</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            background: #f5f7fb;
            margin: 0;
        }
        .navbar {
            background: #3f51b5;
            color: white;
            padding: 12px 24px;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        .navbar a {
            color: white;
            text-decoration: none;
            margin-left: 15px;
            font-weight: bold;
        }
        .container {
            padding: 30px 40px;
        }
        h2 {
            margin-top: 0;
        }
        .toolbar {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin-bottom: 15px;
            gap: 12px;
            flex-wrap: wrap;
        }
        .left-tools {
            font-size: 13px;
        }
        .right-tools {
            display: flex;
            align-items: center;
            gap: 10px;
            flex-wrap: wrap;
        }
        .btn {
            display: inline-block;
            padding: 5px 10px;
            background: #3f51b5;
            color: #fff;
            border-radius: 4px;
            text-decoration: none;
            font-size: 12px;
            border: none;
            cursor: pointer;
        }
        .btn:hover { background: #32408f; }
        .btn-danger {
            background: #f44336;
        }
        .btn-danger:hover { background: #d32f2f; }

        .filter-row { display:block; width:100%; margin-bottom:16px; }
        .controls-inner { display:flex; gap:8px; align-items:center; flex-wrap:nowrap; width:100%; overflow-x:auto; }
        .controls-inner > * { flex:0 0 auto; }
        #searchInput { padding:6px 8px; border-radius:4px; border:1px solid #ccc; font-size:13px; flex:1 1 420px; min-width:160px; }
        .controls-inner select, .controls-inner label { padding:6px 8px; border-radius:4px; border:1px solid #ccc; font-size:13px; background:#fff; }

        @media (max-width:380px) {
            .controls-inner { flex-direction:column; align-items:stretch; overflow-x:visible; }
            #searchInput { width:100%; }
            .controls-inner select, .controls-inner button { width:100%; }
        }

        table { width:100%; border-collapse:collapse; background:white; box-shadow:0 3px 8px rgba(0,0,0,0.07); }
        th, td {
            padding: 10px 12px;
            border-bottom: 1px solid #eee;
            font-size: 14px;
        }
        th {
            background: #f0f1f8;
            text-align: left;
        }
        tr:hover {
            background: #fafafa;
        }
        .btn-link {
            display: inline-block;
            padding: 5px 10px;
            background: #3f51b5;
            border-radius: 4px;
            color: white;
            text-decoration: none;
            font-size: 12px;
        }
        .btn-link:hover {
            background: #32408f;
        }
        .no-results {
            padding: 12px;
            font-size: 14px;
            color: #666;
        }
        .message { padding: 8px 12px; border-radius: 4px; margin-bottom: 15px; font-size: 13px; }
        .message.ok { background: #e6ffe6; color: #006400; }
        .message.err { background: #ffe6e6; color: #b00020; }
    </style>
</head>
<body>

<div class="navbar">
    <div>Auction House - Customer Rep</div>
    <div>
        Logged in as <strong><%= user %></strong>
        <a href="logout.jsp">Log out</a>
    </div>
</div>

<div class="container">
    <h2>All Auctions</h2>

    <a href="customerRepDashboard.jsp" class="btn" style="float: left; margin-bottom: 20px;">Back to Dashboard</a>

    <br>


    <!-- Filter row -->
    <div class="filter-row">
        <form action="customerRepListAuctionsView.jsp" method="get" id="filterForm" class="filter-controls" style="width:100%;">
            <div class="controls-inner">
                 <label for="modeSelect" style="font-size:13px;">Search:</label>
                 <select name="mode" id="modeSelect" onchange="document.getElementById('filterForm').submit();">
                    <option value="all"      <%= "all".equals(mode) ? "selected" : "" %>>All fields</option>
                    <option value="title"    <%= "title".equals(mode) ? "selected" : "" %>>Title</option>
                    <option value="author"   <%= "author".equals(mode) ? "selected" : "" %>>Author</option>
                    <option value="language" <%= "language".equals(mode) ? "selected" : "" %>>Language</option>
                    <option value="type"     <%= "type".equals(mode) ? "selected" : "" %>>Type</option>
                    <option value="bid"      <%= "bid".equals(mode) ? "selected" : "" %>>Current Bid</option>
                    <option value="seller"   <%= "seller".equals(mode) ? "selected" : "" %>>Seller</option>
                </select>

                <input type="text" id="searchInput" name="q" value="<%= escapeHtml(q) %>" placeholder="Type to search (press Enter)" onkeydown="if(event.key === 'Enter'){document.getElementById('filterForm').submit();}">

                <label for="sortSelect" style="font-size:13px;">Sort:</label>
                <select name="sort" id="sortSelect" onchange="document.getElementById('filterForm').submit();">
                    <option value="endtime" <%= "endtime".equals(sort) ? "selected" : "" %>>End time</option>
                    <option value="bid"     <%= "bid".equals(sort) ? "selected" : "" %>>Current bid</option>
                    <option value="title"   <%= "title".equals(sort) ? "selected" : "" %>>Title</option>
                    <option value="author"  <%= "author".equals(sort) ? "selected" : "" %>>Author</option>
                    <option value="language"<%= "language".equals(sort) ? "selected" : "" %>>Language</option>
                    <option value="type"    <%= "type".equals(sort) ? "selected" : "" %>>Type</option>
                    <option value="seller"  <%= "seller".equals(sort) ? "selected" : "" %>>Seller</option>
                </select>

                <select name="dir" id="dirSelect" onchange="document.getElementById('filterForm').submit();">
                    <option value="desc" <%= "desc".equalsIgnoreCase(dir) ? "selected" : "" %>>Descending</option>
                    <option value="asc"  <%= "asc".equalsIgnoreCase(dir) ? "selected" : "" %>>Ascending</option>
                </select>

                <select name="status" id="statusSelect" onchange="document.getElementById('filterForm').submit();">
                    <option value="open"   <%= "open".equals(status) ? "selected" : "" %>>Open auctions</option>
                    <option value="closed" <%= "closed".equals(status) ? "selected" : "" %>>Closed auctions</option>
                    <option value="all"    <%= "all".equals(status) ? "selected" : "" %>>All auctions</option>
                </select>
            </div>
        </form>
    </div>

    <br>
<%
    String msg = request.getParameter("msg");
    if ("removed".equals(msg)) {
%>
    <div class="message ok">Auction removed successfully.</div>
<%
    } else if ("error".equals(request.getParameter("error"))) {
%>
    <div class="message err">Error removing auction.</div>
<%
    }
%>

    <table id="auctionTable">
        <thead>
        <tr>
            <th>Book</th>
            <th>Author</th>
            <th>Language</th>
            <th>Type</th>
            <th>Current Bid</th>
            <th>Ends</th>
            <th>Seller</th>
            <th>Action</th>
            <th>Remove</th>
        </tr>
        </thead>
        <tbody>
<%
    boolean hasRows = false;
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);

        StringBuilder sql = new StringBuilder();
        sql.append("SELECT a.AUC_ID, a.current_bid, a.end_datetime, ");
        sql.append("       CASE ");
        sql.append("           WHEN n.P_ID IS NOT NULL THEN 'Novel' ");
        sql.append("           WHEN c.P_ID IS NOT NULL THEN 'Comic' ");
        sql.append("           WHEN t.P_ID IS NOT NULL THEN 'Textbook' ");
        sql.append("           ELSE 'Unknown' ");
        sql.append("       END AS type, ");
        sql.append("       p.name AS book_name, p.author, p.language, ");
        sql.append("       e.user_name AS seller_name ");
        sql.append("FROM auction a ");
        sql.append("JOIN productbook p ON a.P_ID = p.P_ID ");
        sql.append("LEFT JOIN novel n ON p.P_ID = n.P_ID ");
        sql.append("LEFT JOIN comic c ON p.P_ID = c.P_ID ");
        sql.append("LEFT JOIN textbook t ON p.P_ID = t.P_ID ");
        sql.append("JOIN end_user e ON a.E_U_ID = e.E_U_ID ");
        sql.append("WHERE 1=1 ");

        // Status filter
        if ("open".equals(status)) {
            sql.append(" AND a.end_datetime > NOW() ");
        } else if ("closed".equals(status)) {
            sql.append(" AND a.end_datetime <= NOW() ");
        }

        // Search filter
        boolean hasQuery = q != null && q.trim().length() > 0;
        if (hasQuery) {
            String likeParam = "%" + q.trim().toLowerCase() + "%";
            String typeCase = "CASE WHEN n.P_ID IS NOT NULL THEN 'novel' WHEN c.P_ID IS NOT NULL THEN 'comic' WHEN t.P_ID IS NOT NULL THEN 'textbook' ELSE 'unknown' END";
            if ("title".equals(mode)) {
                sql.append(" AND LOWER(p.name) LIKE ? ");
            } else if ("author".equals(mode)) {
                sql.append(" AND LOWER(p.author) LIKE ? ");
            } else if ("language".equals(mode)) {
                sql.append(" AND LOWER(p.language) LIKE ? ");
            } else if ("seller".equals(mode)) {
                sql.append(" AND LOWER(e.user_name) LIKE ? ");
            } else if ("type".equals(mode)) {
                sql.append(" AND LOWER(").append(typeCase).append(") LIKE ? ");
            } else if ("bid".equals(mode)) {
                sql.append(" AND CAST(a.current_bid AS CHAR) LIKE ? ");
            } else {
                sql.append(" AND (LOWER(p.name) LIKE ? OR LOWER(p.author) LIKE ? OR LOWER(p.language) LIKE ? OR LOWER(e.user_name) LIKE ? OR LOWER(").append(typeCase).append(") LIKE ? OR CAST(a.current_bid AS CHAR) LIKE ?) ");
            }
        }

        // ORDER BY
        sql.append(" ORDER BY ").append(orderBy).append(" ").append(orderDir);

        ps = con.prepareStatement(sql.toString());

        int idx = 1;
        if (hasQuery) {
            String likeParam = "%" + q.trim().toLowerCase() + "%";
            if ("title".equals(mode) || "author".equals(mode) || "language".equals(mode) || "seller".equals(mode) || "type".equals(mode) || "bid".equals(mode)) {
                ps.setString(idx++, likeParam);
            } else {
                ps.setString(idx++, likeParam);
                ps.setString(idx++, likeParam);
                ps.setString(idx++, likeParam);
                ps.setString(idx++, likeParam);
                ps.setString(idx++, likeParam);
            }
        }

        rs = ps.executeQuery();
        while (rs.next()) {
            hasRows = true;
            int aucId = rs.getInt("AUC_ID");
%>
        <tr>
            <td><%= escapeHtml(rs.getString("book_name")) %></td>
            <td><%= escapeHtml(rs.getString("author")) %></td>
            <td><%= escapeHtml(rs.getString("language")) %></td>
            <td><%= escapeHtml(rs.getString("type")) %></td>
            <td>$<%= rs.getBigDecimal("current_bid") %></td>
            <td><%= rs.getTimestamp("end_datetime") %></td>
            <td><%= escapeHtml(rs.getString("seller_name")) %></td>
            <td>
                <a class="btn-link" href="customerRepViewAuction.jsp?aucId=<%=aucId%>">View</a>
            </td>
            <td>
                <form action="removeAuction.jsp" method="post" style="display:inline;">
                    <input type="hidden" name="aucId" value="<%=aucId%>">
                    <input type="hidden" name="mode" value="<%= mode %>">
                    <input type="hidden" name="q" value="<%= q %>">
                    <input type="hidden" name="sort" value="<%= sort %>">
                    <input type="hidden" name="dir" value="<%= dir %>">
                    <input type="hidden" name="status" value="<%= status %>">
                    <button type="submit" class="btn btn-danger">Remove</button>
                </form>
            </td>
        </tr>
<%
        }
        if (!hasRows) {
%>
        <tr>
            <td colspan="9" class="no-results">No auctions found.</td>
        </tr>
<%
        }
    } catch (Exception e) {
        e.printStackTrace();
%>
        <tr>
            <td colspan="9" class="no-results">Error loading auctions: <%= e.getMessage() %></td>
        </tr>
<%
    } finally {
        try { if (rs != null) rs.close(); } catch (Exception ignore) {}
        try { if (ps != null) ps.close(); } catch (Exception ignore) {}
        try { if (con != null) con.close(); } catch (Exception ignore) {}
    }
%>
        </tbody>
    </table>
</div>

<script>
    // Minimal client-side: focus selects text
    document.addEventListener("DOMContentLoaded", function () {
        const searchInput = document.getElementById("searchInput");
        const filterForm = document.getElementById('filterForm');

        // If there's an existing query value (from the server), focus the input and put the caret at the end
        if (searchInput) {
            const val = searchInput.value || "";
            searchInput.focus();
            try {
                searchInput.setSelectionRange(val.length, val.length);
            } catch (err) {}
        }

        // Debounced submit while typing
        if (searchInput) {
            let debounceTimer = null;
            searchInput.addEventListener('input', function () {
                clearTimeout(debounceTimer);
                const self = this;
                debounceTimer = setTimeout(() => {
                    const val = self.value.trim();
                    if (val === '') {
                        const modeSelect = document.getElementById('modeSelect');
                        if (modeSelect) modeSelect.value = 'all';
                        const statusSelect = document.getElementById('statusSelect');
                        if (statusSelect) statusSelect.value = 'all';
                    }
                    if (filterForm) filterForm.submit();
                }, 300);
            });
        }
    });
</script>

<script>
    // Hide success message after 5 seconds
    setTimeout(function() {
        var msg = document.querySelector('.message');
        if (msg) {
            msg.style.display = 'none';
        }
    }, 5000);
</script>

</body>
</html>