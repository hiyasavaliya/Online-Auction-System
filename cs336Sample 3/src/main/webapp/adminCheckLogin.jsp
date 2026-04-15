<%@ page import="java.sql.*" %>
<%@ include file="dbconfig.jspf" %>

<%
    String userid = request.getParameter("username");
    String pwd    = request.getParameter("password");

    if (userid == null || userid.trim().isEmpty() ||
        pwd == null    || pwd.trim().isEmpty()) {
        response.sendRedirect("adminLogin.jsp?error=2");
        return;
    }

    Connection con = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);

        String sql =
            "SELECT user_name FROM admin " +
            "WHERE user_name = ? AND password = ?";
        ps = con.prepareStatement(sql);
        ps.setString(1, userid);
        ps.setString(2, pwd);

        rs = ps.executeQuery();

        if (rs.next()) {
            // Successful admin login
            session.setAttribute("adminUser", userid);
            response.sendRedirect("adminDashboard.jsp");
        } else {
            // Invalid credentials
            response.sendRedirect("adminLogin.jsp?error=1");
        }

    } catch (Exception e) {
        e.printStackTrace();         // log to server console
        response.sendRedirect("adminLogin.jsp?error=1");
    } finally {
        try { if (rs != null) rs.close(); } catch (Exception ignore) {}
        try { if (ps != null) ps.close(); } catch (Exception ignore) {}
        try { if (con != null) con.close(); } catch (Exception ignore) {}
    }
%>
