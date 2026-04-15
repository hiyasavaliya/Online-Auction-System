<%@ page language="java" contentType="text/html; charset=UTF-8"
         pageEncoding="UTF-8" import="java.sql.*,java.util.*" %>
<%@ include file="dbconfig.jspf" %>

<%
    String currentUser = (String) session.getAttribute("user");
    String role = (String) session.getAttribute("currentRole");
    if (currentUser == null || role == null || !"customer_rep".equals(role)) {
        response.sendRedirect("login.jsp");
        return;
    }

    String action = request.getParameter("action");
    String idParam = request.getParameter("id");

    if (action == null || idParam == null) {
        response.sendRedirect("customerRepPeopleView.jsp?error=1");
        return;
    }

    int id = Integer.parseInt(idParam);

    Connection con = null;
    PreparedStatement ps = null;
    PreparedStatement psBatch = null;
    ResultSet rs = null;

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);

        if ("edit".equals(action)) {
            String username = request.getParameter("username");
            String password = request.getParameter("password");
            String originalPassword = request.getParameter("originalPassword");
            String bio = request.getParameter("bio");
            
            if (username != null && password != null) {
                String sql;
                
                // Check if password has been changed
                if (password.equals(originalPassword)) {
                    // Password unchanged, only update username and bio
                    sql = "UPDATE end_user SET user_name = ?, bio = ? WHERE E_U_ID = ?";
                    ps = con.prepareStatement(sql);
                    ps.setString(1, username);
                    ps.setString(2, bio != null ? bio : "");
                    ps.setInt(3, id);
                } else {
                    // Password changed, update all three fields
                    sql = "UPDATE end_user SET user_name = ?, password = ?, bio = ? WHERE E_U_ID = ?";
                    ps = con.prepareStatement(sql);
                    ps.setString(1, username);
                    ps.setString(2, password);
                    ps.setString(3, bio != null ? bio : "");
                    ps.setInt(4, id);
                }
                
                ps.executeUpdate();
                response.sendRedirect("customerRepPeopleView.jsp?msg=edited");
            } else {
                response.sendRedirect("customerRepPeopleView.jsp?error=2");
            }
        } else if ("delete".equals(action)) {
            // Delete bids, auctions, alerts, then user
            con.setAutoCommit(false);

            List<Integer> auctionIds = new ArrayList<>();
            List<Integer> productIds = new ArrayList<>();
            String sqlFetchAuctions = "SELECT AUC_ID, P_ID FROM auction WHERE E_U_ID = ?";
            ps = con.prepareStatement(sqlFetchAuctions);
            ps.setInt(1, id);
            rs = ps.executeQuery();
            while (rs.next()) {
                auctionIds.add(rs.getInt("AUC_ID"));
                productIds.add(rs.getInt("P_ID"));
            }
            rs.close();
            ps.close();

            String sqlDeleteBidsByUser = "DELETE FROM bid WHERE E_U_ID = ?";
            ps = con.prepareStatement(sqlDeleteBidsByUser);
            ps.setInt(1, id);
            ps.executeUpdate();
            ps.close();

            if (!auctionIds.isEmpty()) {
                StringBuilder placeholderBuilder = new StringBuilder();
                for (int i = 0; i < auctionIds.size(); i++) {
                    if (i > 0) placeholderBuilder.append(',');
                    placeholderBuilder.append('?');
                }
                String placeholders = placeholderBuilder.toString();

                String sqlDeleteBidsByAuction = "DELETE FROM bid WHERE AUC_ID IN (" + placeholders + ")";
                psBatch = con.prepareStatement(sqlDeleteBidsByAuction);
                int idx = 1;
                for (Integer aucId : auctionIds) {
                    psBatch.setInt(idx++, aucId);
                }
                psBatch.executeUpdate();
                psBatch.close();
            }

            if (!productIds.isEmpty()) {
                StringBuilder placeholders = new StringBuilder();
                for (int i = 0; i < productIds.size(); i++) {
                    if (i > 0) placeholders.append(',');
                    placeholders.append('?');
                }
                String sqlDeleteAlertsByProduct = "DELETE FROM alert WHERE P_ID IN (" + placeholders + ")";
                psBatch = con.prepareStatement(sqlDeleteAlertsByProduct);
                int idx = 1;
                for (Integer pId : productIds) {
                    psBatch.setInt(idx++, pId);
                }
                psBatch.executeUpdate();
                psBatch.close();
            }

            String sqlDeleteAuctions = "DELETE FROM auction WHERE E_U_ID = ?";
            ps = con.prepareStatement(sqlDeleteAuctions);
            ps.setInt(1, id);
            ps.executeUpdate();
            ps.close();

            String sqlDeleteAlerts = "DELETE FROM alert WHERE E_U_ID = ?";
            ps = con.prepareStatement(sqlDeleteAlerts);
            ps.setInt(1, id);
            ps.executeUpdate();
            ps.close();

            // Delete ticketanswers (support tickets) for this user
            String sqlDeleteTickets = "DELETE FROM ticketanswers WHERE E_U_ID = ?";
            ps = con.prepareStatement(sqlDeleteTickets);
            ps.setInt(1, id);
            ps.executeUpdate();
            ps.close();

            String sqlDeleteUser = "DELETE FROM end_user WHERE E_U_ID = ?";
            ps = con.prepareStatement(sqlDeleteUser);
            ps.setInt(1, id);
            ps.executeUpdate();

            con.commit();
            response.sendRedirect("customerRepPeopleView.jsp?msg=deleted");
        } else {
            response.sendRedirect("customerRepPeopleView.jsp?error=4");
        }

    } catch (Exception e) {
        e.printStackTrace();
        try { if (con != null) con.rollback(); } catch (Exception ignore) {}
        response.sendRedirect("customerRepPeopleView.jsp?error=5");
    } finally {
        try { if (rs != null) rs.close(); } catch (Exception ignore) {}
        try { if (ps != null) ps.close(); } catch (Exception ignore) {}
        try { if (psBatch != null) psBatch.close(); } catch (Exception ignore) {}
        try { if (con != null) con.close(); } catch (Exception ignore) {}
    }
%>