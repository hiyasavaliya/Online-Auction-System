<%@ page language="java" contentType="text/html; charset=UTF-8"
         pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Auction Login</title>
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
            width: 350px;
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
    </style>
</head>
<body>

<div class="card">
    <h1>Login</h1>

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

    <form action="checkLoginDetails.jsp" method="post">
        <label for="username">Username</label>
        <input type="text" id="username" name="username"
               placeholder="e.g. anna" required>

        <label for="password">Password</label>
        <input type="password" id="password" name="password"
               placeholder="Your password" required>

        <button type="submit" class="btn">Sign In</button>
        <button type="button" class="btn" style="margin-top: 10px;"
        onclick="window.location.href='signup.jsp'">
    Create New Account
</button>
    </form>
</div>

</body>
</html>
