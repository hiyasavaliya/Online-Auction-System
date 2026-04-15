<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="com.cs336.pkg.*, java.io.*,java.util.*,java.sql.*"%>
<%@ page import="javax.servlet.http.*,javax.servlet.*"%>
<%
	String user = (String) session.getAttribute("user");
	if (user == null) {
	    response.sendRedirect("login.jsp");
	    return;
	}
	
	ApplicationDB db = new ApplicationDB();
	Connection con = db.getConnection();
	Statement st = con.createStatement();
	
	ResultSet rs = st.executeQuery("select user_name from end_user");
	
	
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
	<h2>All Users</h2>
	<p>Below are all the users on the site.</p>
	
	<table>
	<tr>
		<td>Username</td>
		<td>Link to Page</td>
	</tr>
	
		<%
		//parse out the results
		while (rs.next()) { %>
			<tr>    
				<td><%= rs.getString("user_name") %></td>
				<td>
					<form action="viewUser.jsp" method="get"> 
						<input type="hidden" name="user" value=<%= rs.getString("user_name") %>>
						<button type="submit">View User</button>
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