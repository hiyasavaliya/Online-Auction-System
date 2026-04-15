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

    int adminCount = 0;
    int repCount   = 0;
    int userCount  = 0;
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>People View – Admin</title>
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
        .btn {
            display: inline-block;
            padding: 8px 14px;
            background: #3f51b5;
            color: white;
            border: none;
            border-radius: 4px;
            cursor: pointer;
            font-weight: bold;
            font-size: 13px;
            text-decoration: none;
        }
        .btn:hover {
            background: #32408f;
        }
        /* Modal styles */
        dialog {
            border: none;
            border-radius: 8px;
            box-shadow: 0 3px 8px rgba(0,0,0,0.07);
            padding: 20px;
            max-width: 400px;
        }
        dialog::backdrop {
            background: rgba(0,0,0,0.5);
        }
        dialog form {
            margin: 0;
        }
        dialog label {
            display: block;
            margin-top: 10px;
            font-weight: bold;
            font-size: 13px;
            color: #444;
        }
        dialog input[type="text"],
        dialog input[type="password"] {
            width: 100%;
            padding: 8px 10px;
            margin-top: 4px;
            border-radius: 4px;
            border: 1px solid #ccc;
            box-sizing: border-box;
            font-size: 13px;
        }
        dialog .btn {
            margin-top: 15px;
            padding: 9px 16px;
            background: #3f51b5;
            border-radius: 4px;
            border: none;
            color: white;
            cursor: pointer;
            font-size: 14px;
            font-weight: bold;
        }
        dialog .btn:hover {
            background: #32408f;
        }
        dialog button[id="customer_rep_modal_close"] {
            background: #ccc;
            color: #333;
        }
        dialog button[id="customer_rep_modal_close"]:hover {
            background: #bbb;
        }
        dialog button[type="submit"] {
            background: #3f51b5;
        }
        dialog button[type="submit"]:hover {
            background: #32408f;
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

	<!--  Customer Representative Modal -->
	<dialog id=customer_rep_modal>		
		
		<form action="AddCustomerRepresentative.jsp" method="post">
	        <label for="username">Username</label>
	        <input type="text" id="username" name="username"
	               placeholder="e.g. anna" required>
	
	        <label for="password">Password</label>
	        <input type="password" id="password" name="password"
	               placeholder="Password" required>
	
	        <div style="display: flex; justify-content: space-between; margin-top: 15px;">
	            <button type="submit" class="btn">Create New User</button>
	            <button type="button" class = "btn" id="customer_rep_modal_close" style="background: #ccc; color: #333; margin-left:10px;">Cancel</button>
	        </div>
    	</form>
		
		
	</dialog>

    <h2>People View</h2>
    <p class="subtitle">
        Overview of administrators, customer representatives, and buyers/sellers.
    </p>

    <!-- Dynamic search (client-side JS) -->
    <div class="search-bar">
        <input type="text" id="peopleSearch"
               placeholder="Search by name, email, description, or bio">
        <button type="button" id="clearSearch">Clear</button>
    </div>

<%
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);

        /* ---- ADMINS ---- */
%>
    <div class="card">
        <h3>Admins</h3>
        <table>
            <tr>
                <th>ID</th>
                <th>User Name</th>
            </tr>
<%
        String sqlAdmins =
            "SELECT Admin_U_ID, user_name FROM admin ORDER BY Admin_U_ID";
        ps = con.prepareStatement(sqlAdmins);
        rs = ps.executeQuery();
        while (rs.next()) {
            adminCount++;
%>
            <tr class="data-row" data-section="admin">
                <td><%= rs.getInt("Admin_U_ID") %></td>
                <td><span class="badge">admin</span><%= rs.getString("user_name") %></td>
            </tr>
<%
        }
        rs.close();
        ps.close();
%>
            <tr class="no-row" data-section="admin"
                style="<%= (adminCount > 0) ? "display:none;" : "" %>">
                <td colspan="4">No admins found.</td>
            </tr>
        </table>
    </div>

    <!-- CUSTOMER REPS -->
    <div class="card">
        <h3>Customer Representatives</h3>
        <button id="customer_rep_modal_open" class="btn" style="margin-bottom: 15px;">Add Customer Rep</button>
        
        <%
        String error = request.getParameter("error");
        if ("1".equals(error)) {
	    %>
	        <div class="error">Invalid username or password. Please try again.</div>
	    <%
	        } else if ("2".equals(error)) {
	    %>
	        <div class="error">Please enter both username and password.</div>
	    <%
	        } else if ("db".equals(error)) {
	    %>
	        <div class="error">Database error. Please contact the administrator.</div>
	    <%
	        }
	    %>
        
        
        
        <table>
            <tr>
                <th>ID</th>
                <th>User Name</th>
            </tr>
