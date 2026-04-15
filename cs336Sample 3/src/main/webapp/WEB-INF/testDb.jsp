<%@ page import="java.sql.*" %>
<!DOCTYPE html>
<html>
<head><meta charset="UTF-8"><title>DB Test</title></head>
<body>
<pre>
<%
    String dbPass = "admin12345";   // same password as above

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        out.println("Driver loaded OK");

        Connection con = DriverManager.getConnection(
            "jdbc:mysql://localhost:3306/auction_db"
            + "?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC",
            "root",
            dbPass
        );
        out.println("\nConnection OK\n");

        PreparedStatement ps = con.prepareStatement(
            "SELECT user_name, password FROM end_user"
        );
        ResultSet rs = ps.executeQuery();

        out.println("Rows in end_user:");
        while (rs.next()) {
            out.println("  " + rs.getString("user_name")
                        + " / " + rs.getString("password"));
        }

        rs.close();
        ps.close();
        con.close();
    } catch (Exception e) {
        out.println("ERROR:");
        e.printStackTrace(new java.io.PrintWriter(out));
    }
%>
</pre>
</body>
</html>
