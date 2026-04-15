<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" import="java.sql.*" %>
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
    String user = (String) session.getAttribute("user");
    String role = (String) session.getAttribute("currentRole");
    if (user == null || !"customer_rep".equals(role)) { response.sendRedirect("login.jsp"); return; }
    String query = request.getParameter("q");
    String sort = request.getParameter("sort"); // answered/notanswered/all
    if (sort == null) sort = "notanswered";
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Questions - Customer Rep</title>
    <style>
        body { font-family: Arial, sans-serif; background: #f5f7fb; margin: 0; }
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
        .container { padding: 30px 40px; }
        .filter-row { display:block; width:100%; margin-bottom:16px; }
        .controls-inner { display:flex; gap:8px; align-items:center; flex-wrap:nowrap; width:100%; overflow-x:auto; }
        .controls-inner > * { flex:0 0 auto; }
        #searchInput { padding:6px 8px; border-radius:4px; border:1px solid #ccc; font-size:13px; flex:1 1 420px; min-width:160px; }
        .controls-inner select, .controls-inner label { padding:6px 8px; border-radius:4px; border:1px solid #ccc; font-size:13px; background:#fff; }
        .controls-inner button { padding:6px 8px; border-radius:4px; border:1px solid #ccc; font-size:13px; background:#fff; }
        @media (max-width:380px) {
            .controls-inner { flex-direction:column; align-items:stretch; overflow-x:visible; }
            #searchInput { width:100%; }
            .controls-inner select, .controls-inner button { width:100%; }
        }
        .qa-item { background: white; padding: 15px; margin-bottom: 10px; border-radius: 5px; box-shadow: 0 2px 4px rgba(0,0,0,0.05); }
        .question { font-weight: bold; color: #333; }
        .answer { color: #555; margin-top: 5px; font-style: italic; }
        .status { font-size: 12px; color: #888; }
        .response-form { margin-top: 10px; }
        textarea { width: 100%; padding: 8px; margin-top: 5px; border: 1px solid #ccc; border-radius: 4px; }
        .btn { padding: 5px 10px; background: #3f51b5; color: white; border: none; border-radius: 4px; cursor: pointer; text-decoration: none; font-size: 12px; }
        .btn:hover { background: #32408f; }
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
    <h2>Customer Support Q&A</h2>
    <a href="customerRepDashboard.jsp" class="btn" style="margin-bottom: 10px;">Back to Dashboard</a>
<br/>
<br/>


    <div class="filter-row">
        <form method="get" style="width:100%;" id="filterForm">
            <div class="controls-inner">
                <label for="searchInput" style="font-size:13px;">Search:</label>
                <input type="text" id="searchInput" name="q" placeholder="Search questions..." value="<%= escapeHtml(query!=null?query:"") %>">
                <select name="sort" id="filterSelect" onchange="document.getElementById('filterForm').submit();">
                    <option value="all" <%= "all".equals(sort) ? "selected" : "" %>>All</option>
                    <option value="answered" <%= "answered".equals(sort) ? "selected" : "" %>>Answered</option>
                    <option value="notanswered" <%= "notanswered".equals(sort) ? "selected" : "" %>>Not Answered</option>
                </select>
            </div>
        </form>
    </div>

    <h3>Questions</h3>
    <%
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);

        String sql = "SELECT t.T_ID, t.title, t.description, t.response, t.status, e.user_name FROM ticketanswers t JOIN end_user e ON t.E_U_ID = e.E_U_ID";
        if (query != null && !query.isEmpty()) {
            sql += " WHERE (t.title LIKE ? OR t.description LIKE ? OR t.response LIKE ?)";
        }
        if ("answered".equals(sort)) {
            sql += (query != null && !query.isEmpty() ? " AND" : " WHERE") + " t.status = 'Closed'";
        } else if ("notanswered".equals(sort)) {
            sql += (query != null && !query.isEmpty() ? " AND" : " WHERE") + " t.status = 'Open'";
        }
        sql += " ORDER BY t.T_ID DESC";

        PreparedStatement ps = con.prepareStatement(sql);
        int idx = 1;
        if (query != null && !query.isEmpty()) {
            ps.setString(idx++, "%" + query + "%");
            ps.setString(idx++, "%" + query + "%");
            ps.setString(idx++, "%" + query + "%");
        }
        ResultSet rs = ps.executeQuery();
        boolean hasQ = false;
        while(rs.next()){
            hasQ = true;
            int tId = rs.getInt("T_ID");
            String status = rs.getString("status");
            String resp = rs.getString("response");
            %>
            <div class="qa-item">
                <div class="question">Q (<%= rs.getString("user_name") %>): <%= rs.getString("title") %> - <%= rs.getString("description") %></div>
                <div class="answer">A: <%= resp != null ? resp : "Pending" %></div>
                <div class="status">Status: <%= status %></div>
                <% if ("Open".equals(status)) { %>
                <div class="response-form">
                    <form action="updateResponse.jsp" method="post">
                        <input type="hidden" name="tId" value="<%= tId %>">
                        <textarea name="answer" rows="3" placeholder="Enter response..."></textarea>
                        <button type="submit" class="btn">Submit Response</button>
                    </form>
                </div>
                <% } %>
            </div>
            <%
        }
        if(!hasQ) out.println("<p>No questions found.</p>");
        con.close();
    } catch(Exception e) { out.println("Error: " + e.getMessage()); }
    %>
</div>

<script>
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
                    if (filterForm) filterForm.submit();
                }, 300);
            });
        }
    });
</script>

</body>
</html>