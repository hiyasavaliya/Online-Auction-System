<%@ page import ="java.sql.*, java.util.Random" %>
<%@ include file="dbconfig.jspf" %>

<%
	String userid = request.getParameter("username");
	String pwd = request.getParameter("password");
	String bio = request.getParameter("bio");
	
	Class.forName("com.mysql.cj.jdbc.Driver");
    
	Connection con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);
	Statement st = con.createStatement();
	
	ResultSet rs;
	rs = st.executeQuery("select * from end_user where user_name='" + userid + "' and password='" + pwd + "'");
	
	if (rs.next()) {
		out.println("User " + userid + " already exists.");
		out.println("<a href='signup.jsp'>Try again</a>");
	} else {
		Random rand = new Random();
		session.setAttribute("user", userid);
		st.executeUpdate("insert into end_user (bio, user_name, password) values ('" + bio + "', '" + userid + "', '"+ pwd +"')");
		response.sendRedirect("success.jsp");
	}
%>