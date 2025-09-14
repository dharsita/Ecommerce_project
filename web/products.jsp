<%@ page import="java.sql.*, com.ecommerce.DBConnection" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Products - E-Commerce</title>
<style>
/* Reset & font */
* { margin:0; padding:0; box-sizing:border-box; font-family:'Poppins', sans-serif; }

/* Dark Gradient Body with background image */
body {
    background:
        linear-gradient(rgba(15,32,39,0.7), rgba(32,58,67,0.7), rgba(44,83,100,0.7)),
        url('https://images.pexels.com/photos/5632385/pexels-photo-5632385.jpeg?auto=compress&cs=tinysrgb&w=1600') center/cover no-repeat;
    padding: 20px;
    color: #fff;
    min-height: 100vh;
}

/* Glassmorphic Navbar */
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

/* Page Title */
h2 {
    text-align: center;
    font-size: 2em;
    color: #00d9ff; /* cyan title */
    margin-bottom: 30px;
}

/* Products Grid */
.products-container {
    display: flex;
    flex-wrap: wrap;
    justify-content: center;
    gap: 25px;
}

/* Product Card */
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
    font-size: 1.5em;
    margin-bottom: 10px;
    color: #00d9ff; /* cyan */
}
.product-card p {
    font-size: 0.95em;
    color: #ccc;
    margin-bottom: 15px;
}
.product-card .price {
    font-weight: bold;
    font-size: 1.2em;
    color: #a29bfe; /* light purple */
    margin-bottom: 15px;
}
.product-card input[type="number"] {
    width: 60px;
    padding: 5px;
    border-radius: 5px;
    border: none;
    text-align: center;
    margin-bottom: 10px;
}
/* Updated Button Color: turquoise/cyan */
.product-card .btn {
    padding: 8px 15px;
    background: linear-gradient(45deg, #00d9ff, #00c3ff); /* turquoise → cyan */
    color: #fff;
    border: none;
    border-radius: 50px;
    cursor: pointer;
    font-weight: 600;
    transition: all 0.3s ease;
    box-shadow: 0 5px 15px rgba(0,0,0,0.2);
}
.product-card .btn:hover {
    background: linear-gradient(45deg, #00c3ff, #00aaff); /* slightly darker turquoise on hover */
    transform: translateY(-2px);
}

/* Responsive */
@media(max-width:768px){
    .products-container {
        flex-direction: column;
        align-items: center;
    }
    .product-card { width: 90%; }
    .navbar { flex-wrap: wrap; gap:15px; }
    .navbar a { padding:6px 15px; font-size:14px; }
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

    <h2>Available Products</h2>

    <div class="products-container">
    <%
        try(Connection conn = DBConnection.getConnection()) {
            Statement st = conn.createStatement();
            ResultSet rs = st.executeQuery("SELECT * FROM products");
            while(rs.next()){
                int id = rs.getInt("id");
                String name = rs.getString("name");
                String desc = rs.getString("description");
                double price = rs.getDouble("price");
                int stock = rs.getInt("stock");
    %>
        <div class="product-card">
            <img src="https://via.placeholder.com/250x150?text=<%=name%>" alt="<%=name%>">
            <h3><%=name%></h3>
            <p><%=desc%></p>
            <div class="price">₹<%=price%></div>
            <form action="cart.jsp" method="get">
                <input type="number" name="quantity" value="1" min="1" max="<%=stock%>" required>
                <input type="hidden" name="productId" value="<%=id%>">
                <button type="submit" class="btn">Add to Cart</button>
            </form>
        </div>
    <%
            }
            rs.close();
            st.close();
        } catch(Exception e){
            out.println("<p style='color:red; text-align:center;'>Error: "+e.getMessage()+"</p>");
        }
    %>
    </div>
</body>
</html>
