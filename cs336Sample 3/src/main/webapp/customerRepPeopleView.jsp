<%@ page language="java" contentType="text/html; charset=UTF-8"
         pageEncoding="UTF-8" import="java.sql.*" %>
<%@ include file="dbconfig.jspf" %>

<%
    String user = (String) session.getAttribute("user");
    String role = (String) session.getAttribute("currentRole");
    if (user == null || role == null || !"customer_rep".equals(role)) {
        response.sendRedirect("login.jsp");
        return;
    }

    Connection con = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    int userCount = 0;
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>People View – Customer Rep</title>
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
            padding: 5px 10px;
            background: #3f51b5;
            color: white;
            border: none;
            border-radius: 4px;
            cursor: pointer;
            font-size: 12px;
            text-decoration: none;
        }
        .btn:hover {
            background: #32408f;
        }
        .btn-danger {
            background: #dc3545;
        }
        .btn-danger:hover {
            background: #c82333;
        }
        .message {
            padding: 8px 10px;
            margin-bottom: 15px;
            border-radius: 4px;
            font-size: 13px;
            width: 350px;
        }
        .message.ok {
            background: #e8f5e9;
            color: #2e7d32;
        }
        .message.err {
            background: #ffe6e6;
            color: #b00020;
        }
        .flash-wrapper {
            margin: 20px 0 20px;
        }
        .modal {
            display: none;
            position: fixed;
            z-index: 1000;
            left: 0;
            top: 0;
            width: 100%;
            height: 100%;
            background-color: rgba(0,0,0,0.5);
        }
        .modal.active {
            display: flex;
            align-items: center;
            justify-content: center;
        }
        .modal-content {
            background: white;
            padding: 30px;
            border-radius: 8px;
            box-shadow: 0 5px 20px rgba(0,0,0,0.3);
            width: 90%;
            max-width: 500px;
        }
        .modal-header {
            font-size: 24px;
            font-weight: bold;
            margin-bottom: 20px;
            color: #333;
        }
        .modal-close {
            float: right;
            font-size: 28px;
            font-weight: bold;
            color: #aaa;
            cursor: pointer;
            background: none;
            border: none;
            padding: 0;
        }
        .modal-close:hover {
            color: #000;
        }
        .form-group {
            margin-bottom: 15px;
        }
        .form-group label {
            display: block;
            margin-bottom: 5px;
            font-weight: bold;
            color: #333;
            font-size: 13px;
        }
        .form-group input,
        .form-group textarea {
            width: 100%;
            padding: 8px;
            border: 1px solid #ccc;
            border-radius: 4px;
            font-size: 13px;
            box-sizing: border-box;
        }
        .form-group textarea {
            resize: vertical;
            min-height: 80px;
        }
        .modal-buttons {
            display: flex;
            gap: 10px;
            justify-content: flex-end;
            margin-top: 20px;
        }
        .modal-buttons button {
            padding: 8px 16px;
            border: none;
            border-radius: 4px;
            cursor: pointer;
            font-size: 13px;
            font-weight: bold;
        }
        .btn-save {
            background: #3f51b5;
            color: white;
        }
        .btn-save:hover {
            background: #32408f;
        }
        .btn-cancel {
            background: #ccc;
            color: #333;
        }
        .btn-cancel:hover {
            background: #bbb;
        }
        .password-field {
            position: relative;
        }
        .password-field input {
            padding-right: 35px;
        }
        .toggle-password {
            position: absolute;
            right: 8px;
            top: 50%;
            transform: translateY(-50%);
            background: none;
            border: none;
            cursor: pointer;
            color: #666;
            font-size: 18px;
            padding: 0;
            width: 24px;
            height: 24px;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        .toggle-password:hover {
            color: #333;
        }
    </style>
</head>
<body>

<div class="navbar">
    <div>Auction House – Customer Rep</div>
    <div>
        Logged in as <strong><%= user %></strong>
        <a href="logout.jsp">Log out</a>
    </div>
</div>

<div class="container">

    <h2>People View</h2>
    <a href="customerRepDashboard.jsp" class="btn" style="margin-bottom: 20px;">Back to Dashboard</a>

<br/>
<br/>

<div class="flash-wrapper">
<%
     String msg = request.getParameter("msg");
     String error = request.getParameter("error");
     if ("edited".equals(msg)) {
 %>
     <div class="message ok">User updated successfully.</div>
 <%
     } else if ("deleted".equals(msg)) {
 %>
     <div class="message ok">User deleted successfully.</div>
 <%
     } else if (error != null) {
 %>
    <div class="message err">Error: <%= error %></div>
 <%
     }
 %>
</div>

    <div class="search-bar">
        <input type="text" id="peopleSearch"
               placeholder="Search by name or bio">
        <button type="button" id="clearSearch">Clear</button>
    </div>

    <!-- END USERS -->
    <div class="card">
        <h3>End Users (Buyers &amp; Sellers)</h3>
        <table>
            <tr>
                <th>ID</th>
                <th>User Name</th>
                <th>Bio</th>
                <th>Actions</th>
            </tr>
<%
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        con = DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);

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
                <td>
                    <button class="btn" onclick="openEditModal(<%= rs.getInt("E_U_ID") %>, '<%= rs.getString("user_name").replace("'", "\\'") %>', '<%= rs.getString("bio").replace("'", "\\'") %>')">Edit</button>
                    <button class="btn btn-danger" onclick="deleteUser(<%= rs.getInt("E_U_ID") %>, '<%= rs.getString("user_name") %>')">Delete</button>
                </td>
            </tr>
