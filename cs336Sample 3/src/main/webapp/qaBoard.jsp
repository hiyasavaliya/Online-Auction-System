<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" import="java.sql.*" %>
<%@ include file="dbconfig.jspf" %>
<%
    String user = (String) session.getAttribute("user");
    if (user == null) { response.sendRedirect("login.jsp"); return; }
    String query = request.getParameter("q");
    String filter = request.getParameter("filter");
    if (filter == null || filter.isEmpty()) {
        filter = "answered"; // Default to answered questions
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Q&A Support</title>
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
        .form-box { background: #e3f2fd; padding: 20px; border-radius: 8px; margin-top: 30px; }
        input[type="text"], textarea { width: 100%; padding: 8px; margin-top: 5px; border: 1px solid #ccc; border-radius: 4px; }
        button { margin-top: 10px; padding: 10px 15px; background: #3f51b5; color: white; border: none; border-radius: 4px; cursor: pointer; }
        button:hover { background: #32408f; }
    </style>
</head>
<body>
<div class="navbar">
    <div>Auction House</div>
    <div>
        Logged in as <strong><%= user %></strong>
        <a href="success.jsp">Dashboard</a>
        <a href="logout.jsp">Log out</a>
    </div>
</div>
<div class="container">
    <h2>Customer Support Q&A</h2>
    <a href="success.jsp" style="display: inline-block; margin-bottom: 15px; padding: 8px 14px; background: #3f51b5; color: white; text-decoration: none; border-radius: 4px; font-weight: bold;">Back to Dashboard</a>

    <div class="filter-row">
        <form method="get" style="width:100%;" id="filterForm">
            <div class="controls-inner">
                <label for="searchInput" style="font-size:13px;">Search:</label>
                <input type="text" id="searchInput" name="q" placeholder="Search questions..." value="<%= query!=null?query:"" %>">
                <select name="filter" id="filterSelect" onchange="document.getElementById('filterForm').submit();">
                    <option value="answered" <%= "answered".equals(filter) ? "selected" : "" %>>Answered</option>
                    <option value="unanswered" <%= "unanswered".equals(filter) ? "selected" : "" %>>Unanswered</option>
                    <option value="all" <%= "all".equals(filter) ? "selected" : "" %>>All</option>
                </select>
            </div>
        </form>
    </div>

    <h3>Questions and Answers</h3>
    <%
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);

        String sql = "SELECT t.title, t.description, t.response, t.status, e.user_name FROM ticketanswers t JOIN end_user e ON t.E_U_ID = e.E_U_ID WHERE 1=1";
        
        // Add filter condition
        if ("answered".equals(filter)) {
            sql += " AND t.response IS NOT NULL AND t.response != ''";
        } else if ("unanswered".equals(filter)) {
            sql += " AND (t.response IS NULL OR t.response = '')";
        }
        
        if (query != null && !query.isEmpty()) {
            sql += " AND (t.title LIKE ? OR t.description LIKE ? OR t.response LIKE ?)";
        }
        sql += " ORDER BY t.T_ID DESC";
        
        PreparedStatement ps = con.prepareStatement(sql);
        if (query != null && !query.isEmpty()) {
            ps.setString(1, "%" + query + "%");
            ps.setString(2, "%" + query + "%");
            ps.setString(3, "%" + query + "%");
        }
        ResultSet rs = ps.executeQuery();
        boolean hasQ = false;
        while(rs.next()){
            hasQ = true;
            String status = rs.getString("status");
            %>
            <div class="qa-item">
                <div class="question">Q (<%= rs.getString("user_name") %>): <%= rs.getString("title") %> - <%= rs.getString("description") %></div>
                <div class="answer">A: <%= rs.getString("response") != null ? rs.getString("response") : "Pending" %></div>
                <div class="status">Status: <%= status %></div>
            </div>
            <%
        }
        if(!hasQ) out.println("<p>No questions found.</p>");
        con.close();
    } catch(Exception e) { out.println("Error: " + e.getMessage()); }
    %>

    <div class="form-box">
        <h3>Ask a Question</h3>
        <form action="saveQuestion.jsp" method="post">
            <label>Title:</label>
            <input type="text" name="title" required>
            <label>Description:</label>
            <textarea name="description" required rows="3"></textarea>
            <button type="submit">Submit Question</button>
        </form>
    </div>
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