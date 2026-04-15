<%@ page language="java" contentType="text/html; charset=UTF-8" import="java.sql.*" %>
<%@ include file="dbconfig.jspf" %>
<%
    String user = (String) session.getAttribute("user");
    String title = request.getParameter("title");
    String description = request.getParameter("description");
    if (user != null && title != null && description != null) {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);
            
            PreparedStatement ps = con.prepareStatement("SELECT E_U_ID FROM end_user WHERE user_name=?");
            ps.setString(1, user);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                int userId = rs.getInt("E_U_ID");
                
                ps = con.prepareStatement("INSERT INTO ticketanswers (title, description, E_U_ID, status) VALUES (?, ?, ?, 'Open')");
                ps.setString(1, title);
                ps.setString(2, description);
                ps.setInt(3, userId);
                ps.executeUpdate();
            }
            
            con.close();
        } catch(Exception e) { e.printStackTrace(); }
    }
    response.sendRedirect("qaBoard.jsp");
%>