<%@ page language="java" contentType="text/html; charset=UTF-8"
         pageEncoding="UTF-8"%>
<%
    String user = (String) session.getAttribute("user");
    String role = (String) session.getAttribute("currentRole");

    if (user == null || role == null || !"admin".equals(role)) {
        response.sendRedirect("login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Admin Dashboard</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            background: #f5f7fb;
            margin: 0;
        }
        .navbar {
            background: #303f9f;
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
        .subtitle {
            color: #555;
        }
        .actions {
            margin-top: 25px;
            display: flex;
            gap: 15px;
            flex-wrap: wrap;
        }
        .btn {
            display: inline-block;
            padding: 10px 18px;
            background: #3f51b5;
            color: #fff;
            border-radius: 6px;
            text-decoration: none;
            font-weight: bold;
            font-size: 14px;
        }
        .btn:hover {
            background: #32408f;
        }
    </style>
</head>
<body>

<div class="navbar">
    <div>Auction House – Admin</div>
    <div>
        <a href="logout.jsp">Log out</a>
    </div>
</div>

<div class="container">
    <h2>Admin Dashboard</h2>
    <p class="subtitle">
        From here you can inspect users and monitor auctions.
    </p>

    <div class="actions">
        <a class="btn" href="adminPeopleView.jsp">People View</a>
        <a class="btn" href="listAuctions.jsp">All Auctions (user view)</a>
        <a class="btn" href="SalesReports.jsp">Sales Reports</a>
        <!-- later: alerts, reports, etc. -->
    </div>
</div>

</body>
</html>