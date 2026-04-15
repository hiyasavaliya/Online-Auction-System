<%@ page language="java" contentType="text/html; charset=UTF-8"
         pageEncoding="UTF-8"%>
<%
    String currentUser = (String) session.getAttribute("user");
    if (currentUser == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    String msg = request.getParameter("msg");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Create Auction</title>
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
        .card {
            background: #fff;
            border-radius: 8px;
            padding: 20px 24px;
            box-shadow: 0 3px 8px rgba(0,0,0,0.07);
            max-width: 650px;
        }
        label {
            display: block;
            margin-top: 10px;
            font-weight: bold;
            font-size: 13px;
            color: #444;
        }
        input[type="text"],
        input[type="number"],
        input[type="date"],
        input[type="time"],
        textarea {
            width: 100%;
            padding: 8px 10px;
            margin-top: 4px;
            border-radius: 4px;
            border: 1px solid #ccc;
            box-sizing: border-box;
            font-size: 13px;
        }
        textarea {
            resize: vertical;
            min-height: 60px;
        }
        .row {
            display: flex;
            gap: 12px;
        }
        .row > div {
            flex: 1;
        }
        .btn {
            margin-top: 18px;
            padding: 9px 16px;
            background: #3f51b5;
            border-radius: 4px;
            border: none;
            color: white;
            cursor: pointer;
            font-size: 14px;
            font-weight: bold;
        }
        .btn:hover {
            background: #32408f;
        }
        .message {
            margin-bottom: 12px;
            padding: 8px 10px;
            border-radius: 4px;
            font-size: 13px;
        }
        .message.err {
            background: #ffe6e6;
            color: #b00020;
        }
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
    <h2>Create New Auction</h2>

    <div class="card">
        <% if ("error".equals(msg)) { %>
            <div class="message err">
                Something went wrong. Please check your inputs.
            </div>
        <% } else if ("missing".equals(msg)) { %>
            <div class="message err">
                Please fill in all required fields.
            </div>
        <% } else if ("tooshort".equals(msg)) { %>
            <div class="message err">
                Auction duration must be at least 5 minutes. Please adjust your end date/time.
            </div>
        <% } else if ("pastend".equals(msg)) { %>
            <div class="message err">
                The auction end time must be in the future. Please select a valid end date and time.
            </div>
        <% } %>

        <form action="saveAuction.jsp" method="post">
            <label for="name">Book Title *</label>
            <input type="text" id="name" name="name" required>

            <label for="author">Author *</label>
            <input type="text" id="author" name="author" required>

            <div class="row">
                <div>
                    <label for="language">Language *</label>
                    <input type="text" id="language" name="language" value="English" required>
                </div>
                <div>
                    <label for="isbn">ISBN</label>
                    <input type="text" id="isbn" name="isbn">
                </div>
            </div>

            <label for="condition">Condition *</label>
            <input type="text" id="condition" name="condition" placeholder="New / Used / Good / Fair" required>

            <label for="bookType">Book Type *</label>
            <select id="bookType" name="bookType" required style="width: 100%; padding: 8px 10px; margin-top: 4px; border-radius: 4px; border: 1px solid #ccc; font-size: 13px;">
                <option value="">-- Select Type --</option>
                <option value="Novel">Novel</option>
                <option value="Textbook">Textbook</option>
                <option value="Comic">Comic</option>
            </select>

            <label for="description">Short Description *</label>
            <textarea id="description" name="description" required maxlength="50"></textarea>

            <div class="row">
                <div>
                    <label for="startDate">Start Date *</label>
                    <input type="date" id="startDate" name="startDate" required>
                </div>
                <div>
                    <label for="startTime">Start Time *</label>
                    <input type="time" id="startTime" name="startTime" required>
                </div>
            </div>

            <div class="row">
                <div>
                    <label for="endDate">End Date *</label>
                    <input type="date" id="endDate" name="endDate" required>
                </div>
                <div>
                    <label for="endTime">End Time *</label>
                    <input type="time" id="endTime" name="endTime" required>
                </div>
            </div>

            <label for="reserve">Reserve / Minimum (USD) <span style="font-weight:normal;">(optional, kept private)</span></label>
            <input type="number" id="reserve" name="reserve" step="0.01" min="0">

             <button type="submit" class="btn">Create Auction</button>
         </form>
     </div>
 </div>
 </body>
 </html>