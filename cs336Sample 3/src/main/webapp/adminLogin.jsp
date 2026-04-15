<%@ page language="java" contentType="text/html; charset=UTF-8"
         pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Admin Login</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            background: #f5f7fb;
            display: flex;
            justify-content: center;
            align-items: center;
            min-height: 100vh;
            margin: 0;
        }
        .card {
            background: #ffffff;
            padding: 30px 40px;
            border-radius: 10px;
            box-shadow: 0 4px 12px rgba(0,0,0,0.08);
            width: 360px;
        }
        h1 {
            margin-top: 0;
            text-align: center;
            color: #333;
        }
        label {
            display: block;
            margin-bottom: 6px;
            font-weight: bold;
            color: #555;
        }
        input[type="text"],
        input[type="password"] {
            width: 100%;
            padding: 8px 10px;
            margin-bottom: 15px;
            border-radius: 4px;
            border: 1px solid #ccc;
            box-sizing: border-box;
        }
        .btn {
            width: 100%;
            padding: 10px;
            border-radius: 4px;
            border: none;
            cursor: pointer;
            background: #3f51b5;
            color: white;
            font-weight: bold;
            font-size: 14px;
        }
        .btn:hover {
            background: #32408f;
        }
        .error {
            background: #ffe6e6;
            color: #b00020;
            padding: 8px 10px;
            margin-bottom: 15px;
            border-radius: 4px;
            font-size: 13px;
        }
        .info-link {
            margin-top: 10px;
            font-size: 12px;
            text-align: center;
        }
        .info-link a {
            color: #3f51b5;
            text-decoration: none;
        }
        .demo {
            font-size: 11px;
            color: #777;
            margin-top: 8px;
            text-align: center;
        }
    </style>
</head>
<body>

<div class="card">
    <h1>Admin Login</h1>

    <%
        String error = request.getParameter("error");
        if ("1".equals(error)) {
    %>
        <div class="error">Invalid admin username or password.</div>
    <% } else if ("2".equals(error)) { %>
        <div class="error">Please enter both username and password.</div>
    <% } %>

    <form action="adminCheckLogin.jsp" method="post">
        <label for="username">Admin Username</label>
        <input type="text" id="username" name="username"
               placeholder="e.g. admin_user" required>

        <label for="password">Admin Password</label>
        <input type="password" id="password" name="password"
               placeholder="Your password" required>

        <button type="submit" class="btn">Sign In as Admin</button>
    </form>

    <div class="demo">
        Demo admin (from <b>admin</b> table):<br>
        user: <code>admin_user</code>, pass: <code>Admin@123</code>
    </div>

    <div class="info-link">
        Back to <a href="login.jsp">user login</a>
    </div>
</div>

</body>
</html>
