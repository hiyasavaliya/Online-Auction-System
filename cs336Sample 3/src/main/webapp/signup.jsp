<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <title>Sign Up - Auction System</title>

    <style>
        body {
            font-family: Arial, sans-serif;
            background-color: #f5f7ff;
            margin: 0;
            padding: 0;
        }

        .container {
            width: 350px;
            background: #ffffff;
            margin: 70px auto;
            padding: 30px 35px;
            border-radius: 12px;
            box-shadow: 0px 4px 18px rgba(0, 0, 0, 0.1);
        }

        h2 {
            text-align: center;
            margin-bottom: 25px;
            font-size: 26px;
            color: #1a1a1a;
        }

        label {
            display: block;
            margin-top: 12px;
            font-size: 14px;
            color: #333;
        }

        input, select {
            width: 100%;
            padding: 11px;
            margin-top: 6px;
            border: 1px solid #ccd1e4;
            border-radius: 6px;
            font-size: 15px;
            outline: none;
            box-sizing: border-box;
        }

        input:focus, select:focus {
            border-color: #4a63e7;
            box-shadow: 0 0 5px rgba(74, 99, 231, 0.3);
        }

        .error {
            color: red;
            text-align: center;
            margin-bottom: 10px;
            font-size: 14px;
        }

        /* BLUE BUTTON TO MATCH LOGIN PAGE */
        .signup-btn {
            width: 100%;
            padding: 12px;
            background: #3849d8;  /* Same Blue as Login */
            color: white;
            border: none;
            border-radius: 6px;
            font-size: 16px;
            margin-top: 20px;
            cursor: pointer;
            transition: 0.3s;
        }

        .signup-btn:hover {
            background: #2f3fb8;  /* Slightly darker hover */
        }

        .login-link {
            text-align: center;
            margin-top: 15px;
        }

        .login-link a {
            color: #4a63e7;
            text-decoration: none;
            font-weight: bold;
        }

        .login-link a:hover {
            text-decoration: underline;
        }

    </style>
</head>
<body>

<div class="container">

    <h2>Create Account</h2>

    <% if (request.getParameter("error") != null) { %>
        <p class="error"><%= request.getParameter("error") %></p>
    <% } %>

    <form action="saveSignup.jsp" method="post">

        <label>Username</label>
        <input type="text" name="username" placeholder="Enter username" required>

        <label>Email</label>
        <input type="email" name="email" placeholder="Enter email address" required>

        <label>Password</label>
        <input type="password" name="password" placeholder="Create a password" required>

        <label>Bio</label>
        <input type="text" name="bio" placeholder="Tell us about yourself" required>

        <label>User Type</label>
        <select name="description" required>
            <option value="Buyer">Buyer</option>
            <option value="Seller">Seller</option>
        </select>

        <button type="submit" class="signup-btn">Create Account</button>
    </form>

    <div class="login-link">
        Already have an account? <a href="login.jsp">Login</a>
    </div>

</div>

</body>
</html>
