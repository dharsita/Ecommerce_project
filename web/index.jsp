<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    String userEmail = (String) session.getAttribute("userEmail");
    if (userEmail == null) {
        response.sendRedirect("login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>E-Commerce Home</title>
<style>
@import url('https://fonts.googleapis.com/css2?family=Poppins:wght@400;600;700&display=swap');

/* Reset */
* { margin:0; padding:0; box-sizing:border-box; font-family: 'Poppins', sans-serif; }

/* Body with background image */
body {
    min-height: 100vh;
    display: flex;
    flex-direction: column;
    background: 
        linear-gradient(135deg, rgba(26,32,44,0.7), rgba(45,55,72,0.7)),
        url('https://images.pexels.com/photos/5926428/pexels-photo-5926428.jpeg?auto=compress&cs=tinysrgb&w=1600') center/cover no-repeat;
    color: #edf2f7;
}

/* Glass Navbar */
.navbar {
    width: 100%;
    padding: 15px 40px;
    display: flex;
    justify-content: space-between;
    align-items: center;
    background: rgba(45,55,72,0.3); /* semi-transparent dark */
    backdrop-filter: blur(10px);
    position: sticky;
    top: 0;
    z-index: 1000;
    border-radius: 0 0 20px 20px;
}

/* Store name and icon */
.store-name {
    display: flex;
    align-items: center;
    font-size: 1.5em;
    font-weight: 700;
    color: #edf2f7;
}

.store-name span {
    margin-left: 10px;
    background: linear-gradient(90deg, #63b3ed, #3182ce);
    -webkit-background-clip: text;
    -webkit-text-fill-color: transparent;
}

/* Navbar links */
.nav-links {
    display: flex;
    gap: 25px;
}

.nav-links a {
    color: #edf2f7;
    text-decoration: none;
    font-weight: 600;
    padding: 8px 20px;
    border-radius: 12px;
    transition: all 0.3s ease;
}

.nav-links a:hover {
    background: rgba(99,179,237,0.2);
    color: #63b3ed;
    transform: scale(1.05);
}

/* Main Layout */
.main {
    flex: 1;
    display: flex;
    justify-content: center;
    align-items: center;
    padding: 60px 40px;
}

/* Welcome Section */
.welcome-section {
    width: 100%;
    max-width: 700px;
    background: rgba(45,55,72,0.4);
    backdrop-filter: blur(15px);
    padding: 50px 40px;
    border-radius: 20px;
    box-shadow: 0 15px 40px rgba(0,0,0,0.5);
    animation: float 4s ease-in-out infinite, fadeIn 1.2s ease-in-out;
    text-align: center;
    transition: transform 0.5s ease, box-shadow 0.5s ease;
}

.welcome-section:hover {
    transform: translateY(-8px) scale(1.02);
    box-shadow: 0 25px 60px rgba(0,0,0,0.6);
}

/* Floating animation */
@keyframes float {
    0% { transform: translateY(0); }
    50% { transform: translateY(-15px); }
    100% { transform: translateY(0); }
}

/* Fade Animation */
@keyframes fadeIn {
    from {opacity: 0; transform: translateY(30px);}
    to {opacity: 1; transform: translateY(0);}
}

.welcome-section h1 {
    font-size: 2.8em;
    font-weight: 700;
    margin-bottom: 20px;
    background: linear-gradient(90deg, #63b3ed, #3182ce);
    -webkit-background-clip: text;
    -webkit-text-fill-color: transparent;
}

.welcome-section p {
    font-size: 1.2em;
    margin-bottom: 30px;
    line-height: 1.6;
    color: #edf2f7;
}

.cta-btn {
    padding: 14px 35px;
    border-radius: 30px;
    border: none;
    background: linear-gradient(45deg, #3182ce, #63b3ed);
    color: #fff;
    font-weight: 600;
    font-size: 1.1em;
    cursor: pointer;
    transition: all 0.3s ease;
    box-shadow: 0 10px 25px rgba(0,0,0,0.4);
    text-decoration: none;
}

.cta-btn:hover {
    transform: translateY(-4px) scale(1.05);
    box-shadow: 0 15px 35px rgba(0,0,0,0.5);
}

/* Responsive */
@media (max-width:768px) {
    .welcome-section { padding: 35px 20px; }
    .welcome-section h1 { font-size: 2.2em; }
    .welcome-section p { font-size: 1em; }
    .navbar { flex-wrap: wrap; gap: 15px; justify-content: center; }
    .nav-links { gap: 10px; }
    .nav-links a { padding: 6px 15px; }
}
</style>
</head>
<body>
    <div class="navbar">
        <div class="store-name">
            🛍️ <span>TrendBasket</span>
        </div>
        <div class="nav-links">
            <a href="index.jsp">Home</a>
            <a href="products.jsp">Products</a>
            <a href="cart.jsp">Cart</a>
            <a href="myOrders.jsp">My Orders</a>
            <a href="logout.jsp">Logout</a>
        </div>
    </div>

    <div class="main">
        <div class="welcome-section">
            <h1>Welcome to TrendBasket 🛍️</h1>
            <p>This is your homepage. Start shopping by browsing our products or check your cart!</p>
            <a href="products.jsp" class="cta-btn">Start Shopping</a>
        </div>
    </div>
</body>
</html>
