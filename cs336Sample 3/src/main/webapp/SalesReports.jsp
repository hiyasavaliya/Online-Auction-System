<%@ page language="java" contentType="text/html; charset=UTF-8"
         pageEncoding="UTF-8" import="java.sql.*" %>
<%@ include file="dbconfig.jspf" %>

<%
    String user = (String) session.getAttribute("user");
    String role = (String) session.getAttribute("currentRole");
    if (user == null || role == null || !"admin".equals(role)) {
        response.sendRedirect("login.jsp");
        return;
    }

    Connection con = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    int total_earnings_rows = 0;
    int total_earnings_per_item_rows = 0;
    int total_earnings_per_item_category_rows  = 0;
    int total_earnings_per_user_rows = 0;
    int best_sellings_items_rows = 0;
    int best_buyers_rows = 0;
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Sales View – Admin</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            background: #f5f7fb;
            margin: 0;
        }
        .navbar {
            background: #303f9f;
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
            padding: 30px 40px 40px 40px;
        }
        h2 {
            margin-top: 0;
        }
        h3 {
            margin-bottom: 6px;
        }
        .subtitle {
            color: #555;
            margin-bottom: 16px;
        }
        .card {
            background: #fff;
            border-radius: 8px;
            padding: 18px 22px;
            box-shadow: 0 3px 8px rgba(0,0,0,0.07);
            margin-bottom: 24px;
        }
        table {
            width: 100%;
            border-collapse: collapse;
            font-size: 13px;
        }
        th, td {
            padding: 8px 10px;
            border-bottom: 1px solid #eee;
        }
        th {
            background: #f0f1f8;
            text-align: left;
        }
        .badge {
            display: inline-block;
            padding: 2px 6px;
            border-radius: 4px;
            font-size: 11px;
            background: #e3f2fd;
            color: #1a237e;
            margin-right: 4px;
        }
        .search-bar {
            display: flex;
            gap: 8px;
            margin-bottom: 18px;
            align-items: center;
        }
        .search-bar input[type="text"] {
            flex: 1;
            padding: 8px 10px;
            border-radius: 4px;
            border: 1px solid #ccc;
            font-size: 13px;
        }
        .search-bar button {
            padding: 8px 14px;
            border-radius: 4px;
            border: none;
            background: #3f51b5;
            color: #fff;
            font-weight: bold;
            cursor: pointer;
            font-size: 13px;
        }
        .search-bar button:hover {
            background: #32408f;
        }
        .no-row {
            font-style: italic;
            color: #777;
            background: #fafafa;
        }
        .error {
            background: #ffe6e6;
            color: #b00020;
            padding: 8px 10px;
            margin-bottom: 15px;
            border-radius: 4px;
            font-size: 13px;
            width: 350px;
        }
    </style>
</head>
<body>

<div class="navbar">
    <div>Auction House – Admin</div>
    <div>
        Logged in as <strong><%= user %></strong>
        <a href="adminDashboard.jsp">Dashboard</a>
        <a href="logout.jsp">Log out</a>
    </div>
</div>

<div class="container">


    <h2>Sales View</h2>
    <p class="subtitle">
        Sales Report for the Buy Me platform
    </p>

<%
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);

        /* ---- ADMINS ---- */
%>
    <div class="card">
        <h3>Total Earnings</h3>
        <table>
            <tr>
                <th>Amount in Dollars</th>
            </tr>
<%
        String sqlTotalSales =
            "SELECT SUM(a.current_bid) total_earnings " +
			"FROM end_user e " +
			"LEFT JOIN auction a USING(E_U_ID) " +
			"WHERE a.end_datetime <= CURRENT_TIMESTAMP() " +
			"AND a.current_bid >= a.allocated_price";
			
			
        ps = con.prepareStatement(sqlTotalSales);
        rs = ps.executeQuery();
        while (rs.next()) {
            total_earnings_rows++;
%>
            <tr class="data-row" data-section="admin">
                <td><%= rs.getDouble("total_earnings") %></td>
            </tr>
<%
        }
        rs.close();
        ps.close();
