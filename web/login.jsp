<%@ page import="java.sql.*, com.ecommerce.DBConnection" %>
<%@ page contentType="text/html" pageEncoding="UTF-8"%>
<%
    // If user already logged in, redirect to index.jsp
    if (session.getAttribute("userEmail") != null) {
        response.sendRedirect("index.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Login - E-Commerce</title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: "Inter", Arial, sans-serif;
            background: 
                linear-gradient(rgba(15,23,42,0.8), rgba(17,24,39,0.8)),
                url('https://images.pexels.com/photos/6956800/pexels-photo-6956800.jpeg?auto=compress&cs=tinysrgb&w=1600') center/cover no-repeat;
            height: 100vh;
            display: flex;
            justify-content: center;
            align-items: center;
            color: #f9fafb;
        }

        .login-container {
            background: rgba(30,41,59,0.85); /* semi-transparent dark container */
            padding: 45px 35px;
            border-radius: 14px;
            box-shadow: 0px 10px 30px rgba(0,0,0,0.8);
            width: 360px;
            text-align: center;
        }

        .login-container h2 {
            margin-bottom: 25px;
            color: #38bdf8;
            font-size: 1.9rem;
            font-weight: 600;
        }

        .form-control {
            width: 100%;
            padding: 12px 14px;
            margin: 12px 0;
            border: 1px solid #334155;
            border-radius: 8px;
            font-size: 1rem;
            background: #0f172a;
            color: #f1f5f9;
            transition: all 0.25s ease;
        }

        .form-control:focus {
            outline: none;
            border-color: #38bdf8;
            box-shadow: 0 0 8px rgba(56,189,248,0.7);
        }

        .btn {
            width: 100%;
            padding: 12px;
            margin-top: 18px;
            background: #38bdf8;
            color: #0f172a;
            font-weight: 700;
            font-size: 1rem;
            border: none;
            border-radius: 8px;
            cursor: pointer;
            transition: background 0.3s ease, transform 0.2s ease;
        }

        .btn:hover {
            background: #0ea5e9;
            color: #ffffff;
            transform: translateY(-2px);
            box-shadow: 0 4px 12px rgba(56,189,248,0.5);
        }

        .error {
            color: #f87171;
            margin-top: 15px;
            font-size: 0.95rem;
            font-weight: 500;
        }

        .register-link {
            display: block;
            margin-top: 20px;
            font-size: 0.9rem;
            color: #38bdf8;
            text-decoration: none;
            transition: color 0.2s ease;
        }

        .register-link:hover {
            color: #7dd3fc;
            text-decoration: underline;
        }

        @media(max-width: 420px) {
            .login-container {
                width: 90%;
                padding: 30px 20px;
            }
        }
    </style>
</head>
<body>
    <div class="login-container">
        <h2>Login</h2>
        <form method="post" action="login.jsp">
            <input type="text" name="email" class="form-control" placeholder="Email" required>
            <input type="password" name="password" class="form-control" placeholder="Password" required>
            <button type="submit" class="btn">Login</button>
        </form>
        <a href="register.jsp" class="register-link">New user? Register here</a>

        <%
            String email = request.getParameter("email");
            String password = request.getParameter("password");

            if (email != null && password != null) {
                Connection conn = null;
                PreparedStatement ps = null;
                ResultSet rs = null;
                try {
                    conn = DBConnection.getConnection();
                    ps = conn.prepareStatement("SELECT * FROM users WHERE email=? AND password=?");
                    ps.setString(1, email);
                    ps.setString(2, password); // plain text for simplicity
                    rs = ps.executeQuery();

                    if (rs.next()) {
                        session.setAttribute("userEmail", email);
                        response.sendRedirect("index.jsp");
                    } else {
                        out.println("<p class='error'>Invalid email or password!</p>");
                    }
                } catch (Exception e) {
                    out.println("<p class='error'>Error: " + e.getMessage() + "</p>");
                    e.printStackTrace();
                } finally {
                    try { if (rs != null) rs.close(); } catch (Exception ex) {}
                    try { if (ps != null) ps.close(); } catch (Exception ex) {}
                    try { if (conn != null) conn.close(); } catch (Exception ex) {}
                }
            }
        %>
    </div>
</body>
</html>
