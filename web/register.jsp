<%@ page import="java.sql.*, com.ecommerce.DBConnection" %> 
<%@ page contentType="text/html" pageEncoding="UTF-8"%> 
<!DOCTYPE html> 
<html lang="en"> 
<head> 
    <meta charset="UTF-8"> 
    <title>User Registration</title> 
    <style> 
        /* Reset and base */ 
        * { 
            margin: 0; 
            padding: 0; 
            box-sizing: border-box; 
            font-family: "Inter", Arial, sans-serif; 
        } 

        body { 
            min-height: 100vh;
            display: flex; 
            justify-content: center; 
            align-items: center; 
            color: #f1f5f9; /* light gray text */

            /* Background image with overlay */
            background: 
                linear-gradient(rgba(15, 23, 42, 0.85), rgba(15, 23, 42, 0.85)), 
                url('https://images.pexels.com/photos/7621533/pexels-photo-7621533.jpeg?auto=compress&cs=tinysrgb&w=1600') 
                center/cover no-repeat;
        } 

        .form-container { 
            background: rgba(30, 41, 59, 0.95); /* dark semi-transparent card */ 
            padding: 40px 35px; 
            border-radius: 14px; 
            box-shadow: 0 10px 30px rgba(0,0,0,0.8); 
            width: 400px; 
            animation: fadeIn 0.8s ease-in-out; 
        } 

        .form-container h2 { 
            text-align: center; 
            color: #38bdf8; /* cyan neon */ 
            font-size: 2em; 
            font-weight: 600; 
            margin-bottom: 25px; 
        } 

        label { 
            display: block; 
            margin-top: 15px; 
            font-weight: 500; 
            color: #e2e8f0; 
        } 

        input, textarea, select { 
            width: 100%; 
            padding: 10px 12px; 
            margin-top: 6px; 
            border: 1px solid #334155; 
            border-radius: 8px; 
            font-size: 0.95em; 
            background: #0f172a; /* almost black */ 
            color: #f1f5f9; 
            transition: all 0.3s ease; 
        } 

        input:focus, textarea:focus, select:focus { 
            outline: none; 
            border-color: #38bdf8; 
            box-shadow: 0 0 8px rgba(56,189,248,0.7); 
        } 

        button { 
            margin-top: 25px; 
            padding: 12px; 
            width: 100%; 
            border: none; 
            background: #38bdf8; 
            color: #0f172a; 
            font-weight: bold; 
            font-size: 1em; 
            border-radius: 8px; 
            cursor: pointer; 
            transition: all 0.3s ease; 
        } 

        button:hover { 
            background: #0ea5e9; 
            color: #ffffff; 
            transform: translateY(-2px); 
            box-shadow: 0 6px 15px rgba(56,189,248,0.5); 
        } 

        .success, .error { 
            text-align: center; 
            margin-top: 15px; 
            font-weight: 500; 
        } 

        .success { 
            color: #34d399; /* neon green */ 
        } 

        .error { 
            color: #f87171; /* soft red */ 
        } 

        a { 
            color: #38bdf8; 
            text-decoration: none; 
            transition: color 0.3s ease; 
        } 

        a:hover { 
            color: #7dd3fc; 
            text-decoration: underline; 
        } 

        @keyframes fadeIn { 
            from { opacity: 0; transform: translateY(-20px); } 
            to { opacity: 1; transform: translateY(0); } 
        } 

        @media(max-width: 420px) { 
            .form-container { 
                width: 90%; 
                padding: 30px 20px; 
            } 
        } 
    </style> 
</head> 
<body> 
    <div class="form-container"> 
        <h2>User Registration</h2> 
        <form method="post" action="register.jsp"> 
            <label>Full Name:</label> 
            <input type="text" name="fullname" required> 

            <label>Email:</label> 
            <input type="email" name="email" required> 

            <label>Password:</label> 
            <input type="password" name="password" required> 

            <label>Gender:</label> 
            <select name="gender" required> 
                <option value="Male">Male</option> 
                <option value="Female">Female</option> 
            </select> 

            <label>Date of Birth:</label> 
            <input type="date" name="dob" required> 

            <label>Phone:</label> 
            <input type="text" name="phone" required> 

            <label>Address:</label> 
            <textarea name="address" rows="3"></textarea> 

            <label>Role:</label> 
            <select name="role" required> 
                <option value="User" selected>User</option> 
                <option value="Admin">Admin</option> 
                <option value="Guest">Guest</option> 
            </select> 

            <button type="submit">Register</button> 
        </form> 

        <%
            // Process registration only if form is submitted 
            String fullname = request.getParameter("fullname"); 
            String email = request.getParameter("email"); 
            String password = request.getParameter("password"); 
            String gender = request.getParameter("gender"); 
            String dob = request.getParameter("dob"); 
            String phone = request.getParameter("phone"); 
            String address = request.getParameter("address"); 
            String role = request.getParameter("role"); 

            if (fullname != null && email != null && password != null) { 
                Connection conn = null; 
                PreparedStatement ps = null; 
                try { 
                    conn = DBConnection.getConnection(); 

                    // Check if email already exists 
                    ps = conn.prepareStatement("SELECT * FROM users WHERE email=?"); 
                    ps.setString(1, email); 
                    ResultSet rs = ps.executeQuery(); 

                    if (rs.next()) { 
                        out.println("<p class='error'>Email already exists! Try another.</p>"); 
                    } else { 
                        // Insert new user 
                        ps = conn.prepareStatement( 
                            "INSERT INTO users(fullname,email,password,gender,dob,phone,address,role) VALUES (?,?,?,?,?,?,?,?)" 
                        ); 
                        ps.setString(1, fullname); 
                        ps.setString(2, email); 
                        ps.setString(3, password); // plain text for simplicity 
                        ps.setString(4, gender); 
                        ps.setString(5, dob); 
                        ps.setString(6, phone); 
                        ps.setString(7, address); 
                        ps.setString(8, role); 

                        int rows = ps.executeUpdate(); 
                        if (rows > 0) { 
                            out.println("<p class='success'>Registration successful! <a href='login.jsp'>Login here</a></p>"); 
                        } 
                    } 
                } catch (Exception e) { 
                    out.println("<p class='error'>Error: " + e.getMessage() + "</p>"); 
                    e.printStackTrace(); 
                } finally { 
                    try { if (ps != null) ps.close(); } catch (Exception ex) {} 
                    try { if (conn != null) conn.close(); } catch (Exception ex) {} 
                } 
            } 
        %> 
    </div> 
</body> 
</html>