%>
            <tr class="no-row" data-section="admin"
                style="<%= (total_earnings_rows > 0) ? "display:none;" : "" %>">
                <td colspan="4">No earnings could be calculated due to a lack of data.</td>
            </tr>
        </table>
    </div>

    <!-- Earnings Per Item -->
    <div class="card">
        <h3>Total Earnings Per Item</h3>
        <table>
            <tr>
            	<th>Item</th>
                <th>Amount in Dollars</th>
            </tr>
<%
        String sqlEarningsPerItem =
        		"SELECT p.name, SUM(a.current_bid) summed_bids " +
        		"FROM productbook p " +
        		"LEFT JOIN auction a USING(P_ID) " +
        		"WHERE a.end_datetime <= CURRENT_TIMESTAMP() " +
        		"AND a.current_bid >= a.allocated_price " +
        		"GROUP BY p.name " +
        		"ORDER BY summed_bids DESC";
			
			
        ps = con.prepareStatement(sqlEarningsPerItem);
        rs = ps.executeQuery();
        while (rs.next()) {
        	total_earnings_per_item_rows++;
%>
            <tr class="data-row" data-section="admin">
                <td><%= rs.getString("p.name") %></td>
                <td><%= rs.getDouble("summed_bids") %></td>
            </tr>
<%
        }
        rs.close();
        ps.close();
%>
            <tr class="no-row" data-section="admin"
                style="<%= (total_earnings_per_item_rows > 0) ? "display:none;" : "" %>">
                <td colspan="4">No earnings per item could be calculated due to a lack of data.</td>
            </tr>
        </table>
    </div>

    <!-- Earnings per Item Category i.e. Novel, Comic, Textbook -->
    <div class="card">
        <h3>Total Earnings Per Item Category</h3>
        <table>
            <tr>
                <th>Category</th>
                <th>Amount in Dollars</th>
            </tr>
<%
        String sqEarningsPerItemCategory =
        		"SELECT 'Comic Sales' Item_Type, SUM(a.current_bid) Final_Sales " +
        		"FROM productbook p " +
        		"LEFT JOIN auction a USING(P_ID) " +
        		"INNER JOIN comic c USING(P_ID) " + 
        		"WHERE a.end_datetime <= CURRENT_TIMESTAMP() " +
        		"AND a.current_bid >= a.allocated_price " +

        		"UNION " +

        		"SELECT 'Novel Sales', SUM(a.current_bid) novel_sales_summed " +
        		"FROM productbook p " +
        		"LEFT JOIN auction a USING(P_ID) " +
        		"INNER JOIN novel n USING(P_ID) " +
        		"WHERE a.end_datetime <= CURRENT_TIMESTAMP() " +
        		"AND a.current_bid >= a.allocated_price " +

        		"UNION " +

        		"SELECT 'Textbook Sales', SUM(a.current_bid) textbook_sales_summed " +
        		"FROM productbook p " +
        		"LEFT JOIN auction a USING(P_ID) " +
        		"INNER JOIN textbook t USING(P_ID) " +
        		"WHERE a.end_datetime <= CURRENT_TIMESTAMP() " +
        		"AND a.current_bid >= a.allocated_price";

        
        
       
        ps = con.prepareStatement(sqEarningsPerItemCategory);
        rs = ps.executeQuery();
        while (rs.next()) {
        	total_earnings_per_item_category_rows++;
%>
            <tr class="data-row" data-section="user">
                <td><%= rs.getString("Item_Type") %></td>
                <td><%= rs.getDouble("Final_Sales") %></td>
            </tr>
<%
        }
        rs.close();
        ps.close();
%>
            <tr class="no-row" data-section="user"
                style="<%= (total_earnings_per_item_category_rows > 0) ? "display:none;" : "" %>">
                <td colspan="5">No earnings per item category could be generated due to a lack of data.</td>
            </tr>
        </table>
    </div>
    
    <!-- Earnings Per End_User -->
    <div class="card">
        <h3>Total Earnings Per End-User</h3>
        <table>
            <tr>
                <th>User Name</th>
                <th>Amount in Dollars</th>
            </tr>
