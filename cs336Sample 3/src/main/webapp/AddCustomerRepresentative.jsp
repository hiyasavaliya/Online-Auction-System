<%@ page import="java.sql.*" %>
<%@ include file="dbconfig.jspf" %>

<%
    // Read form parameters
    String userid = request.getParameter("username");
    String pwd    = request.getParameter("password");

    if (userid == null || userid.trim().isEmpty() ||
        pwd == null    || pwd.trim().isEmpty()) {
        // Missing fields -> back to login with error
        response.sendRedirect("adminPeopleView.jsp?error=2");
        return;
    }

    Connection con = null;
    PreparedStatement ps = null;

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");

        // Use shared constants from dbconfig.jspf
        con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);
        
  	  	String sql = "INSERT INTO customer_rep (user_name, password) " + 
  	  				  "VALUES (?, ?)";
       	ps = con.prepareStatement(sql);
      	ps.setString(1, userid);
	    ps.setString(2, pwd);
	
	    int rowsUpdated = ps.executeUpdate();

       if (rowsUpdated > 0) {
           response.sendRedirect("adminPeopleView.jsp?status=rep_added");
           
       } else {
           // Invalid credentials
           response.sendRedirect("adminPeopleView.jsp?error=1");
       }
        
    } catch (Exception e) {
        e.printStackTrace();
        // Optional: send to an error page
        response.sendRedirect("adminPeopleView.jsp?error=1");
    } finally {
        try { if (ps != null) ps.close(); } catch (Exception ignore) {}
        try { if (con != null) con.close(); } catch (Exception ignore) {}
    }
%>
