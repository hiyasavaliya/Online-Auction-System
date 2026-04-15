<%@ page language="java" contentType="text/html; charset=UTF-8"
         pageEncoding="UTF-8"%>
<%
    // Protect this page: only logged-in users can see it
    String user = (String) session.getAttribute("user");
    if (user == null) {
        response.sendRedirect("login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Auction Home</title>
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
    <div>Auction House</div>
    <div>
        Logged in as <strong><%= user %></strong>
        <a href="logout.jsp">Log out</a>
    </div>
</div>

<div class="container">
    <h2>Welcome, <%= user %>!</h2>
    <p class="subtitle">Choose what you want to do.</p>

    <div class="card-row">
        <div class="card">
            <h3>Browse Auctions</h3>
            <p>See all active auctions, current bids, and book details.</p>
            <a href="listAuctions.jsp">View Auctions</a>
        </div>

        <div class="card">
            <h3>Create Auction</h3>
            <p>List one of the books for auction.</p>
            <!-- we will wire this later -->
            <a href="createAuction.jsp">Create Auctions</a>
        </div>

        <div class="card">
            <h3>Alerts</h3>
            <p>View auction-related notifications.</p>
            <!-- we will wire this later -->
            <a href="myAlerts.jsp">Check Alerts</a>
        </div>
        <div class="card">
            <h3>People</h3>
            <p>View all users and their auction history.</p>
            <!-- we will wire this later -->
            <a href="people.jsp">Check Alerts</a>
        </div>
        
		<div class="card">
            <h3>Questions</h3>
            <p>Ask questions and view Q&A.</p>
            <a href="qaBoard.jsp">Go to Questions</a>
        </div>
	    
    </div>
</div>

</body>
</html>
