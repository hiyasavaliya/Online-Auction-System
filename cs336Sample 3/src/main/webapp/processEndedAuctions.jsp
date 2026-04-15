<%@ page language="java" contentType="text/html; charset=UTF-8"
         pageEncoding="UTF-8" import="java.sql.*, java.math.BigDecimal" %>
<%@ include file="dbconfig.jspf" %>
<%
    // Simple admin-run JSP to process ended auctions and record winners.
    // It creates a table 'auction_winner' if missing and inserts a row per ended auction
    // that hasn't been processed yet. Rules:
    // - If no bids: winner = NULL (no winner)
    // - If allocated_price (reserve) is set and reserve > highest bid -> no winner
    // - Else winner = highest bidder

    String currentUser = (String) session.getAttribute("user");
    if (currentUser == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    // Optionally you may check that currentUser is admin or seller; skipping strict auth.

    Connection con = null;
    PreparedStatement ps = null;
    ResultSet rs = null;
    StringBuilder report = new StringBuilder();

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);
        con.setAutoCommit(false);

        // 1) Ensure auction_winner table exists
        String createWinnerSQL =
            "CREATE TABLE IF NOT EXISTS auction_winner (" +
            "AUC_ID INT PRIMARY KEY, " +
            "winner_E_U_ID INT NULL, " +
            "winning_bid DECIMAL(10,2) NULL, " +
            "reason VARCHAR(100) NULL" +
            ")";
        ps = con.prepareStatement(createWinnerSQL);
        ps.execute();
        ps.close();

        // 2) Select auctions that ended and are not in auction_winner yet
        String sqlEnded =
            "SELECT a.AUC_ID, a.allocated_price, " +
            "       (SELECT b.E_U_ID FROM bid b WHERE b.AUC_ID = a.AUC_ID ORDER BY b.bid_amount DESC, b.sent_datetime DESC LIMIT 1) AS top_bidder, " +
            "       (SELECT b.bid_amount FROM bid b WHERE b.AUC_ID = a.AUC_ID ORDER BY b.bid_amount DESC, b.sent_datetime DESC LIMIT 1) AS top_bid " +
            "FROM auction a " +
            "LEFT JOIN auction_winner aw ON a.AUC_ID = aw.AUC_ID " +
            "WHERE a.end_datetime <= NOW() AND aw.AUC_ID IS NULL";

        ps = con.prepareStatement(sqlEnded);
        rs = ps.executeQuery();

        while (rs.next()) {
            int aucId = rs.getInt("AUC_ID");
            BigDecimal reserve = rs.getBigDecimal("allocated_price");
            Integer topBidder = (rs.getObject("top_bidder") == null) ? null : rs.getInt("top_bidder");
            BigDecimal topBid = rs.getBigDecimal("top_bid");

            Integer winnerId = null;
            BigDecimal winningBid = null;
            String reason = null;

            if (topBidder == null || topBid == null) {
                // No bids at all
                reason = "No bids";
            } else if (reserve != null && reserve.compareTo(topBid) > 0) {
                // Reserve not met
                reason = "Reserve not met";
            } else {
                winnerId = topBidder;
                winningBid = topBid;
                reason = "Sold";
            }

            // Insert into auction_winner
            String insertSQL = "INSERT INTO auction_winner (AUC_ID, winner_E_U_ID, winning_bid, reason) VALUES (?, ?, ?, ?)";
            PreparedStatement pis = con.prepareStatement(insertSQL);
            pis.setInt(1, aucId);
            if (winnerId != null) pis.setInt(2, winnerId); else pis.setNull(2, java.sql.Types.INTEGER);
            if (winningBid != null) pis.setBigDecimal(3, winningBid); else pis.setNull(3, java.sql.Types.DECIMAL);
            pis.setString(4, reason);
            pis.executeUpdate();
            pis.close();

            report.append("Auction ").append(aucId).append(": ").append(reason);
            if (winnerId != null) report.append(" - Winner E_U_ID=").append(winnerId).append(" (bid $").append(winningBid).append(")");
            report.append("\n");
        }
        rs.close();
        ps.close();

        con.commit();

    } catch (Exception e) {
        e.printStackTrace();
        try { if (con != null) con.rollback(); } catch (Exception ignore) {}
        report.append("Error: ").append(e.getMessage()).append("\n");
    } finally {
        try { if (rs != null) rs.close(); } catch (Exception ignore) {}
        try { if (ps != null) ps.close(); } catch (Exception ignore) {}
        try { if (con != null) con.close(); } catch (Exception ignore) {}
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Process Ended Auctions</title>
</head>
<body>
<h2>Process Ended Auctions</h2>
<pre><%= report.toString() %></pre>
<p>Done. This page creates an <code>auction_winner</code> table and records results for ended auctions not yet processed.</p>
</body>
</html>
