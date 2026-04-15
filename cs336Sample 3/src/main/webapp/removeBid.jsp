<%@ page language="java" contentType="text/html; charset=UTF-8"
         pageEncoding="UTF-8" import="java.sql.*" %>
<%@ include file="dbconfig.jspf" %>

<%
    String currentUser = (String) session.getAttribute("user");
    String role = (String) session.getAttribute("currentRole");
    if (currentUser == null || role == null || !"customer_rep".equals(role)) {
        response.sendRedirect("login.jsp");
        return;
    }

    String bidIdParam = request.getParameter("bidId");
    String aucIdParam = request.getParameter("aucId");

    if (bidIdParam == null || aucIdParam == null) {
        response.sendRedirect("customerRepViewAuction.jsp?aucId=" + aucIdParam + "&error=1");
        return;
    }

    int bidId = Integer.parseInt(bidIdParam);
    int aucId = Integer.parseInt(aucIdParam);

    Connection con = null;
    PreparedStatement ps = null;

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);

        // Delete the bid
        String sqlDeleteBid = "DELETE FROM bid WHERE B_ID = ?";
        ps = con.prepareStatement(sqlDeleteBid);
        ps.setInt(1, bidId);
        ps.executeUpdate();
        ps.close();

        // Update current_bid to the max bid_amount for this auction
        String sqlUpdateCurrentBid = "UPDATE auction SET current_bid = (SELECT COALESCE(MAX(bid_amount), 0) FROM bid WHERE AUC_ID = ?) WHERE AUC_ID = ?";
        ps = con.prepareStatement(sqlUpdateCurrentBid);
        ps.setInt(1, aucId);
        ps.setInt(2, aucId);
        ps.executeUpdate();

        response.sendRedirect("customerRepViewAuction.jsp?aucId=" + aucId + "&msg=removed");

    } catch (Exception e) {
        e.printStackTrace();
        response.sendRedirect("customerRepViewAuction.jsp?aucId=" + aucId + "&msg=error");
    } finally {
        try { if (ps != null) ps.close(); } catch (Exception ignore) {}
        try { if (con != null) con.close(); } catch (Exception ignore) {}
    }
%>