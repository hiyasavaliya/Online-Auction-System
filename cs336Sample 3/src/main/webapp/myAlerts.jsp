<%@ page language="java" contentType="text/html; charset=UTF-8"
         pageEncoding="UTF-8" import="java.sql.*" %>
<%@ include file="dbconfig.jspf" %>

<%
	String user = (String) session.getAttribute("user");
	if (user == null) {
	    response.sendRedirect("login.jsp");
	    return;
	}

    Connection con = null;
    PreparedStatement ps = null;
    ResultSet rs = null;
    Integer euid = null;   // end_user id
    boolean hasAny = false;
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>My Alerts</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            background: #f5f7fb;
            margin: 0;
        }
        .navbar {
            background: #3f51b5;
            color: white;
            padding: 12px 24px;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        .navbar a {
            color: white;
            text-decoration: none;
            margin-left: 15px;
            font-weight: bold;
        }
        .container {
            padding: 30px 40px;
        }
        h2 {
            margin-top: 0;
        }
        .subtitle {
            color: #555;
            margin-bottom: 16px;
        }
        table {
            width: 100%;
            border-collapse: collapse;
            background: #fff;
            box-shadow: 0 3px 8px rgba(0,0,0,0.07);
            font-size: 13px;
        }
        th, td {
            padding: 9px 10px;
            border-bottom: 1px solid #eee;
        }
        th {
            background: #f0f1f8;
            text-align: left;
        }
        tr:hover {
            background: #fafafa;
        }
        .empty {
            margin-top: 12px;
            font-style: italic;
            color: #777;
            text-align: center;
        }
        .badge-date {
            display: inline-block;
            padding: 3px 6px;
            border-radius: 4px;
            background: #e3f2fd;
            color: #1a237e;
            font-size: 11px;
        }
    </style>
</head>
<body>

<div class="navbar">
    <div>Auction House</div>
    <div>
        Logged in as <strong><%= user %></strong>
        <a href="success.jsp">Dashboard</a>
        <a href="listAuctions.jsp">All Auctions</a>
       
        <a href="logout.jsp">Log out</a>
    </div>
</div>

<div class="container">
    <h2>My Alerts</h2>
    <a href="success.jsp" style="display: inline-block; margin-bottom: 15px; padding: 8px 14px; background: #3f51b5; color: white; text-decoration: none; border-radius: 4px; font-weight: bold;">Back to Dashboard</a>
    <p class="subtitle">
        Notifications related to your bids and your auctions.
    </p>

    <table>
        <tr>
            <th>Date / Time</th>
            <th>Book</th>
            <th>Author</th>
            <th>Language</th>
            <th>Message</th>
        </tr>

<%
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);

        // 1) Get this user's E_U_ID
        String sqlUser = "SELECT E_U_ID FROM end_user WHERE user_name = ?";
        ps = con.prepareStatement(sqlUser);
        ps.setString(1, user);
        rs = ps.executeQuery();
        if (rs.next()) {
            euid = rs.getInt("E_U_ID");
        }
        rs.close();
        ps.close();

        if (euid != null) {

            // ---------------------------------------------------------
            // A) Static alerts from alert table (per-user)
            // ---------------------------------------------------------
            String sqlStatic =
                "SELECT a.send_date, p.name AS book_name, p.author, p.language " +
                "FROM alert a " +
                "JOIN productbook p ON a.P_ID = p.P_ID " +
                "WHERE a.E_U_ID = ? " +
                "ORDER BY a.send_date DESC, a.A_ID DESC";

            ps = con.prepareStatement(sqlStatic);
            ps.setInt(1, euid);
            rs = ps.executeQuery();

            while (rs.next()) {
                hasAny = true;
                java.sql.Timestamp sendDate = rs.getTimestamp("send_date");
%>
        <tr>
            <td><span class="badge-date"><%= sendDate != null ? sendDate : "N/A" %></span></td>
            <td><%= rs.getString("book_name") %></td>
            <td><%= rs.getString("author") %></td>
            <td><%= rs.getString("language") %></td>
            <td>
                You have an alert related to
                "<strong><%= rs.getString("book_name") %></strong>".
            </td>
        </tr>
<%
            }
            rs.close();
            ps.close();

            // ---------------------------------------------------------
            // B) Buyer alerts – outbid (auction still open)
            // ---------------------------------------------------------
            String sqlOutbid =
            		"SELECT p.name " +
            		"FROM bid b " +
            		"INNER JOIN auction a USING(AUC_ID) " +
            		"INNER JOIN productbook p ON a.P_ID = p.P_ID " +
            		"WHERE b.E_U_ID = ? " +
            		// "AND a.end_datetime > CURRENT_TIMESTAMP() " +
            		"AND b.bid_amount < a.current_bid";

            ps = con.prepareStatement(sqlOutbid);
            ps.setInt(1, euid);
            rs = ps.executeQuery();

            while (rs.next()) {
                hasAny = true;
%>
        <tr>
            <td>
                You have been <strong>outbid</strong> on
                "<strong><%= rs.getString("p.name") %></strong>".
            </td>
        </tr>
<%
            }
            rs.close();
            ps.close();

            // ---------------------------------------------------------
            // C) Buyer alerts – auction ending soon (you’re leading)
            // ---------------------------------------------------------
            String sqlEndingSoon =
                "SELECT DISTINCT a.AUC_ID, a.end_datetime, " +
                "       p.name AS book_name, p.author, p.language " +
                "FROM bid b " +
                "JOIN auction a ON a.AUC_ID = b.AUC_ID " +
                "JOIN productbook p ON a.P_ID = p.P_ID " +
                "WHERE b.E_U_ID = ? " +
                "  AND a.end_datetime > NOW() " +
                "  AND a.end_datetime <= DATE_ADD(NOW(), INTERVAL 2 DAY) " +
                "  AND b.bid_amount = ( " +
                "        SELECT MAX(b2.bid_amount) " +
                "        FROM bid b2 " +
                "        WHERE b2.AUC_ID = b.AUC_ID " +
                "      )";

            ps = con.prepareStatement(sqlEndingSoon);
            ps.setInt(1, euid);
            rs = ps.executeQuery();

            while (rs.next()) {
                hasAny = true;
%>
        <tr>
            <td><span class="badge-date"><%= rs.getTimestamp("end_datetime") %></span></td>
            <td><%= rs.getString("book_name") %></td>
            <td><%= rs.getString("author") %></td>
            <td><%= rs.getString("language") %></td>
            <td>
                "<strong><%= rs.getString("book_name") %></strong>"
                auction is <strong>ending soon</strong> and
                you are currently the highest bidder.
            </td>
        </tr>
<%
            }
            rs.close();
            ps.close();

            // ---------------------------------------------------------
            // D) Buyer alerts – auctions you have won
            // Only show as "won" if there's no reserve OR highest bid >= reserve
            // ---------------------------------------------------------
            String sqlWon =
                "SELECT DISTINCT a.AUC_ID, a.end_datetime, " +
                "       p.name AS book_name, p.author, p.language " +
                "FROM bid b " +
                "JOIN auction a ON a.AUC_ID = b.AUC_ID " +
                "JOIN productbook p ON a.P_ID = p.P_ID " +
                "WHERE b.E_U_ID = ? " +
                "  AND a.end_datetime <= NOW() " +
                "  AND b.bid_amount = ( " +
                "        SELECT MAX(b2.bid_amount) " +
                "        FROM bid b2 " +
                "        WHERE b2.AUC_ID = b.AUC_ID " +
                "      ) " +
                "  AND (a.allocated_price IS NULL OR b.bid_amount >= a.allocated_price)";

            ps = con.prepareStatement(sqlWon);
            ps.setInt(1, euid);
            rs = ps.executeQuery();

            while (rs.next()) {
                hasAny = true;
%>
        <tr>
            <td><span class="badge-date"><%= rs.getTimestamp("end_datetime") %></span></td>
            <td><%= rs.getString("book_name") %></td>
            <td><%= rs.getString("author") %></td>
            <td><%= rs.getString("language") %></td>
            <td>
                You have <strong>won</strong> the auction for
                "<strong><%= rs.getString("book_name") %></strong>".
            </td>
        </tr>
<%
            }
            rs.close();
            ps.close();

            // ---------------------------------------------------------
            // E) Seller alerts – your auctions that have bids
            // ---------------------------------------------------------
            String sqlSellerBids =
                "SELECT a.AUC_ID, p.name AS book_name, p.author, p.language, " +
                "       COUNT(b.B_ID) AS bid_count, MAX(b.sent_datetime) AS last_bid_time " +
                "FROM auction a " +
                "JOIN productbook p ON a.P_ID = p.P_ID " +
                "JOIN bid b ON a.AUC_ID = b.AUC_ID " +
                "WHERE a.E_U_ID = ? " +
                "GROUP BY a.AUC_ID, p.name, p.author, p.language";

            ps = con.prepareStatement(sqlSellerBids);
            ps.setInt(1, euid);
            rs = ps.executeQuery();

            while (rs.next()) {
                hasAny = true;
%>
        <tr>
            <td><span class="badge-date"><%= rs.getTimestamp("last_bid_time") %></span></td>
            <td><%= rs.getString("book_name") %></td>
            <td><%= rs.getString("author") %></td>
            <td><%= rs.getString("language") %></td>
            <td>
                Your book "<strong><%= rs.getString("book_name") %></strong>"
                currently has <strong><%= rs.getInt("bid_count") %></strong> bid(s).
            </td>
        </tr>
<%
            }
            rs.close();
            ps.close();

        } else {
            // No matching end_user row
        }

    } catch (Exception e) {
        e.printStackTrace();
    } finally {
        try { if (rs != null) rs.close(); } catch (Exception ignore) {}
        try { if (ps != null) ps.close(); } catch (Exception ignore) {}
        try { if (con != null) con.close(); } catch (Exception ignore) {}
    }

    if (!hasAny) {
%>
        <tr>
            <td colspan="5" class="empty">
                You have no alerts yet.
            </td>
        </tr>
<%
    }
%>
    </table>
</div>

</body>
</html>
