<%@ page language="java" contentType="text/html; charset=UTF-8"
         pageEncoding="UTF-8" import="java.sql.*, java.util.*, java.math.BigDecimal" %>
<%@ include file="dbconfig.jspf" %>
<%
    // --- 1. SETUP & AUTH ---
    String currentUser = (String) session.getAttribute("user");
    if (currentUser == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    String aucIdParam = request.getParameter("aucId");
    if (aucIdParam == null) {
        response.sendRedirect("listAuctions.jsp");
        return;
    }

    int aucId = Integer.parseInt(aucIdParam);
    String msg = request.getParameter("msg");

    // --- 2. DATA HOLDERS ---
    boolean auctionFound = false;
    
    // Auction/Book Details
    int pId = -1;
    String bookName = "";
    String author = "";
    String language = "";
    String isbn = "";
    String bookCondition = "";
    String type = "";
    String sellerName = "";
    java.sql.Timestamp startTime = null;
    java.sql.Timestamp endTime = null;
    BigDecimal currentBid = BigDecimal.ZERO;
    BigDecimal allocatedPrice = null;  // Reserve/minimum price
    boolean isClosed = false;

    // Lists for tables
    List<Map<String, String>> similarItems = new ArrayList<>();
    List<Map<String, Object>> bidHistory = new ArrayList<>();

    // --- 3. DATABASE LOGIC ---
    Connection con = null;
    PreparedStatement ps = null;
    ResultSet rs = null;
    String errorMsg = null;

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);

        // A) GET MAIN AUCTION DETAILS
        String sqlAuction =
            "SELECT a.AUC_ID, a.P_ID, a.start_datetime, a.end_datetime, " +
            "       a.current_bid, a.allocated_price, " +
            "       CASE " +
            "           WHEN n.P_ID IS NOT NULL THEN 'Novel' " +
            "           WHEN c.P_ID IS NOT NULL THEN 'Comic' " +
            "           WHEN t.P_ID IS NOT NULL THEN 'Textbook' " +
            "           ELSE 'Unknown' " +
            "       END AS type, " +
            "       p.name, p.author, p.language, p.condition, p.ISBN, " +
            "       e.user_name AS seller_name " +
            "FROM auction a " +
            "JOIN productbook p ON a.P_ID = p.P_ID " +
            "LEFT JOIN novel n ON p.P_ID = n.P_ID " +
            "LEFT JOIN comic c ON p.P_ID = c.P_ID " +
            "LEFT JOIN textbook t ON p.P_ID = t.P_ID " +
            "JOIN end_user e ON a.E_U_ID = e.E_U_ID " +
            "WHERE a.AUC_ID = ?";

        ps = con.prepareStatement(sqlAuction);
        ps.setInt(1, aucId);
        rs = ps.executeQuery();

        if (rs.next()) {
            auctionFound = true;
            pId = rs.getInt("P_ID");
            bookName   = rs.getString("name");
            author     = rs.getString("author");
            language   = rs.getString("language");
            bookCondition = rs.getString("condition");
            isbn       = rs.getString("ISBN");
            type       = rs.getString("type");
            sellerName = rs.getString("seller_name");
            startTime  = rs.getTimestamp("start_datetime");
            endTime    = rs.getTimestamp("end_datetime");
            currentBid = rs.getBigDecimal("current_bid");
            allocatedPrice = rs.getBigDecimal("allocated_price");  // May be null
        }
        rs.close();
        ps.close();

        // Determine if auction is closed
        if (auctionFound) {
            isClosed = endTime.before(new java.sql.Timestamp(System.currentTimeMillis()));
        }

        // If found, fetch related data
        if (auctionFound) {
            // B) GET SIMILAR ITEMS
            String sqlSimilar =
                "SELECT a2.AUC_ID, p2.name " +
                "FROM auction a2 " +
                "JOIN productbook p2 ON a2.P_ID = p2.P_ID " +
                "WHERE p2.language = ? AND a2.AUC_ID <> ? " +
                "ORDER BY a2.end_datetime " +
                "LIMIT 5";
            
            ps = con.prepareStatement(sqlSimilar);
            ps.setString(1, language);
            ps.setInt(2, aucId);
            rs = ps.executeQuery();
            
            while (rs.next()) {
                Map<String, String> item = new HashMap<>();
                item.put("id", String.valueOf(rs.getInt("AUC_ID")));
                item.put("name", rs.getString("name"));
                similarItems.add(item);
            }
            rs.close();
            ps.close();

            // C) GET BID HISTORY
            // Note: max_bid_amount is NOT selected for privacy
            String sqlHistory =
                "SELECT b.bid_amount, b.sent_datetime, " +
                "       u.user_name AS bidder_name " +
                "FROM bid b " +
                "JOIN end_user u ON b.E_U_ID = u.E_U_ID " +
                "WHERE b.AUC_ID = ? AND b.P_ID = ? " +
                "ORDER BY b.bid_amount DESC";

            ps = con.prepareStatement(sqlHistory);
            ps.setInt(1, aucId);
            ps.setInt(2, pId);
            rs = ps.executeQuery();

            while (rs.next()) {
                Map<String, Object> bid = new HashMap<>();
                bid.put("bidder", rs.getString("bidder_name"));
                bid.put("amount", rs.getBigDecimal("bid_amount"));
                bid.put("time", rs.getTimestamp("sent_datetime"));
                bidHistory.add(bid);
            }
        }

    } catch (Exception e) {
        e.printStackTrace();
        errorMsg = e.getMessage();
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
    <title>Auction Detail</title>
    <style>
        body { font-family: Arial, sans-serif; background: #f5f7fb; margin: 0; }
        .navbar { background: #3f51b5; color: white; padding: 12px 24px; display: flex; justify-content: space-between; align-items: center; }
        .navbar a { color: white; text-decoration: none; margin-left: 15px; font-weight: bold; }
        .container { padding: 30px 40px; }
        .card { background: #fff; border-radius: 8px; padding: 20px; box-shadow: 0 3px 8px rgba(0,0,0,0.07); margin-bottom: 20px; }
        .subtitle { color: #555; }
        .layout { display: grid; grid-template-columns: 2fr 1.5fr; gap: 30px; }
        .field-label { font-weight: bold; }
        .message { padding: 8px 12px; border-radius: 4px; margin-bottom: 15px; font-size: 13px; }
        .message.ok { background: #e6ffe6; color: #006400; }
        .message.err { background: #ffe6e6; color: #b00020; }
        table { width: 100%; border-collapse: collapse; font-size: 13px; }
        th, td { padding: 6px 8px; border-bottom: 1px solid #eee; }
        th { background: #f0f1f8; text-align: left; }
        input[type="number"] { width: 100%; padding: 6px 8px; margin-bottom: 10px; border-radius: 4px; border: 1px solid #ccc; box-sizing: border-box; }
        .btn { padding: 8px 14px; background: #3f51b5; border-radius: 4px; border: none; color: white; cursor: pointer; font-size: 13px; font-weight: bold; text-decoration: none; }
        .btn:hover { background: #32408f; }
        .back { margin-bottom: 15px; display: inline-block; font-size: 13px; }
        ul.similar { padding-left: 18px; margin: 0; }
        ul.similar li { margin-bottom: 4px; }
    </style>
</head>
<body>

<div class="navbar">
    <div>Auction House</div>
    <div>
        Logged in as <strong><%= currentUser %></strong>
        <a href="success.jsp">Dashboard</a>
        <a href="listAuctions.jsp">All Auctions</a>
        <a href="logout.jsp">Log out</a>
    </div>
</div>

<div class="container">
    <a class="back btn" href="listAuctions.jsp"> Back to All Auctions</a>

    <% if (errorMsg != null) { %>
        <div class="message err">Error loading data: <%= errorMsg %></div>
    <% } %>

    <% if (!auctionFound && errorMsg == null) { %>
        <div class="card">
            <h2>Auction not found</h2>
            <p class="subtitle">This auction does not exist or has been removed.</p>
        </div>
    <% } else if (auctionFound) { %>

        <%-- Feedback Messages --%>
        <% if ("success".equals(msg)) { %>
            <div class="message ok">Your bid was placed successfully.</div>
        <% } else if ("created".equals(msg)) { %>
            <div class="message ok">Your auction was created successfully.</div>
        <% } else if ("low".equals(msg)) { %>
            <div class="message err">Your bid must be higher than the current bid.</div>
        <% } else if ("error".equals(msg)) { %>
            <div class="message err">Something went wrong while placing your bid.</div>
        <% } else if ("maxlow".equals(msg)) { %>
            <div class="message err">Max auto-bid must be greater than the bid amount you entered.</div>
        <% } %>

        <div class="layout">
            <div>
                <div class="card">
                    <h2><%= bookName %></h2>
                    <p class="subtitle">
                        by <strong><%= author %></strong> &bull;
                        <%= language %> &bull;
                        ISBN: <%= isbn %>
                    </p>
                    
                    <p><strong>Condition:</strong> <%= bookCondition %></p>
                    
                    <p><strong>Type:</strong> <%= type %></p>

                    <p>
                        <span class="field-label">Seller:</span> <%= sellerName %><br>
                        <span class="field-label">Starts:</span> <%= startTime %><br>
                        <span class="field-label">Ends:</span> <%= endTime %>
                    </p>

                    <p>
                        <span class="field-label" style="font-size: 1.2em; color: #3f51b5;">Current Bid:</span>
                        <span style="font-size: 1.2em; font-weight: bold;">$<%= currentBid %></span>
                    </p>
                </div>

                <div class="card">
                    <h3>Similar Items (same language)</h3>
                    <ul class="similar">
                        <% if (similarItems.isEmpty()) { %>
                            <li>No similar items found.</li>
                        <% } else { 
                             for (Map<String, String> item : similarItems) { %>
                                <li>
                                    <a href="viewAuction.jsp?aucId=<%= item.get("id") %>">
                                        <%= item.get("name") %>
                                    </a>
                                </li>
                        <%   }
                           } %>
                    </ul>
                </div>
            </div>

            <div>
                <% if (isClosed) { %>
                <div class="card">
                    <h3>Auction is Closed</h3>
                    <% 
                    // Determine winner based on reserve price logic
                    boolean hasWinner = false;
                    String winnerName = null;
                    BigDecimal winnerAmount = null;
                    
                    if (!bidHistory.isEmpty()) {
                        winnerName = (String) bidHistory.get(0).get("bidder");
                        winnerAmount = (BigDecimal) bidHistory.get(0).get("amount");
                        
                        // Check if reserve is set and if highest bid meets it
                        if (allocatedPrice == null || winnerAmount.compareTo(allocatedPrice) >= 0) {
                            hasWinner = true;
                        }
                    }
                    
                    if (hasWinner) { %>
                    <p>Winner: <strong><%= winnerName %></strong> at <strong>$<%= winnerAmount %></strong></p>
                    <% } else if (!bidHistory.isEmpty() && allocatedPrice != null) { %>
                    <p>No Winner</p>
                    <% } else { %>
                    <p>No Winner</p>
                    <% } %>
                </div>
                <% } else { %>
                <div class="card">
                    <h3>Place a Bid</h3>
                    <p class="subtitle">
                        You are logged in as <strong><%= currentUser %></strong>.
                        Your bid must be greater than $<%= currentBid %>.
                    </p>
                    <form action="placeBid.jsp" method="post">
                        <input type="hidden" name="aucId" value="<%= aucId %>">
                        <label class="field-label" for="bidAmount">Bid amount ($)</label>
                        <input type="number" id="bidAmount" name="bidAmount"
                               step="0.01" min="0" required>
                        <!-- small inline client message removed; top banner used for errors -->
                        <!-- Optional automatic bidding fields -->
                        <label class="field-label" for="maxBidAmount">Max auto-bid (optional, $)</label>
                        <input type="number" id="maxBidAmount" name="maxBidAmount"
                               step="0.01" min="0">

                        <label class="field-label" for="bidIncrement">Bid increment (optional, $)</label>
                        <input type="number" id="bidIncrement" name="bidIncrement"
                               step="0.01" min="0">
                        <button type="submit" class="btn">Place Bid</button>
                    </form>
                </div>
                <% } %>

                <div class="card">
                    <h3>Bid History</h3>
                    <table>
                        <thead>
                            <tr>
                                <th>Bidder</th>
                                <th>Bid Amount</th>
                                <th>Time</th>
                            </tr>
                        </thead>
                        <tbody>
                        <% if (bidHistory.isEmpty()) { %>
                            <tr><td colspan="3">No bids yet. Be the first!</td></tr>
                        <% } else { 
                             for (Map<String, Object> bid : bidHistory) { %>
                            <tr>
                                <td><%= bid.get("bidder") %></td>
                                <td>$<%= bid.get("amount") %></td>
                                <td><%= bid.get("time") %></td>
                            </tr>
                        <%   }
                           } %>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    <% } %>
</div>

</body>
<script>
// Client-side validation for sample project viewAuction.jsp: show top banner on error
(function(){
    try {
        var form = document.querySelector('form[action="placeBid.jsp"]');
        if (!form) return;

        function ensureBanner() {
            var container = document.querySelector('.container');
            var banner = document.getElementById('clientMaxlowBanner');
            if (!banner) {
                banner = document.createElement('div');
                banner.id = 'clientMaxlowBanner';
                banner.className = 'message err';
                banner.style.display = 'none';
                // Insert banner directly after the "Back to All Auctions" link if present,
                // otherwise fall back to inserting near the top of the container.
                var backLink = document.querySelector('.back');
                if (backLink && backLink.parentNode) {
                    backLink.parentNode.insertBefore(banner, backLink.nextSibling);
                } else if (container) {
                    container.insertBefore(banner, container.firstChild.nextSibling);
                }
            }
            return banner;
        }

        var banner = ensureBanner();

        form.addEventListener('submit', function(e){
            var bid = parseFloat(document.getElementById('bidAmount').value || '');
            var maxVal = (document.getElementById('maxBidAmount').value || '').trim();
            if (maxVal !== '') {
                var max = parseFloat(maxVal);
                if (isNaN(max) || max <= bid) {
                    e.preventDefault();
                    banner.textContent = 'Max auto-bid must be greater than the bid amount you entered.';
                    banner.style.display = 'block';
                    return false;
                }
            }
            banner.style.display = 'none';
        });

        // hide banner when user edits
        var bidEl = document.getElementById('bidAmount');
        var maxEl = document.getElementById('maxBidAmount');
        if (bidEl) bidEl.addEventListener('input', function(){ banner.style.display='none'; });
        if (maxEl) maxEl.addEventListener('input', function(){ banner.style.display='none'; });

    } catch(e) {}
})();
</script>
</html>