<%@ page language="java" contentType="text/html; charset=UTF-8"
         pageEncoding="UTF-8"%>
<%
    // Protect this page: only customer reps can see it
    String user = (String) session.getAttribute("user");
    String role = (String) session.getAttribute("currentRole");
    if (user == null || !"customer_rep".equals(role)) {
        response.sendRedirect("login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Customer Rep Dashboard</title>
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
        .subtitle {
            color: #555;
            margin-bottom: 25px;
        }
        .card-row {
            display: flex;
            flex-wrap: wrap;
            gap: 20px;
        }
        .card {
            background: #fff;
            border-radius: 8px;
            padding: 20px;
            box-shadow: 0 3px 8px rgba(0,0,0,0.07);
            min-width: 220px;
            max-width: 260px;
        }
        .card h3 {
            margin-top: 0;
        }
        .card p {
            color: #666;
            font-size: 14px;
        }
        .card a {
            display: inline-block;
            margin-top: 8px;
            padding: 8px 12px;
            background: #3f51b5;
            color: white;
            text-decoration: none;
            border-radius: 4px;
            font-size: 13px;
        }
        .card a:hover {
            background: #32408f;
        }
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
    <h2>Welcome, <%= user %>!</h2>

    <div class="card-row">
        <div class="card">
            <h3>Manage Auctions</h3>
            <p>View and manage all auctions, including removing illegal bids or auctions.</p>
            <a href="customerRepListAuctionsView.jsp">View Auctions</a>
        </div>
        <div class="card">
            <h3>Answer Questions</h3>
            <p>Reply to pending user inquiries and manage Q&A.</p>
            <a href="customerRepQuestionsView.jsp">View Questions</a>
        </div>
        <div class="card">
            <h3>Manage People</h3>
            <p>Edit or delete user accounts.</p>
            <a href="customerRepPeopleView.jsp">Manage Users</a>
        </div>
    </div>
</div>

</body>
</html>