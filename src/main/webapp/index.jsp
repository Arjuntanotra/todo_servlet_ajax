<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <title>JSP Servlet REST API</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            background-color: #f8f9fa;
            margin: 0;
            padding: 20px;
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
        }

        .container {
            max-width: 600px;
            width: 100%;
            background: white;
            padding: 30px;
            border-radius: 8px;
            box-shadow: 0 2px 10px rgba(0, 0, 0, 0.1);
            text-align: center;
        }

        h1 {
            color: #2c3e50;
            margin-bottom: 10px;
            font-size: 2.5rem;
        }

        .subtitle {
            color: #7f8c8d;
            margin-bottom: 25px;
            font-size: 1.1rem;
        }

        .welcome-section {
            background-color: #e8f4f8;
            padding: 20px;
            border-radius: 6px;
            margin: 25px 0;
            border-left: 4px solid #3498db;
        }

        .welcome-section p {
            margin: 0 0 10px 0;
            color: #2c3e50;
        }

        .action-buttons {
            display: flex;
            justify-content: center;
            gap: 15px;
            flex-wrap: wrap;
            margin: 25px 0;
        }

        .btn {
            display: inline-block;
            padding: 10px 20px;
            background-color: #3498db;
            color: white;
            text-decoration: none;
            border-radius: 5px;
            font-weight: 500;
            transition: background-color 0.3s ease;
        }

        .btn:hover {
            background-color: #2980b9;
        }

        .btn-secondary {
            background-color: #e74c3c;
        }

        .btn-secondary:hover {
            background-color: #c0392b;
        }

        .message {
            padding: 12px 15px;
            margin: 15px 0;
            border-radius: 5px;
            font-weight: 500;
        }

        .success {
            background-color: #d4edda;
            color: #155724;
            border: 1px solid #c3e6cb;
        }

        .footer {
            margin-top: 25px;
            padding-top: 15px;
            border-top: 1px solid #ecf0f1;
            color: #95a5a6;
            font-size: 0.9rem;
        }

        .footer p {
            margin: 3px 0;
        }

        /* Responsive design */
        @media (max-width: 768px) {
            .container {
                padding: 20px;
            }

            h1 {
                font-size: 2rem;
            }

            .action-buttons {
                flex-direction: column;
                align-items: center;
            }

            .btn {
                width: 180px;
                text-align: center;
            }
        }
    </style>
</head>
<body>
    <div class="container">
        <h1>CRIS</h1>

        <% String user = (String) session.getAttribute("user"); %>

        <% if (user != null) { %>
            <div class="welcome-section">
                <p>Welcome back, <strong><%= session.getAttribute("userName") %></strong>!</p>
                <p>You are successfully logged in. Ready to manage your tasks?</p>
            </div>

            <div class="action-buttons">
                <a href="todo" class="btn">📋 My Todo List</a>
                <a href="logout-arjun" class="btn btn-secondary">🚪 Logout</a>
            </div>
        <% } else { %>
            <div class="welcome-section">
                <p>Please login to access your personalized dashboard and manage your tasks efficiently.</p>
            </div>

            <div class="action-buttons">
                <a href="login.jsp" class="btn">🔐 Login / Register</a>
            </div>
        <% } %>

        <% String message = request.getParameter("message"); %>
        <% if (message != null) { %>
            <div class="message success">✅ <%= message %></div>
        <% } %>

        <div class="footer">
            <p><strong>CRIS</strong></p>
            <p>Java Servlets & JSP</p>
        </div>
    </div>
</body>
</html>
