package com.example;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/todo")
public class TodoServlet extends HttpServlet {

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        try (Connection conn = DBUtil.getConnection()) {
            String usersSql = "SELECT id, name, email FROM users ORDER BY name";
            PreparedStatement usersStmt = conn.prepareStatement(usersSql);
            ResultSet usersRs = usersStmt.executeQuery();
            java.util.List<User> users = new java.util.ArrayList<>();
            while (usersRs.next()) {
                users.add(new User(usersRs.getInt("id"), usersRs.getString("name"), usersRs.getString("email")));
            }
            request.setAttribute("users", users);
        } catch (SQLException e) {
            e.printStackTrace();
        }

        request.getRequestDispatcher("/todo.jsp").forward(request, response);
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        String action = request.getParameter("action");
        String userEmail = (String) session.getAttribute("user");

        try (Connection conn = DBUtil.getConnection()) {
            if ("add".equals(action)) {
                String shortName = request.getParameter("short_name");
                String description = request.getParameter("description");
                String type = request.getParameter("type");
                String priority = request.getParameter("priority");
                String costSaveStr = request.getParameter("cost_save");
                String dueDate = request.getParameter("due_date");

                if (shortName != null && !shortName.trim().isEmpty() && description != null && !description.trim().isEmpty()) {
                    // Get user_id from email
                    String userSql = "SELECT id FROM users WHERE email = ?";
                    PreparedStatement userStmt = conn.prepareStatement(userSql);
                    userStmt.setString(1, userEmail);
                    ResultSet userRs = userStmt.executeQuery();
                    int userId = 0;
                    if (userRs.next()) {
                        userId = userRs.getInt("id");
                    } else {
                        // User not found, redirect or error
                        response.sendRedirect("login.jsp");
                        return;
                    }

                    String sql = "INSERT INTO todos (user_id, task, short_name, description, type, priority, cost_save, due_date, completed) VALUES (?, ?, ?, ?, ?, ?, ?, ?, false)";
                    PreparedStatement stmt = conn.prepareStatement(sql, PreparedStatement.RETURN_GENERATED_KEYS);
                    stmt.setInt(1, userId);
                    stmt.setString(2, description.trim()); 
                    stmt.setString(3, shortName.trim());
                    stmt.setString(4, description.trim());
                    stmt.setString(5, type != null ? type : "Other");
                    stmt.setString(6, priority != null ? priority : "Medium");
                    if (costSaveStr != null && !costSaveStr.trim().isEmpty()) {
                        try {
                            stmt.setInt(7, Integer.parseInt(costSaveStr.trim()));
                        } catch (NumberFormatException e) {
                            stmt.setNull(7, java.sql.Types.INTEGER);
                        }
                    } else {
                        stmt.setNull(7, java.sql.Types.INTEGER);
                    }
                    if (dueDate != null && !dueDate.trim().isEmpty()) {
                        stmt.setDate(8, java.sql.Date.valueOf(dueDate.trim()));
                    } else {
                        stmt.setNull(8, java.sql.Types.DATE);
                    }
                    stmt.executeUpdate();

                    // Get the generated todo id
                    ResultSet rs = stmt.getGeneratedKeys();
                    int todoId = 0;
                    if (rs.next()) {
                        todoId = rs.getInt(1);
                    }

                    // Handle subtasks
                    String[] subtaskNames = request.getParameterValues("subtask_name");
                    String[] subtaskAssigned = request.getParameterValues("subtask_assigned");
                    String[] subtaskDue = request.getParameterValues("subtask_due");
                    String[] subtaskPriority = request.getParameterValues("subtask_priority");

                    if (subtaskNames != null && subtaskNames.length > 0) {
                        String subSql = "INSERT INTO subtasks (todo_id, name, assigned_to, due_date, priority) VALUES (?, ?, ?, ?, ?)";
                        PreparedStatement subStmt = conn.prepareStatement(subSql);
                        for (int i = 0; i < subtaskNames.length; i++) {
                            String name = subtaskNames[i];
                            if (name != null && !name.trim().isEmpty()) {
                                subStmt.setInt(1, todoId);
                                subStmt.setString(2, name.trim());
                                if (subtaskAssigned != null && i < subtaskAssigned.length && subtaskAssigned[i] != null && !subtaskAssigned[i].trim().isEmpty()) {
                                    subStmt.setString(3, subtaskAssigned[i].trim());
                                } else {
                                    subStmt.setNull(3, java.sql.Types.VARCHAR);
                                }
                                if (subtaskDue != null && i < subtaskDue.length && subtaskDue[i] != null && !subtaskDue[i].trim().isEmpty()) {
                                    subStmt.setDate(4, java.sql.Date.valueOf(subtaskDue[i].trim()));
                                } else {
                                    subStmt.setNull(4, java.sql.Types.DATE);
                                }
                                if (subtaskPriority != null && i < subtaskPriority.length && subtaskPriority[i] != null && !subtaskPriority[i].trim().isEmpty()) {
                                    subStmt.setString(5, subtaskPriority[i]);
                                } else {
                                    subStmt.setString(5, "Medium");
                                }
                                subStmt.executeUpdate();
                            }
                        }
                    }
                }
            } else if ("complete".equals(action)) {
                int id = Integer.parseInt(request.getParameter("id"));
                // Get user_id
                String userSql = "SELECT id FROM users WHERE email = ?";
                PreparedStatement userStmt = conn.prepareStatement(userSql);
                userStmt.setString(1, userEmail);
                ResultSet userRs = userStmt.executeQuery();
                int userId = 0;
                if (userRs.next()) {
                    userId = userRs.getInt("id");
                }
                String sql = "UPDATE todos SET completed = true WHERE id = ? AND user_id = ?";
                PreparedStatement stmt = conn.prepareStatement(sql);
                stmt.setInt(1, id);
                stmt.setInt(2, userId);
                stmt.executeUpdate();
            } else if ("complete_subtask".equals(action)) {
                int subtaskId = Integer.parseInt(request.getParameter("subtask_id"));
                // Update subtask as completed
                String subSql = "UPDATE subtasks SET completed = true WHERE id = ?";
                PreparedStatement subStmt = conn.prepareStatement(subSql);
                subStmt.setInt(1, subtaskId);
                subStmt.executeUpdate();

                // Get todo_id from subtask
                String getTodoSql = "SELECT todo_id FROM subtasks WHERE id = ?";
                PreparedStatement getTodoStmt = conn.prepareStatement(getTodoSql);
                getTodoStmt.setInt(1, subtaskId);
                ResultSet todoRs = getTodoStmt.executeQuery();
                int todoId = 0;
                if (todoRs.next()) {
                    todoId = todoRs.getInt("todo_id");
                }

                // Check if all subtasks are completed
                String checkSql = "SELECT COUNT(*) AS total, SUM(completed) AS completed_count FROM subtasks WHERE todo_id = ?";
                PreparedStatement checkStmt = conn.prepareStatement(checkSql);
                checkStmt.setInt(1, todoId);
                ResultSet checkRs = checkStmt.executeQuery();
                if (checkRs.next()) {
                    int total = checkRs.getInt("total");
                    int completedCount = checkRs.getInt("completed_count");
                    if (total > 0 && total == completedCount) {
                        // All subtasks completed, mark todo as completed
                        String updateTodoSql = "UPDATE todos SET completed = true WHERE id = ?";
                        PreparedStatement updateTodoStmt = conn.prepareStatement(updateTodoSql);
                        updateTodoStmt.setInt(1, todoId);
                        updateTodoStmt.executeUpdate();
                    }
                }
            } else if ("delete".equals(action)) {
                int id = Integer.parseInt(request.getParameter("id"));
                // Get user_id
                String userSql = "SELECT id FROM users WHERE email = ?";
                PreparedStatement userStmt = conn.prepareStatement(userSql);
                userStmt.setString(1, userEmail);
                ResultSet userRs = userStmt.executeQuery();
                int userId = 0;
                if (userRs.next()) {
                    userId = userRs.getInt("id");
                }
                String sql = "DELETE FROM todos WHERE id = ? AND user_id = ?";
                PreparedStatement stmt = conn.prepareStatement(sql);
                stmt.setInt(1, id);
                stmt.setInt(2, userId);
                stmt.executeUpdate();
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
      // After DB update / insert / delete is SUCCESSFUL
        request.setAttribute("successMsg", "Task updated successfully");
        request.getRequestDispatcher("todo.jsp").forward(request, response);




    }
}
