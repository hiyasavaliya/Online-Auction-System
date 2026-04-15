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

    request.setCharacterEncoding("UTF-8");
    String tIdParam = request.getParameter("tId");
    String responseText = request.getParameter("answer");

    if (tIdParam == null) {
        response.sendRedirect("customerRepQuestionsView.jsp?error=1");
        return;
    }

    int tId = Integer.parseInt(tIdParam);
    String status = (responseText != null && !responseText.trim().isEmpty()) ? "Closed" : "Open";

    Connection con = null;
    PreparedStatement ps = null;

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);

        // Get CR_U_ID
        int crId = -1;
        ps = con.prepareStatement("SELECT CR_U_ID FROM customer_rep WHERE user_name = ?");
        ps.setString(1, currentUser);
        ResultSet rs = ps.executeQuery();
        if (rs.next()) {
            crId = rs.getInt("CR_U_ID");
        }
        rs.close();
        ps.close();

        if (crId != -1) {
            // Update response
            String sql = "UPDATE ticketanswers SET response = ?, status = ?, CR_U_ID = ? WHERE T_ID = ?";
            ps = con.prepareStatement(sql);
            ps.setString(1, responseText);
            ps.setString(2, status);
            ps.setInt(3, crId);
            ps.setInt(4, tId);
            ps.executeUpdate();

            response.sendRedirect("customerRepQuestionsView.jsp?msg=updated");
        } else {
            response.sendRedirect("customerRepQuestionsView.jsp?error=2");
        }

    } catch (Exception e) {
        e.printStackTrace();
        response.sendRedirect("customerRepQuestionsView.jsp?error=3");
    } finally {
        try { if (ps != null) ps.close(); } catch (Exception ignore) {}
        try { if (con != null) con.close(); } catch (Exception ignore) {}
    }
%>