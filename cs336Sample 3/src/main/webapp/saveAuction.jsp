<%@ page language="java" contentType="text/html; charset=UTF-8"
         pageEncoding="UTF-8" import="java.sql.*, java.math.BigDecimal" %>
<%@ include file="dbconfig.jspf" %>

<%
    String currentUser = (String) session.getAttribute("user");
    if (currentUser == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    request.setCharacterEncoding("UTF-8");

    String name        = request.getParameter("name");
    String author      = request.getParameter("author");
    String language    = request.getParameter("language");
    String isbn        = request.getParameter("isbn");
    String condition   = request.getParameter("condition");
    String bookType    = request.getParameter("bookType");  // Novel, Textbook, or Comic
    String description = request.getParameter("description"); // Now exists in schema
    String startDate   = request.getParameter("startDate");
    String startTime   = request.getParameter("startTime");
    String endDate     = request.getParameter("endDate");
    String endTime     = request.getParameter("endTime");
    String reserveStr  = request.getParameter("reserve");

    // Validation
    if (name == null || name.trim().isEmpty() ||
        author == null || author.trim().isEmpty() ||
        language == null || language.trim().isEmpty() ||
        condition == null || condition.trim().isEmpty() ||
        bookType == null || bookType.trim().isEmpty() ||
        description == null || description.trim().isEmpty() ||
        startDate == null || startDate.trim().isEmpty() ||
        startTime == null || startTime.trim().isEmpty() ||
        endDate == null || endDate.trim().isEmpty() ||
        endTime == null || endTime.trim().isEmpty() ||
        false) {

        // Note: reserve is optional; don't require a starting bid. current_bid will start at 0.
        response.sendRedirect("createAuction.jsp?msg=missing");
        return;
    }

    // Validate bookType is one of the allowed values
    if (!bookType.equals("Novel") && !bookType.equals("Textbook") && !bookType.equals("Comic")) {
        response.sendRedirect("createAuction.jsp?msg=missing");
        return;
    }

    // Validate bookType is one of the allowed values
    if (!bookType.equals("Novel") && !bookType.equals("Textbook") && !bookType.equals("Comic")) {
        response.sendRedirect("createAuction.jsp?msg=missing");
        return;
    }

    // Parse optional reserve (allocated_price)
    BigDecimal reserve = null;
    if (reserveStr != null && !reserveStr.trim().isEmpty()) {
        try {
            reserve = new BigDecimal(reserveStr);
        } catch (NumberFormatException ex) {
            // Invalid reserve value -> treat as missing input
            response.sendRedirect("createAuction.jsp?msg=missing");
            return;
        }
    }

    // Combine date and time into datetime strings
    String startStr = startDate + " " + startTime;
    String endStr = endDate + " " + endTime;

    // Convert to MySQL datetime format "2025-11-10 05:00:00"
    String startDt = startStr + ":00";
    String endDt   = endStr + ":00";
    
    // Debug: log the datetime values being inserted
    System.out.println("DEBUG: startDt = " + startDt);
    System.out.println("DEBUG: endDt = " + endDt);
    System.out.println("DEBUG: current time = " + new java.sql.Timestamp(System.currentTimeMillis()));

    // Validate auction times
    try {
        java.text.SimpleDateFormat sdf = new java.text.SimpleDateFormat("yyyy-MM-dd HH:mm");
        java.util.Date startDateTime = sdf.parse(startStr);
        java.util.Date endDateTime = sdf.parse(endStr);
        java.util.Date now = new java.util.Date();
        
        // Check that end time is in the future
        if (endDateTime.before(now)) {
            response.sendRedirect("createAuction.jsp?msg=pastend");
            return;
        }
        
        // Check that end time is after start time
        if (endDateTime.before(startDateTime)) {
            response.sendRedirect("createAuction.jsp?msg=invalid");
            return;
        }
    } catch (java.text.ParseException e) {
        response.sendRedirect("createAuction.jsp?msg=missing");
        return;
    }

    Connection con = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);
        con.setAutoCommit(false); // Start Transaction

        // 1) Get current user's E_U_ID
        int userId = -1;
        ps = con.prepareStatement("SELECT E_U_ID FROM end_user WHERE user_name = ?");
        ps.setString(1, currentUser);
        rs = ps.executeQuery();
        if (rs.next()) {
            userId = rs.getInt("E_U_ID");
        } else {
            rs.close();
            ps.close();
            con.rollback();
            response.sendRedirect("createAuction.jsp?msg=error1");
            return;
        }
        rs.close();
        ps.close();

        // 2) Insert into productbook (Auto-Increment P_ID)
        // Note: We include description here now
        String sqlProduct =
            "INSERT INTO productbook " +
            " (name, description, `condition`, ISBN, author, publish_date, `language`) " +
            "VALUES (?, ?, ?, ?, ?, CURDATE(), ?)";

        // Use RETURN_GENERATED_KEYS to get the new P_ID
        ps = con.prepareStatement(sqlProduct, Statement.RETURN_GENERATED_KEYS);
        ps.setString(1, name);
        ps.setString(2, description);
        ps.setString(3, condition);
        ps.setString(4, (isbn == null ? "" : isbn));
        ps.setString(5, author);
        ps.setString(6, language);
        ps.executeUpdate();

        // Retrieve generated P_ID
        int newPId = -1;
        rs = ps.getGeneratedKeys();
        if (rs.next()) {
            newPId = rs.getInt(1);
        }
        rs.close();
        ps.close();

        if (newPId == -1) {
            throw new Exception("Failed to generate P_ID");
        }

        // 3) Insert into the appropriate type table (novel, textbook, or comic)
        if ("Novel".equals(bookType)) {
            String sqlNovel = "INSERT INTO novel (genre, series, P_ID) VALUES (?, ?, ?)";
            ps = con.prepareStatement(sqlNovel);
            ps.setString(1, "");  // genre - can be empty or you can add a field for this
            ps.setString(2, "");  // series - can be empty or you can add a field for this
            ps.setInt(3, newPId);
            ps.executeUpdate();
            ps.close();
        } else if ("Textbook".equals(bookType)) {
            String sqlTextbook = "INSERT INTO textbook (course, edition, P_ID) VALUES (?, ?, ?)";
            ps = con.prepareStatement(sqlTextbook);
            ps.setString(1, "");  // course - can be empty or you can add a field for this
            ps.setString(2, "");  // edition - can be empty or you can add a field for this
            ps.setInt(3, newPId);
            ps.executeUpdate();
            ps.close();
        } else if ("Comic".equals(bookType)) {
            String sqlComic = "INSERT INTO comic (genre, type, P_ID) VALUES (?, ?, ?)";
            ps = con.prepareStatement(sqlComic);
            ps.setString(1, "");  // genre - can be empty or you can add a field for this
            ps.setString(2, "");  // type - can be empty or you can add a field for this
            ps.setInt(3, newPId);
            ps.executeUpdate();
            ps.close();
        }

        // 4) Insert into auction (Auto-Increment AUC_ID)
        // Removed 'highest_bid'. 'allocated_price' left null (defaults to NULL)
        String sqlAuction =
            "INSERT INTO auction " +
            " (start_datetime, end_datetime, current_bid, allocated_price, E_U_ID, P_ID) " +
            "VALUES (?, ?, ?, ?, ?, ?)";

        ps = con.prepareStatement(sqlAuction, Statement.RETURN_GENERATED_KEYS);
        ps.setString(1, startDt);
        ps.setString(2, endDt);
        ps.setBigDecimal(3, new java.math.BigDecimal("0.00"));   // current_bid starts at 0 (hidden reserve)
        if (reserve != null) {
            ps.setBigDecimal(4, reserve);
        } else {
            ps.setNull(4, java.sql.Types.DECIMAL);
        }
        ps.setInt(5, userId);
        ps.setInt(6, newPId);
        ps.executeUpdate();

        // Retrieve generated AUC_ID for redirect
        int newAucId = -1;
        rs = ps.getGeneratedKeys();
        if (rs.next()) {
            newAucId = rs.getInt(1);
        }
        ps.close();

        if (newAucId == -1) {
            throw new Exception("Failed to generate AUC_ID");
        }

        con.commit(); // Commit Transaction

        // Redirect with a distinct success message for auction creation
        response.sendRedirect("viewAuction.jsp?aucId=" + newAucId + "&msg=created");

    } catch (Exception e) {
        e.printStackTrace();
        try { if (con != null) con.rollback(); } catch (Exception ignore) {}
        response.sendRedirect("createAuction.jsp?msg=error");
    } finally {
        try { if (rs != null) rs.close(); } catch (Exception ignore) {}
        try { if (ps != null) ps.close(); } catch (Exception ignore) {}
        try { if (con != null) con.close(); } catch (Exception ignore) {}
    }
%>