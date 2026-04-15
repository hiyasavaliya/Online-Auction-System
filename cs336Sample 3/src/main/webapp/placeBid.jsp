<%@ page language="java" contentType="text/html; charset=UTF-8"
         pageEncoding="UTF-8" import="java.sql.*, java.math.BigDecimal" %>
<%@ include file="dbconfig.jspf" %>

<%
    String currentUser = (String) session.getAttribute("user");
    if (currentUser == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    boolean userWasOutbid = false;  

    String aucIdParam = request.getParameter("aucId");
    String bidAmountParam = request.getParameter("bidAmount");
    String maxBidParam = request.getParameter("maxBidAmount");
    String incrementParam = request.getParameter("bidIncrement");

    if (aucIdParam == null || bidAmountParam == null ||
        aucIdParam.trim().isEmpty() || bidAmountParam.trim().isEmpty()) {
        response.sendRedirect("listAuctions.jsp");
        return;
    }

    int aucId = Integer.parseInt(aucIdParam);
    BigDecimal bidAmount = null;
    BigDecimal maxBidAmount = null;
    BigDecimal bidIncrement = null;

    try {
        bidAmount = new BigDecimal(bidAmountParam);
        if (maxBidParam != null && !maxBidParam.trim().isEmpty()) {
            maxBidAmount = new BigDecimal(maxBidParam);
        }
        if (incrementParam != null && !incrementParam.trim().isEmpty()) {
            bidIncrement = new BigDecimal(incrementParam);
        }
    } catch (NumberFormatException ex) {
        response.sendRedirect("viewAuction.jsp?aucId=" + aucId + "&msg=error");
        return;
    }

    if (maxBidAmount != null && maxBidAmount.compareTo(bidAmount) <= 0) {
        response.sendRedirect("viewAuction.jsp?aucId=" + aucId + "&msg=maxlow");
        return;
    }

    Connection con = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);
        con.setAutoCommit(false);

        // Get current user's E_U_ID
        int bidderId = -1;
        String sqlUser = "SELECT E_U_ID FROM end_user WHERE user_name = ?";
        ps = con.prepareStatement(sqlUser);
        ps.setString(1, currentUser);
        rs = ps.executeQuery();
        if (rs.next()) bidderId = rs.getInt("E_U_ID");
        else {
            response.sendRedirect("viewAuction.jsp?aucId=" + aucId + "&msg=error");
            return;
        }
        rs.close();
        ps.close();

        // Get auction info
        BigDecimal currentBid = null;
        int sellerId = -1;
        int pId = -1;

        String sqlAuction =
            "SELECT current_bid, E_U_ID, P_ID FROM auction WHERE AUC_ID = ?";
        ps = con.prepareStatement(sqlAuction);
        ps.setInt(1, aucId);
        rs = ps.executeQuery();
        if (rs.next()) {
            currentBid = rs.getBigDecimal("current_bid");
            sellerId = rs.getInt("E_U_ID");
            pId = rs.getInt("P_ID");
        } else {
            response.sendRedirect("viewAuction.jsp?aucId=" + aucId + "&msg=error");
            return;
        }
        rs.close();
        ps.close();

        if (currentBid != null && bidAmount.compareTo(currentBid) <= 0) {
            con.rollback();
            response.sendRedirect("viewAuction.jsp?aucId=" + aucId + "&msg=low");
            return;
        }

        // Get previous highest bidder
        String sqlOpponent =
            "SELECT b.E_U_ID, b.bid_amount, b.max_bid_amount, b.bid_increment " +
            "FROM bid b WHERE b.AUC_ID = ? AND b.E_U_ID != ? " +
            "ORDER BY b.bid_amount DESC, b.sent_datetime ASC LIMIT 1";

        ps = con.prepareStatement(sqlOpponent);
        ps.setInt(1, aucId);
        ps.setInt(2, bidderId);
        rs = ps.executeQuery();

        Integer opponentBidderId = null;
        BigDecimal opponentMaxBid = null;
        BigDecimal opponentIncrement = null;

        if (rs.next()) {
            opponentBidderId = rs.getInt("E_U_ID");
            opponentMaxBid = rs.getBigDecimal("max_bid_amount");
            opponentIncrement = rs.getBigDecimal("bid_increment");
        }
        rs.close();
        ps.close();

        // Insert initial bid
        String sqlInsertBid =
            "INSERT INTO bid (max_bid_amount, bid_amount, bid_increment, sent_datetime, " +
            "                 E_U_ID, AE_U_ID, P_ID, AUC_ID) " +
            "VALUES (?, ?, ?, NOW(), ?, ?, ?, ?)";

        ps = con.prepareStatement(sqlInsertBid);
        ps.setBigDecimal(1, (maxBidAmount != null ? maxBidAmount : bidAmount));
        ps.setBigDecimal(2, bidAmount);
        ps.setBigDecimal(3, (bidIncrement != null ? bidIncrement : BigDecimal.ZERO));
        ps.setInt(4, bidderId);
        ps.setInt(5, sellerId);
        ps.setInt(6, pId);
        ps.setInt(7, aucId);
        ps.executeUpdate();
        ps.close();

        BigDecimal finalBid = bidAmount;

        //  AUTO-BID WAR + OUTBID DETECTION + ALERT INSERTION
        if (opponentBidderId != null && opponentMaxBid != null &&
            maxBidAmount != null && opponentIncrement != null &&
            bidIncrement != null &&
            opponentIncrement.compareTo(BigDecimal.ZERO) > 0 &&
            bidIncrement.compareTo(BigDecimal.ZERO) > 0) {

            BigDecimal currentUserBid = bidAmount;
            BigDecimal currentOpponentBid = bidAmount;
            boolean userTurn = false;

            while (true) {

                if (!userTurn) {
                    BigDecimal opponentNextBid = currentUserBid.add(opponentIncrement);

                    if (opponentNextBid.compareTo(opponentMaxBid) > 0) break;

                    // Opponent bids
                    ps = con.prepareStatement(sqlInsertBid);
                    ps.setBigDecimal(1, opponentMaxBid);
                    ps.setBigDecimal(2, opponentNextBid);
                    ps.setBigDecimal(3, opponentIncrement);
                    ps.setInt(4, opponentBidderId);
                    ps.setInt(5, sellerId);
                    ps.setInt(6, pId);
                    ps.setInt(7, aucId);
                    ps.executeUpdate();
                    ps.close();

                    finalBid = opponentNextBid;
                    currentOpponentBid = opponentNextBid;
                    userTurn = true;

                } else {
                    BigDecimal userNextBid = currentOpponentBid.add(bidIncrement);

                    if (userNextBid.compareTo(maxBidAmount) > 0) {

                        // USER WAS OUTBID — INSERT ALERT
                        userWasOutbid = true;

                        PreparedStatement alertPs =
                            con.prepareStatement(
                                "INSERT INTO alert (E_U_ID, AUC_ID, message, alert_time) " +
                                "VALUES (?, ?, ?, NOW())");
                        alertPs.setInt(1, bidderId);
                        alertPs.setInt(2, aucId);
                        alertPs.setString(3, "Your max bid has been surpassed on auction #" + aucId);
                        alertPs.executeUpdate();
                        alertPs.close();

                        break;
                    }

                    // user bids
                    ps = con.prepareStatement(sqlInsertBid);
                    ps.setBigDecimal(1, maxBidAmount);
                    ps.setBigDecimal(2, userNextBid);
                    ps.setBigDecimal(3, bidIncrement);
                    ps.setInt(4, bidderId);
                    ps.setInt(5, sellerId);
                    ps.setInt(6, pId);
                    ps.setInt(7, aucId);
                    ps.executeUpdate();
                    ps.close();

                    currentUserBid = userNextBid;
                    finalBid = userNextBid;
                    userTurn = false;
                }
            }
        }

        // Update auction with final bid
        ps = con.prepareStatement(
            "UPDATE auction SET current_bid = ? WHERE AUC_ID = ? AND P_ID = ?");
        ps.setBigDecimal(1, finalBid);
        ps.setInt(2, aucId);
        ps.setInt(3, pId);
        ps.executeUpdate();
        ps.close();

        con.commit();

        if (userWasOutbid) {
            response.sendRedirect("viewAuction.jsp?aucId=" + aucId + "&msg=outbid");
            return;
        }

        response.sendRedirect("viewAuction.jsp?aucId=" + aucId + "&msg=success");

    } catch (Exception e) {
        e.printStackTrace();
        if (con != null) try { con.rollback(); } catch (Exception ignore) {}
        response.sendRedirect("viewAuction.jsp?aucId=" + aucId + "&msg=error");
    } finally {
        try { if (rs != null) rs.close(); } catch (Exception ignore) {}
        try { if (ps != null) ps.close(); } catch (Exception ignore) {}
        try { if (con != null) con.close(); } catch (Exception ignore) {}
    }
%>
