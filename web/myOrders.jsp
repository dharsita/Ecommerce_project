<%@ page import="java.sql.*" %>
<%@ page import="com.ecommerce.DBConnection" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>My Orders</title>
<style>
@import url('https://fonts.googleapis.com/css2?family=Poppins:wght@400;600;700&display=swap');

/* Reset */
* { margin:0; padding:0; box-sizing:border-box; font-family:'Poppins', sans-serif; }

/* Body with background image */
body {
    min-height: 100vh;
    background: url('https://images.pexels.com/photos/9594420/pexels-photo-9594420.jpeg') no-repeat center center fixed;
    background-size: cover;
    color: #edf2f7;
    display: flex;
    flex-direction: column;
    align-items: center;
    padding: 20px;

    /* Overlay effect for readability */
    position: relative;
}

body::before {
    content: "";
    position: absolute;
    top:0; left:0;
    width:100%; height:100%;
    background: rgba(0,0,0,0.65); /* dark overlay */
    z-index:-1;
}

/* Glass Navbar */
.navbar {
    width: 90%;
    padding: 15px 30px;
    display: flex;
    justify-content: center;
    gap: 25px;
    background: rgba(255,255,255,0.1);
    backdrop-filter: blur(10px);
    border-radius: 20px;
    margin-bottom: 40px;
}

.navbar a {
    color: #edf2f7;
    text-decoration: none;
    font-weight: 600;
    padding: 8px 20px;
    border-radius: 12px;
    transition: all 0.3s ease;
}

.navbar a:hover {
    background: rgba(99,179,237,0.2);
    color: #63b3ed;
    transform: scale(1.05);
}

/* Page Heading */
h2 {
    margin-bottom: 40px;
    text-align: center;
    font-size: 2.2em;
    color: #63b3ed;
}

/* Orders Container */
.container {
    width: 90%;
    max-width: 1000px;
}

/* Order Card */
.order-block {
    background: rgba(45,55,72,0.6);
    backdrop-filter: blur(10px);
    border-radius: 20px;
    padding: 25px;
    margin-bottom: 30px;
    box-shadow: 0 15px 40px rgba(0,0,0,0.3);
    transition: transform 0.3s ease, box-shadow 0.3s ease;
}

.order-block:hover {
    transform: translateY(-5px);
    box-shadow: 0 20px 50px rgba(0,0,0,0.4);
}

.order-block h3 {
    color: #ff7e5f;
    margin-bottom: 15px;
}

.order-block p {
    margin: 5px 0;
    font-size: 1em;
    color: #edf2f7;
}

/* Order Items Table */
table {
    width: 100%;
    border-collapse: collapse;
    margin-top: 15px;
    border-radius: 15px;
    overflow: hidden;
    box-shadow: 0 8px 25px rgba(0,0,0,0.2);
    background: rgba(0,0,0,0.25);
}

th, td {
    padding: 12px;
    text-align: center;
    color: #edf2f7;
}

th {
    background: rgba(99,179,237,0.7);
    font-weight: 600;
}

tr:nth-child(even) { background: rgba(255,255,255,0.05); }

.item-row td { color: #edf2f7; }

a {
    color: #63b3ed;
    text-decoration: none;
    font-weight: 600;
}

a:hover { 
    color: #ff7e5f; 
    text-decoration: underline;
}

/* Responsive */
@media(max-width:768px) {
    .container { width: 95%; padding: 15px; }
    table, th, td { font-size: 14px; }
    .order-block { padding: 20px; }
    .navbar { flex-wrap: wrap; gap: 15px; justify-content: center; }
    .navbar a { padding: 6px 15px; font-size: 14px; }
}
</style>
</head>
<body>

<div class="navbar">
    <a href="index.jsp">Home</a>
    <a href="products.jsp">Products</a>
    <a href="cart.jsp">Cart</a>
    <a href="myOrders.jsp">My Orders</a>
    <a href="logout.jsp">Logout</a>
</div>

<h2>My Orders</h2>

<div class="container">
<%
    String email = (String) session.getAttribute("userEmail");
    if(email == null){
        out.println("<p style='color:#fc8181;'>⚠ Please <a href='login.jsp'>login</a> to view your orders.</p>");
    } else {
        try(Connection conn = DBConnection.getConnection()) {
            String sql = "SELECT * FROM orders WHERE user_email=? ORDER BY order_date DESC";
            try(PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setString(1, email);
                try(ResultSet rs = ps.executeQuery()) {
                    boolean hasOrders = false;
                    while(rs.next()){
                        hasOrders = true;
                        int orderId = rs.getInt("id");
                        String addr = rs.getString("address");
                        String payment = rs.getString("payment_method");
                        double total = rs.getDouble("total");
                        Timestamp date = rs.getTimestamp("order_date");
%>
    <div class="order-block">
        <h3>🛒 Order ID: <%= orderId %></h3>
        <p><b>Date:</b> <%= date %></p>
        <p><b>Address:</b> <%= addr %></p>
        <p><b>Payment:</b> <%= payment %></p>
        <p><b>Total:</b> ₹ <%= total %></p>

        <table>
            <tr>
                <th>Product</th>
                <th>Price (₹)</th>
                <th>Quantity</th>
                <th>Subtotal (₹)</th>
            </tr>
<%
            String itemSql = "SELECT oi.*, p.name FROM order_items oi JOIN products p ON oi.product_id=p.id WHERE oi.order_id=?";
            try(PreparedStatement ps2 = conn.prepareStatement(itemSql)){
                ps2.setInt(1, orderId);
                try(ResultSet rs2 = ps2.executeQuery()){
                    while(rs2.next()){
                        String pname = rs2.getString("name");
                        double price = rs2.getDouble("price");
                        int qty = rs2.getInt("quantity");
                        double subtotal = price * qty;
%>
            <tr class="item-row">
                <td><%= pname %></td>
                <td>₹ <%= price %></td>
                <td><%= qty %></td>
                <td>₹ <%= subtotal %></td>
            </tr>
<%
                    }
                }
            }
%>
        </table>
    </div>
<%
                    }
                    if(!hasOrders){
                        out.println("<p style='color:#63b3ed;'>ℹ You have no orders yet. <a href='products.jsp'>Start Shopping</a></p>");
                    }
                }
            }
        } catch(Exception e){
            out.println("<p style='color:#fc8181;'>Error: "+e.getMessage()+"</p>");
        }
    }
%>
</div>
</body>
</html>
