<%@ page import="java.sql.*, java.util.*, com.ecommerce.DBConnection" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<%
    String userEmail = (String) session.getAttribute("userEmail");
    if(userEmail == null){
        response.sendRedirect("login.jsp");
        return;
    }

    Map<Integer, Integer> cart = (Map<Integer, Integer>) session.getAttribute("cart");
    if(cart == null || cart.isEmpty()){
        response.sendRedirect("cart.jsp");
        return;
    }

    String address = request.getParameter("address");
    String payment = request.getParameter("payment");

    int orderId = 0;
    double grandTotal = 0.0;
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Order Confirmation</title>
<style>
@import url('https://fonts.googleapis.com/css2?family=Poppins:wght@400;600;700&display=swap');

body {
    font-family: 'Poppins', sans-serif;
    margin: 0;
    padding: 0;
    min-height: 100vh;
    background: linear-gradient(135deg, #1a202c, #2d3748);
    color: #fff;
    display: flex;
    flex-direction: column;
    align-items: center;
}

/* Glass Navbar */
.navbar {
    width: 90%;
    margin: 20px auto;
    padding: 15px 30px;
    display: flex;
    justify-content: center;
    gap: 25px;
    background: rgba(255,255,255,0.1);
    backdrop-filter: blur(10px);
    border-radius: 20px;
}

.navbar a {
    color: #fff;
    text-decoration: none;
    font-weight: 600;
    padding: 8px 20px;
    border-radius: 12px;
    transition: all 0.3s ease;
}

.navbar a:hover {
    background: rgba(255,255,255,0.2);
    color: #ffb347;
    transform: scale(1.05);
}

/* Container */
.container {
    max-width: 800px;
    margin: 40px auto;
    background: rgba(255,255,255,0.15);
    backdrop-filter: blur(15px);
    border-radius: 25px;
    padding: 40px 30px;
    text-align: center;
    box-shadow: 0 20px 50px rgba(0,0,0,0.3);
}

/* Headings */
.container h1 {
    font-size: 2.5rem;
    font-weight: 700;
    background: linear-gradient(90deg, #ff7e5f, #feb47b);
    -webkit-background-clip: text;
    -webkit-text-fill-color: transparent;
    margin-bottom: 20px;
}

.container p {
    font-size: 1.2rem;
    color: #fff;
    margin-bottom: 30px;
}

/* Order ID */
.order-id {
    font-size: 1.5rem;
    color: #ffb347;
    font-weight: 600;
    margin-bottom: 25px;
}

/* Table */
table {
    width: 100%;
    border-collapse: collapse;
    margin-bottom: 30px;
    border-radius: 10px;
    overflow: hidden;
    background: rgba(255,255,255,0.1);
}

th, td {
    padding: 12px;
    text-align: center;
}

th {
    background: rgba(90,103,216,0.8);
    color: #fff;
}

tr:nth-child(even) {
    background: rgba(255,255,255,0.05);
}

td {
    color: #fff;
}

/* Buttons */
.btn {
    display: inline-block;
    padding: 12px 25px;
    border-radius: 50px;
    font-weight: 600;
    margin: 10px;
    text-decoration: none;
    background: linear-gradient(45deg, #ff7e5f, #feb47b);
    color: #fff;
    transition: all 0.3s ease;
    box-shadow: 0 10px 20px rgba(0,0,0,0.2);
}

.btn:hover {
    transform: translateY(-3px) scale(1.05);
    box-shadow: 0 15px 30px rgba(0,0,0,0.3);
}

/* Responsive */
@media(max-width:768px){
    .container {
        padding: 30px 20px;
    }
    .container h1 {
        font-size: 2rem;
    }
    .order-id {
        font-size: 1.2rem;
    }
    table, th, td {
        font-size: 14px;
    }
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

<%
    try (Connection conn = DBConnection.getConnection()) {
        conn.setAutoCommit(false);

        // Calculate grand total and prepare product details
        Map<String, Double[]> orderDetails = new HashMap<>(); // key=name, value=[qty, price]

        for(Map.Entry<Integer,Integer> entry : cart.entrySet()){
            int pid = entry.getKey();
            int qty = entry.getValue();
            double price = 0;
            String pname = "";

            try (PreparedStatement ps = conn.prepareStatement("SELECT name, price FROM products WHERE id=?")) {
                ps.setInt(1, pid);
                try (ResultSet rs = ps.executeQuery()) {
                    if(rs.next()){
                        pname = rs.getString("name");
                        price = rs.getDouble("price");
                        grandTotal += price * qty;
                    }
                }
            }

            orderDetails.put(pname, new Double[]{(double)qty, price});
        }

        // Insert order
        try (PreparedStatement psOrder = conn.prepareStatement(
            "INSERT INTO orders(user_email,address,payment_method,total) VALUES(?,?,?,?)",
            Statement.RETURN_GENERATED_KEYS
        )) {
            psOrder.setString(1, userEmail);
            psOrder.setString(2, address);
            psOrder.setString(3, payment);
            psOrder.setDouble(4, grandTotal);
            psOrder.executeUpdate();

            try (ResultSet rsOrder = psOrder.getGeneratedKeys()) {
                if(rsOrder.next()) orderId = rsOrder.getInt(1);
            }
        }

        // Insert order_items
        for(Map.Entry<String, Double[]> entry : orderDetails.entrySet()){
            String pname = entry.getKey();
            int qty = entry.getValue()[0].intValue();
            double price = entry.getValue()[1];

            int pid = 0;
            try (PreparedStatement psId = conn.prepareStatement("SELECT id FROM products WHERE name=?")) {
                psId.setString(1, pname);
                try (ResultSet rsId = psId.executeQuery()) {
                    if(rsId.next()) pid = rsId.getInt("id");
                }
            }

            try (PreparedStatement psItem = conn.prepareStatement(
                "INSERT INTO order_items(order_id,product_id,quantity,price) VALUES(?,?,?,?)"
            )) {
                psItem.setInt(1, orderId);
                psItem.setInt(2, pid);
                psItem.setInt(3, qty);
                psItem.setDouble(4, price);
                psItem.executeUpdate();
            }
        }

        conn.commit();
        session.removeAttribute("cart");
%>

<div class="container">
    <h1>🎉 Order Placed Successfully!</h1>
    <p class="order-id">Your Order ID: <strong><%=orderId%></strong></p>

    <table>
        <tr><th>Product</th><th>Quantity</th><th>Price (₹)</th><th>Total (₹)</th></tr>
        <%
            for(Map.Entry<String, Double[]> entry : orderDetails.entrySet()){
                String pname = entry.getKey();
                int qty = entry.getValue()[0].intValue();
                double price = entry.getValue()[1];
                double total = price * qty;
        %>
        <tr>
            <td><%=pname%></td>
            <td><%=qty%></td>
            <td>₹<%=price%></td>
            <td>₹<%=total%></td>
        </tr>
        <% } %>
        <tr>
            <th colspan="3">Grand Total</th>
            <th>₹<%=grandTotal%></th>
        </tr>
    </table>

    <a href="products.jsp" class="btn">Continue Shopping</a>
    <a href="myOrders.jsp" class="btn">View Orders</a>
</div>

<%
    } catch(Exception e){
        out.println("<p style='color:red; text-align:center; margin-top:50px;'>Error placing order: "+e.getMessage()+"</p>");
        e.printStackTrace();
    }
%>
</body>
</html>