<%
        }
        rs.close();
        ps.close();
%>
            <tr class="no-row" data-section="user"
                style="<%= (userCount > 0) ? "display:none;" : "" %>">
                <td colspan="4">No buyers/sellers found.</td>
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

<script>
(function () {
    const input = document.getElementById('peopleSearch');
    const clearBtn = document.getElementById('clearSearch');

    function applyFilter() {
        const q = input.value.toLowerCase();
        const rows = document.querySelectorAll('.data-row[data-section="user"]');
        let anyVisible = false;
        rows.forEach(row => {
            const text = row.textContent.toLowerCase();
            const match = !q || text.includes(q);
            row.style.display = match ? '' : 'none';
            if (match) anyVisible = true;
        });

        const msgRow = document.querySelector('.no-row[data-section="user"]');
        if (msgRow) {
            msgRow.style.display = anyVisible ? 'none' : '';
        }
    }

    input.addEventListener('input', applyFilter);

    clearBtn.addEventListener('click', function () {
        input.value = '';
        applyFilter();
    });

    window.addEventListener('DOMContentLoaded', applyFilter);
})();

function deleteUser(id, username) {
        const form = document.createElement('form');
        form.method = 'post';
        form.action = 'updateUser.jsp';
        form.innerHTML = '<input name="action" value="delete"><input name="id" value="' + id + '">';
        document.body.appendChild(form);
        form.submit();
}
</script>

<script>
    // Hide success message after 5 seconds
    setTimeout(function() {
        var msg = document.querySelector('.message');
        if (msg) {
            msg.style.display = 'none';
        }
    }, 5000);
</script>

<!-- Edit User Modal -->
<div id="editModal" class="modal">
    <div class="modal-content">
        <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px;">
            <div class="modal-header">Edit User</div>
            <button class="modal-close" onclick="closeEditModal()">&times;</button>
        </div>
        <form id="editForm" method="post" action="updateUser.jsp">
            <input type="hidden" name="action" value="edit">
            <input type="hidden" name="id" id="editUserId">
            <input type="hidden" name="originalPassword" id="originalPassword">
            
            <div class="form-group">
                <label for="editUsername">Username</label>
                <input type="text" id="editUsername" name="username" required>
            </div>
            
            <div class="form-group">
                <label for="editPassword">Password</label>
                <div class="password-field">
                    <input type="password" id="editPassword" name="password" required>
                    <button type="button" class="toggle-password" onclick="togglePasswordVisibility()">👁️</button>
                </div>
            </div>
            
            <div class="form-group">
                <label for="editBio">Bio</label>
                <textarea id="editBio" name="bio"></textarea>
            </div>
            
            <div class="modal-buttons">
                <button type="button" class="btn-cancel" onclick="closeEditModal()">Cancel</button>
                <button type="submit" class="btn-save">Save Changes</button>
            </div>
        </form>
    </div>
</div>

<script>
    function openEditModal(id, username, bio) {
        // Fetch the current password from the server
        fetch('getUserPassword.jsp?id=' + id)
            .then(response => response.text())
            .then(password => {
                document.getElementById('editUserId').value = id;
                document.getElementById('editUsername').value = username;
                document.getElementById('editPassword').value = password;
                document.getElementById('originalPassword').value = password;
                document.getElementById('editBio').value = bio || '';
                document.getElementById('editModal').classList.add('active');
            })
            .catch(error => {
                console.error('Error fetching password:', error);
                // Fallback: open modal without password (user will need to enter it)
                document.getElementById('editUserId').value = id;
                document.getElementById('editUsername').value = username;
                document.getElementById('editPassword').value = '';
                document.getElementById('originalPassword').value = '';
                document.getElementById('editBio').value = bio || '';
                document.getElementById('editModal').classList.add('active');
            });
    }
    
    function closeEditModal() {
        document.getElementById('editModal').classList.remove('active');
    }
    
    function togglePasswordVisibility() {
        const passwordField = document.getElementById('editPassword');
        const toggleBtn = document.querySelector('.toggle-password');
        
        if (passwordField.type === 'password') {
            passwordField.type = 'text';
            toggleBtn.textContent = '👁️‍🗨️';
        } else {
            passwordField.type = 'password';
            toggleBtn.textContent = '👁️';
        }
    }
    
    // Close modal when clicking outside of it
    window.onclick = function(event) {
        var modal = document.getElementById('editModal');
        if (event.target == modal) {
            closeEditModal();
        }
    }
</script>

</body>
</html>
