<%@ page language="java" contentType="text/html; charset=UTF-8"
         pageEncoding="UTF-8" import="java.sql.*" %>
<%@ include file="dbconfig.jspf" %>

<%
    String currentUser = (String) session.getAttribute("user");
    String role = (String) session.getAttribute("currentRole");
    if (currentUser == null || !"customer_rep".equals(role)) {
        response.sendRedirect("login.jsp");
        return;
    }

    String userIdParam = request.getParameter("userId");
    if (userIdParam == null) {
        response.sendRedirect("customerRepPeopleView.jsp?error=1");
        return;
    }

    int userId = Integer.parseInt(userIdParam);

    Connection con = null;
    PreparedStatement ps = null;

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);

        // Check if user has auctions
        String sqlCheck = "SELECT COUNT(*) FROM auction WHERE E_U_ID = ?";
        ps = con.prepareStatement(sqlCheck);
        ps.setInt(1, userId);
        ResultSet rs = ps.executeQuery();
        rs.next();
        int count = rs.getInt(1);
        rs.close();
        ps.close();

        if (count > 0) {
            response.sendRedirect("customerRepPeopleView.jsp?error=3");
            return;
        }

        // Delete bids, alerts, then user
        con.setAutoCommit(false);

        String sqlDeleteBids = "DELETE FROM bid WHERE E_U_ID = ?";
        ps = con.prepareStatement(sqlDeleteBids);
        ps.setInt(1, userId);
        ps.executeUpdate();
        ps.close();

        String sqlDeleteAlerts = "DELETE FROM alert WHERE E_U_ID = ?";
        ps = con.prepareStatement(sqlDeleteAlerts);
        ps.setInt(1, userId);
        ps.executeUpdate();
        ps.close();

        String sqlDeleteUser = "DELETE FROM end_user WHERE E_U_ID = ?";
        ps = con.prepareStatement(sqlDeleteUser);
        ps.setInt(1, userId);
        ps.executeUpdate();

        con.commit();
        response.sendRedirect("customerRepPeopleView.jsp?msg=deleted");

    } catch (Exception e) {
        e.printStackTrace();
        try { if (con != null) con.rollback(); } catch (Exception ignore) {}
        response.sendRedirect("customerRepPeopleView.jsp?error=4");
    } finally {
        try { if (ps != null) ps.close(); } catch (Exception ignore) {}
        try { if (con != null) con.close(); } catch (Exception ignore) {}
    }
%>