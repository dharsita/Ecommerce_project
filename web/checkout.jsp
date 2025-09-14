<%@ page import="java.util.*,java.sql.*,com.ecommerce.DBConnection" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String userEmail = (String) session.getAttribute("userEmail");
    if(userEmail == null) { response.sendRedirect("login.jsp"); return; }

    Map<Integer,Integer> cart = (Map<Integer,Integer>) session.getAttribute("cart");
    if(cart == null || cart.isEmpty()) { response.sendRedirect("cart.jsp"); return; }

    double grandTotal = 0.0;
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Checkout - Confirm Order</title>
<style>
/* Reset & font */
* { margin:0; padding:0; box-sizing:border-box; font-family:'Poppins', sans-serif; }

/* Dark Gradient Background */
body {
    background:
        linear-gradient(rgba(15,32,39,0.8), rgba(32,58,67,0.8), rgba(44,83,100,0.8)),
        url('https://images.pexels.com/photos/7621356/pexels-photo-7621356.jpeg?auto=compress&cs=tinysrgb&w=1600') center/cover no-repeat;
    padding: 20px;
    color: #fff;
    min-height: 100vh;
}

/* Navbar */
.navbar {
    width: 90%;
    margin: 20px auto;
    padding: 15px 0;
    display: flex;
    justify-content: center;
    gap: 25px;
    background: rgba(255,255,255,0.1);
    backdrop-filter: blur(10px);
    border-radius: 20px;
    box-shadow: 0 8px 32px rgba(0,0,0,0.2);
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
    color: #00d9ff;
    transform: scale(1.05);
}

/* Title */
h2 {
    text-align: center;
    font-size: 2em;
    color: #ffeb3b;
    margin: 20px 0 30px;
}

/* Product Cards Grid */
.products-container {
    display: flex;
    flex-wrap: wrap;
    justify-content: center;
    gap: 25px;
    margin-bottom: 40px;
}
.product-card {
    background: rgba(255,255,255,0.1);
    backdrop-filter: blur(15px);
    width: 250px;
    border-radius: 20px;
    padding: 20px;
    text-align: center;
    box-shadow: 0 10px 30px rgba(0,0,0,0.3);
    transition: transform 0.3s ease, box-shadow 0.3s ease;
}
.product-card:hover {
    transform: translateY(-10px);
    box-shadow: 0 15px 40px rgba(0,0,0,0.5);
}
.product-card img {
    width: 100%;
    height: 150px;
    object-fit: cover;
    border-radius: 15px;
    margin-bottom: 15px;
}
.product-card h3 {
    font-size: 1.3em;
    margin-bottom: 8px;
    color: #00d9ff;
}
.product-card p {
    font-size: 0.9em;
    color: #ccc;
    margin-bottom: 10px;
}
.product-card .price {
    font-weight: bold;
    font-size: 1.1em;
    color: #a29bfe;
    margin-bottom: 10px;
}
.product-card .qty {
    font-size: 0.95em;
    margin-bottom: 10px;
    color: #ffeb3b;
}
.product-card .total {
    font-weight: bold;
    font-size: 1em;
    color: #fff;
}

/* Order Summary */
.summary {
    text-align: center;
    background: rgba(0,0,0,0.5);
    padding: 25px;
    border-radius: 20px;
    width: 90%;
    max-width: 500px;
    margin: auto;
    box-shadow: 0 6px 20px rgba(0,0,0,0.5);
}
.summary h3 {
    font-size: 1.5em;
    margin-bottom: 15px;
    color: #00d9ff;
}
.summary label {
    display: block;
    margin: 10px 0 5px;
    font-weight: 600;
}
.summary textarea, .summary select {
    width: 100%;
    padding: 10px;
    border-radius: 10px;
    border: none;
    margin-bottom: 15px;
    font-size: 1em;
}
.summary textarea:focus, .summary select:focus {
    outline: none;
    border: 2px solid #00d9ff;
}

/* Buttons */
.btn {
    padding: 12px 25px;
    background: linear-gradient(45deg, #ff6f61, #ff4c3b);
    color: #fff;
    border: none;
    border-radius: 50px;
    cursor: pointer;
    font-weight: 600;
    transition: all 0.3s ease;
    box-shadow: 0 5px 15px rgba(0,0,0,0.3);
}
.btn:hover {
    background: linear-gradient(45deg, #ff4c3b, #e63946);
    transform: translateY(-2px);
}

/* Responsive */
@media(max-width:768px){
    .products-container { flex-direction: column; align-items: center; }
    .product-card { width: 90%; }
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

    <h2>Confirm Your Order</h2>

    <div class="products-container">
    <%
        try(Connection conn = DBConnection.getConnection()) {
            for(Map.Entry<Integer,Integer> entry : cart.entrySet()){
                int pid = entry.getKey();
                int qty = entry.getValue();

                PreparedStatement ps = conn.prepareStatement("SELECT name, description, price FROM products WHERE id=?");
                ps.setInt(1, pid);
                ResultSet rs = ps.executeQuery();
                if(rs.next()){
                    String name = rs.getString("name");
                    String desc = rs.getString("description");
                    double price = rs.getDouble("price");
                    double total = price * qty;
                    grandTotal += total;
    %>
        <div class="product-card">
            <img src="https://via.placeholder.com/250x150?text=<%=name%>" alt="<%=name%>">
            <h3><%=name%></h3>
            <p><%=desc%></p>
            <div class="price">Price: ₹<%=price%></div>
            <div class="qty">Quantity: <%=qty%></div>
            <div class="total">Total: ₹<%=total%></div>
        </div>
    <%
                }
                rs.close(); ps.close();
            }
        } catch(Exception e){ out.println("<p style='color:red; text-align:center;'>Error: "+e.getMessage()+"</p>"); }
    %>
    </div>

    <div class="summary">
        <h3>Order Summary</h3>
        <p><strong>Grand Total:</strong> ₹<%=grandTotal%></p>

        <form action="placeOrder.jsp" method="post">
            <label>Shipping Address:</label>
            <textarea name="address" rows="3" required></textarea>

            <label>Payment Method:</label>
            <select name="payment" required>
                <option value="Cash on Delivery">Cash on Delivery</option>
                <option value="Online Payment">Online Payment</option>
            </select>

            <button type="submit" class="btn">Confirm & Pay</button>
        </form>
    </div>
</body>
</html>
