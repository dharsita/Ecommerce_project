<%@ page import="java.util.*, java.sql.*, com.ecommerce.DBConnection" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    // Ensure user is logged in
    String userEmail = (String) session.getAttribute("userEmail");
    if(userEmail == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    // Retrieve or create cart from session
    Map<Integer, Integer> cart = (Map<Integer, Integer>) session.getAttribute("cart");
    if(cart == null) cart = new HashMap<>();

    // Add product to cart if coming from products.jsp
    String prodIdStr = request.getParameter("productId");
    String qtyStr = request.getParameter("quantity");
    if(prodIdStr != null && qtyStr != null) {
        int prodId = Integer.parseInt(prodIdStr);
        int qty = Integer.parseInt(qtyStr);
        cart.put(prodId, cart.getOrDefault(prodId, 0) + qty);
        session.setAttribute("cart", cart);
        response.sendRedirect("cart.jsp");
        return;
    }

    // Remove product if requested
    String removeIdStr = request.getParameter("remove");
    if(removeIdStr != null) {
        int removeId = Integer.parseInt(removeIdStr);
        cart.remove(removeId);
        session.setAttribute("cart", cart);
        response.sendRedirect("cart.jsp");
        return;
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Shopping Cart</title>
<style>
/* Reset & font */
* { margin:0; padding:0; box-sizing:border-box; font-family:'Poppins', sans-serif; }

/* Dark Gradient Background */
body {
    min-height: 100vh;
    background: 
        linear-gradient(rgba(26,32,44,0.9), rgba(45,55,72,0.9)),
        url('https://images.pexels.com/photos/5868130/pexels-photo-5868130.jpeg?auto=compress&cs=tinysrgb&w=1600') center/cover no-repeat;
    color: #edf2f7;
    padding: 20px;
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
    color: #63b3ed;
    transform: scale(1.05);
}

/* Title */
h2 {
    text-align: center;
    font-size: 2em;
    color: #63b3ed;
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
    width: 280px;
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
    height: 160px;
    object-fit: cover;
    border-radius: 15px;
    margin-bottom: 15px;
}
.product-card h3 {
    font-size: 1.3em;
    margin-bottom: 8px;
    color: #00d9ff;
}
.product-card .price {
    font-weight: bold;
    font-size: 1.1em;
    color: #a29bfe;
    margin-bottom: 8px;
}
.product-card .qty {
    font-size: 0.95em;
    margin-bottom: 8px;
    color: #ffeb3b;
}
.product-card .total {
    font-weight: bold;
    font-size: 1em;
    color: #fff;
    margin-bottom: 15px;
}
.product-card .btn {
    padding: 8px 15px;
    background: #fc8181;
    color: white;
    border: none;
    border-radius: 8px;
    cursor: pointer;
    font-weight: 600;
    text-decoration: none;
    transition: all 0.3s ease;
}
.product-card .btn:hover {
    background: #f56565;
}

/* Grand Total + Checkout */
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
.checkout-btn {
    display: inline-block;
    margin-top: 20px;
    padding: 12px 25px;
    background: linear-gradient(45deg, #3182ce, #63b3ed);
    color: white;
    font-weight: 600;
    border-radius: 8px;
    text-decoration: none;
    transition: all 0.3s ease;
}
.checkout-btn:hover {
    transform: translateY(-3px) scale(1.05);
    box-shadow: 0 12px 25px rgba(0,0,0,0.5);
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

<h2>Your Shopping Cart</h2>

<%
    double grandTotal = 0.0;

    if(cart.isEmpty()) {
%>
    <p style="text-align:center;">Your cart is empty. 
       <a href="products.jsp" style="color:#63b3ed; text-decoration:underline;">Shop now</a>
    </p>
<%
    } else {
%>

<div class="products-container">
<%
    try(Connection conn = DBConnection.getConnection()) {
        for(Map.Entry<Integer,Integer> entry : cart.entrySet()) {
            int pid = entry.getKey();
            int qty = entry.getValue();

            String sql = "SELECT name, description, price FROM products WHERE id=?";
            try(PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setInt(1, pid);
                try(ResultSet rs = ps.executeQuery()) {
                    if(rs.next()) {
                        String name = rs.getString("name");
                        String desc = rs.getString("description");
                        double price = rs.getDouble("price");
                        double total = price * qty;
                        grandTotal += total;
%>
    <div class="product-card">
        <img src="https://via.placeholder.com/280x160?text=<%=name%>" alt="<%=name%>">
        <h3><%=name%></h3>
        <p style="color:#ccc; font-size:0.9em; margin-bottom:8px;"><%=desc%></p>
        <div class="price">Price: ₹<%=price%></div>
        <div class="qty">Quantity: <%=qty%></div>
        <div class="total">Total: ₹<%=total%></div>
        <a class="btn" href="cart.jsp?remove=<%=pid%>">Remove</a>
    </div>
<%
                    }
                }
            }
        }
    } catch(Exception e) {
        out.println("<p style='color:red; text-align:center;'>Error: "+e.getMessage()+"</p>");
    }
%>
</div>

<div class="summary">
    <h3>Grand Total: ₹<%=grandTotal%></h3>
    <a class="checkout-btn" href="checkout.jsp">Proceed to Checkout</a>
</div>

<%
    }
%>

</body>
</html>
