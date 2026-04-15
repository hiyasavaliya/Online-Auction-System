<%@ page import="java.sql.*" %>
<%@ include file="dbconfig.jspf" %>

<%
    // Read form parameters
    String userid = request.getParameter("username");
    String pwd    = request.getParameter("password");

    if (userid == null || userid.trim().isEmpty() ||
        pwd == null    || pwd.trim().isEmpty()) {
        // Missing fields -> back to login with error
        response.sendRedirect("login.jsp?error=2");
        return;
    }

    Connection con = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");

        // Use shared constants from dbconfig.jspf
        con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);
        
        // Check admin first
        String sqlAdmin = "SELECT user_name FROM admin WHERE user_name = ? AND password = ?";
        ps = con.prepareStatement(sqlAdmin);
        ps.setString(1, userid);
        ps.setString(2, pwd);
        rs = ps.executeQuery();

        if (rs.next()) {
            // Successful admin login
            session.setAttribute("user", userid);
            session.setAttribute("currentRole", "admin");
            response.sendRedirect("adminDashboard.jsp");
            return;
        }
        rs.close();
        ps.close();

        // Check customer_rep
        String sqlRep = "SELECT user_name FROM customer_rep WHERE user_name = ? AND password = ?";
        ps = con.prepareStatement(sqlRep);
        ps.setString(1, userid);
        ps.setString(2, pwd);
        rs = ps.executeQuery();

        if (rs.next()) {
            // Successful customer rep login
            session.setAttribute("user", userid);
            session.setAttribute("currentRole", "customer_rep");
            response.sendRedirect("customerRepDashboard.jsp");
            return;
        }
        rs.close();
        ps.close();

        // Check end_user
        String sqlUser = "SELECT user_name FROM end_user WHERE user_name = ? AND password = ?";
        ps = con.prepareStatement(sqlUser);
        ps.setString(1, userid);
        ps.setString(2, pwd);
        rs = ps.executeQuery();

        if (rs.next()) {
            // Successful end user login
            session.setAttribute("user", userid);
            session.setAttribute("currentRole", "end_user");
            response.sendRedirect("success.jsp");
            return;
        }

        // Invalid credentials
        response.sendRedirect("login.jsp?error=1");

    } catch (Exception e) {
        e.printStackTrace();
        // Optional: send to an error page
        response.sendRedirect("login.jsp?error=1");
    } finally {
        try { if (rs != null) rs.close(); } catch (Exception ignore) {}
        try { if (ps != null) ps.close(); } catch (Exception ignore) {}
        try { if (con != null) con.close(); } catch (Exception ignore) {}
    }
%>