<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="com.cs336.pkg.*, java.io.*,java.util.*,java.sql.*"%>
<%@ page import="javax.servlet.http.*,javax.servlet.*"%>
<%
	//Require login
	String currentUser = (String) session.getAttribute("user");
	if (currentUser == null) {
	    response.sendRedirect("login.jsp");
	    return;
	}
	
	String vUser = request.getParameter("user");
	if (vUser == null) {
	    response.sendRedirect("people.jsp");
	    return;
	}
	
	ApplicationDB db = new ApplicationDB();
	Connection con = db.getConnection();
	Statement st = con.createStatement();
	
	ResultSet rs = st.executeQuery(
			"select b.sent_datetime, p.name, ae.user_name, b.bid_amount, b.auc_id "
			+ "from end_user e "
			+ "join bid b using (e_u_id) "
			+ "join productbook p using (p_id) "
			+ "join end_user ae on b.ae_u_id=ae.e_u_id "
			+ "where e.user_name='" + vUser +"'");

%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Insert title here</title>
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
        #searchInput {
            padding: 6px 8px;
            border-radius: 4px;
            border: 1px solid #ccc;
            min-width: 220px;
            font-size: 13px;
        }
        .right-tools select {
            padding: 6px 8px;
            border-radius: 4px;
            border: 1px solid #ccc;
            font-size: 13px;
        }
        table {
            width: 100%;
            border-collapse: collapse;
            background: white;
            box-shadow: 0 3px 8px rgba(0,0,0,0.07);
        }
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
        .badge-date {
            display: inline-block;
            padding: 3px 6px;
            border-radius: 4px;
            background: #e3f2fd;
            color: #1a237e;
            font-size: 11px;
        }
    </style>
</head>
<body>
<div class="navbar">
    <div>Auction House</div>
    <div>
        Logged in as <strong><%= currentUser %></strong>
        <a href="success.jsp">Dashboard</a>
       
        <a href="logout.jsp">Log out</a>
    </div>
</div>

<div class="container">
	<h2><%= vUser %></h2>
	<p><%= vUser %>'s site history.</p>
	
	<h3>Bids Made</h3>
	
		
	
	<table>
		<tr>
            <th>Date / Time</th>
            <th>Book</th>
            <th>Posted By</th>
            <th>Bid Amount</th>
            <th>Link to Auction</th>
        </tr>
	
		<%
		//parse out the results
		while (rs.next()) { %>
			<tr>    
				<td><%= rs.getString("b.sent_datetime") %></td>
				<td><%= rs.getString("p.name") %></td>
				<td><%= rs.getString("ae.user_name") %></td>
				<td><%= rs.getString("b.bid_amount") %></td>
				<td>
					<form action="viewAuction.jsp" method="get"> 
						<input type="hidden" name="aucId" value=<%= rs.getString("b.auc_id") %>>
						<button type="submit">View Auction</button>
					</form>
				</td>
			</tr>
				<%} %>
	</table>

	<h3>Auctions Made</h3>
	<table>
		<tr>
            <th>Start</th>
            <th>End</th>
            <th>Book</th>
            <th>Current Bid</th>
            <th>Link to Auction</th>
        </tr>
	
		<%
		
		rs = st.executeQuery(
				"select a.start_datetime, a.end_datetime, p.name, a.current_bid, a.auc_id "
				+ "from end_user e "
				+ "join auction a using (e_u_id) "
				+ "join productbook p using (p_id) "
				+ "where e.user_name='" + vUser +"'"
				);
		//parse out the results
		while (rs.next()) { %>
			<tr>    
				<td><%= rs.getString("a.start_datetime") %></td>
				<td><%= rs.getString("a.end_datetime") %></td>
				<td><%= rs.getString("p.name") %></td>
				<td><%= rs.getString("a.current_bid") %></td>
				<td>
					<form action="viewAuction.jsp" method="get"> 
						<input type="hidden" name="aucId" value=<%= rs.getString("a.auc_id") %>>
						<button type="submit">View Auction</button>
					</form>
				</td>
			</tr>
			
	
		<% }
		//close the connection.
		db.closeConnection(con);
		%>
	</table>
	
</div>
</body>
</html>