<%
        String sqlReps =
            "SELECT CR_U_ID, user_name " +
            "FROM customer_rep ORDER BY CR_U_ID";
        ps = con.prepareStatement(sqlReps);
        rs = ps.executeQuery();
        while (rs.next()) {
            repCount++;
%>
            <tr class="data-row" data-section="rep">
                <td><%= rs.getInt("CR_U_ID") %></td>
                <td><span class="badge">rep</span><%= rs.getString("user_name") %></td>
            </tr>
<%
        }
        rs.close();
        ps.close();
%>
            <tr class="no-row" data-section="rep"
                style="<%= (repCount > 0) ? "display:none;" : "" %>">
                <td colspan="5">No customer representatives found.</td>
            </tr>
        </table>
    </div>

    <!-- END USERS -->
    <div class="card">
        <h3>End Users (Buyers &amp; Sellers)</h3>
        <table>
            <tr>
                <th>ID</th>
                <th>User Name</th>
                <th>Bio</th>
            </tr>
<%
        String sqlUsers =
            "SELECT E_U_ID, user_name, bio " +
            "FROM end_user ORDER BY E_U_ID";
        ps = con.prepareStatement(sqlUsers);
        rs = ps.executeQuery();
        while (rs.next()) {
            userCount++;
%>
            <tr class="data-row" data-section="user">
                <td><%= rs.getInt("E_U_ID") %></td>
                <td><span class="badge">user</span><%= rs.getString("user_name") %></td>
                <td><%= rs.getString("bio") %></td>
            </tr>
<%
        }
        rs.close();
        ps.close();
%>
            <tr class="no-row" data-section="user"
                style="<%= (userCount > 0) ? "display:none;" : "" %>">
                <td colspan="5">No buyers/sellers found.</td>
            </tr>
        </table>
    </div>

<%
    } catch (Exception e) {
        e.printStackTrace();
%>
    <div class="card">
        <p>Error loading people: <%= e.getMessage() %></p>
    </div>
<%
    } finally {
        try { if (rs != null) rs.close(); } catch (Exception ignore) {}
        try { if (ps != null) ps.close(); } catch (Exception ignore) {}
        try { if (con != null) con.close(); } catch (Exception ignore) {}
    }
%>
</div>

<!-- Dynamic client-side filtering -->
<script>
(function () {
    const input = document.getElementById('peopleSearch');
    const clearBtn = document.getElementById('clearSearch');

    function applyFilter() {
        const q = input.value.toLowerCase();
        const sections = ['admin', 'rep', 'user'];

        sections.forEach(section => {
            let anyVisible = false;
            const rows = document.querySelectorAll(
                '.data-row[data-section="' + section + '"]'
            );
            rows.forEach(row => {
                const text = row.textContent.toLowerCase();
                const match = !q || text.includes(q);
                row.style.display = match ? '' : 'none';
                if (match) anyVisible = true;
            });

            const msgRow = document.querySelector(
                '.no-row[data-section="' + section + '"]'
            );
            if (msgRow) {
                msgRow.style.display = anyVisible ? 'none' : '';
            }
        });
    }

    input.addEventListener('input', applyFilter);

    clearBtn.addEventListener('click', function () {
        input.value = '';
        applyFilter();
    });

    // Ensure "no X found" messages are correct on first load
    window.addEventListener('DOMContentLoaded', applyFilter);
})();
</script>
	
	
	
<!-- Used to handle modal events -->
<script>

	const cr_modal_open_button = document.getElementById("customer_rep_modal_open");
	const cr_modal = document.getElementById("customer_rep_modal");
	const cr_modal_close_button = document.getElementById("customer_rep_modal_close");
	
	
	cr_modal_open_button.addEventListener("click", () => {
		cr_modal.showModal()
	});
	
	cr_modal_close_button.addEventListener("click", () => {
		cr_modal.close()
	})
	
	
</script>


</body>
</html>