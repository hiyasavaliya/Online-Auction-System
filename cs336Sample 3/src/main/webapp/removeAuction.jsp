<%@ page language="java" contentType="text/html; charset=UTF-8"
         pageEncoding="UTF-8" import="java.sql.*,java.net.*" %>
<%@ include file="dbconfig.jspf" %>

<%
    String currentUser = (String) session.getAttribute("user");
    String role = (String) session.getAttribute("currentRole");
    if (currentUser == null || role == null || !"customer_rep".equals(role)) {
        response.sendRedirect("login.jsp");
        return;
    }

    String aucIdParam = request.getParameter("aucId");
    if (aucIdParam == null) {
        response.sendRedirect("customerRepListAuctionsView.jsp?error=1");
        return;
    }

    int aucId = Integer.parseInt(aucIdParam);

    String mode = request.getParameter("mode");
    String q = request.getParameter("q");
    String sort = request.getParameter("sort");
    String dir = request.getParameter("dir");
    String status = request.getParameter("status");

    Connection con = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);

        // Get P_ID from auction
        String sqlGetPId = "SELECT P_ID FROM auction WHERE AUC_ID = ?";
        ps = con.prepareStatement(sqlGetPId);
        ps.setInt(1, aucId);
        rs = ps.executeQuery();
        int pId = 0;
        if (rs.next()) {
            pId = rs.getInt("P_ID");
        }
        rs.close();
        ps.close();

        // Delete bids first (foreign key constraint)
        String sqlDeleteBids = "DELETE FROM bid WHERE AUC_ID = ?";
        ps = con.prepareStatement(sqlDeleteBids);
        ps.setInt(1, aucId);
        ps.executeUpdate();
        ps.close();

        // Delete alerts
        String sqlDeleteAlerts = "DELETE FROM alert WHERE P_ID = ?";
        ps = con.prepareStatement(sqlDeleteAlerts);
        ps.setInt(1, pId);
        ps.executeUpdate();
        ps.close();

        // Delete auction
        String sqlDeleteAuction = "DELETE FROM auction WHERE AUC_ID = ?";
        ps = con.prepareStatement(sqlDeleteAuction);
        ps.setInt(1, aucId);
        ps.executeUpdate();

        StringBuilder redirectUrl = new StringBuilder("customerRepListAuctionsView.jsp?msg=removed");
        if (mode != null && !mode.isEmpty()) redirectUrl.append("&mode=").append(URLEncoder.encode(mode, "UTF-8"));
        if (q != null) redirectUrl.append("&q=").append(URLEncoder.encode(q, "UTF-8"));
        if (sort != null && !sort.isEmpty()) redirectUrl.append("&sort=").append(URLEncoder.encode(sort, "UTF-8"));
        if (dir != null && !dir.isEmpty()) redirectUrl.append("&dir=").append(URLEncoder.encode(dir, "UTF-8"));
        if (status != null && !status.isEmpty()) redirectUrl.append("&status=").append(URLEncoder.encode(status, "UTF-8"));
        response.sendRedirect(redirectUrl.toString());

    } catch (Exception e) {
        e.printStackTrace();
        StringBuilder errorRedirectUrl = new StringBuilder("customerRepListAuctionsView.jsp?error=2");
        if (mode != null && !mode.isEmpty()) errorRedirectUrl.append("&mode=").append(URLEncoder.encode(mode, "UTF-8"));
        if (q != null) errorRedirectUrl.append("&q=").append(URLEncoder.encode(q, "UTF-8"));
        if (sort != null && !sort.isEmpty()) errorRedirectUrl.append("&sort=").append(URLEncoder.encode(sort, "UTF-8"));
        if (dir != null && !dir.isEmpty()) errorRedirectUrl.append("&dir=").append(URLEncoder.encode(dir, "UTF-8"));
        if (status != null && !status.isEmpty()) errorRedirectUrl.append("&status=").append(URLEncoder.encode(status, "UTF-8"));
        response.sendRedirect(errorRedirectUrl.toString());
    } finally {
        try { if (rs != null) rs.close(); } catch (Exception ignore) {}
        try { if (ps != null) ps.close(); } catch (Exception ignore) {}
        try { if (con != null) con.close(); } catch (Exception ignore) {}
    }
%>