<%
        String sqlEarningsPerUser =
        		"SELECT e.user_name, SUM(a.current_bid) summed_bids " +
        		"FROM productbook p " +
        		"INNER JOIN auction a USING(P_ID) " +
        		"INNER JOIN end_user e USING(E_U_ID) " +
        		"WHERE a.end_datetime <= CURRENT_TIMESTAMP() " +
        		"AND a.current_bid >= a.allocated_price " +
        		"GROUP BY e.user_name " +
        		"ORDER BY summed_bids DESC";

        
        
       
        ps = con.prepareStatement(sqlEarningsPerUser);
        rs = ps.executeQuery();
        while (rs.next()) {
        	total_earnings_per_user_rows++;
%>
            <tr class="data-row" data-section="user">
                <td><%= rs.getString("e.user_name") %></td>
                <td><%= rs.getDouble("summed_bids") %></td>
            </tr>
<%
        }
        rs.close();
        ps.close();
%>
            <tr class="no-row" data-section="user"
                style="<%= (total_earnings_per_user_rows > 0) ? "display:none;" : "" %>">
                <td colspan="5">No earnings per user could be generated due to a lack of data.</td>
            </tr>
        </table>
    </div>
    
    <!-- Best-Selling Items -->
    <div class="card">
        <h3>5 Best-Selling Items</h3>
        <table>
            <tr>
                <th>Item</th>
                <th>Units Sold</th>
            </tr>
<%
        String sqlBestSellingItems =
        		"SELECT p.name, COUNT(a.AUC_ID) items_sold " +
        		"FROM productbook p " +
        		"INNER JOIN auction a USING(P_ID) " +
        		"WHERE a.end_datetime <= CURRENT_TIMESTAMP() " +
        		"AND a.current_bid >= a.allocated_price " +
        		"GROUP BY p.name " +
        		"ORDER BY items_sold DESC " +
        		"LIMIT 5";

        ps = con.prepareStatement(sqlBestSellingItems);
        rs = ps.executeQuery();
        while (rs.next()) {
        	best_sellings_items_rows++;
%>
            <tr class="data-row" data-section="user">
                <td><%= rs.getString("p.name") %></td>
                <td><%= rs.getInt("items_sold") %></td>
            </tr>
<%
        }
        rs.close();
        ps.close();
%>
            <tr class="no-row" data-section="user"
                style="<%= (best_sellings_items_rows > 0) ? "display:none;" : "" %>">
                <td colspan="5">No best-selling items could be generated due to a lack of data.</td>
            </tr>
        </table>
    </div>
    
    <!-- Best-Buyers -->
    <div class="card">
        <h3>5 Best Buyers</h3>
        <table>
            <tr>
                <th>User Name</th>
                <th>Items Bought</th>
            </tr>
<%
        String sqlBestBuyers =
        		"SELECT e.user_name, COUNT(a.AUC_ID) items_bought " +
        		"FROM bid b " +
        		"INNER JOIN auction a ON b.AUC_ID = a.AUC_ID AND b.bid_amount = a.current_bid " +
        		"INNER JOIN end_user e ON b.E_U_ID = e.E_U_ID " +
        		"WHERE a.end_datetime <= CURRENT_TIMESTAMP() " +
        		"AND a.current_bid >= a.allocated_price " +
        		"GROUP BY e.user_name " +
        		"ORDER BY items_bought DESC " +
        		"LIMIT 5";

        ps = con.prepareStatement(sqlBestBuyers);
        rs = ps.executeQuery();
        while (rs.next()) {
        	best_buyers_rows++;
%>
            <tr class="data-row" data-section="user">
                <td><%= rs.getString("e.user_name") %></td>
                <td><%= rs.getInt("items_bought") %></td>
            </tr>
<%
        }
        rs.close();
        ps.close();
%>
            <tr class="no-row" data-section="user"
                style="<%= (best_buyers_rows > 0) ? "display:none;" : "" %>">
                <td colspan="5">No best-buyers could be generated due to a lack of data.</td>
            </tr>
        </table>
    </div>
<%
    } catch (Exception e) {
        e.printStackTrace();
%>
    <div class="card">
        <p>Error loading Sales: <%= e.getMessage() %></p>
    </div>
<%
    } finally {
        try { if (rs != null) rs.close(); } catch (Exception ignore) {}
        try { if (ps != null) ps.close(); } catch (Exception ignore) {}
        try { if (con != null) con.close(); } catch (Exception ignore) {}
    }
%>
</div>
</body>
</html>
 