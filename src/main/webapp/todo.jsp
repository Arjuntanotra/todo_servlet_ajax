<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*, com.example.DBUtil" %>
<!DOCTYPE html>
<html>
<head>
    <title>My Todo List - JSP Servlet REST API</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            margin: 20px;
            background-color: #f5f5f5;
        }

        .container {
            max-width: 1000px;
            margin: 0 auto;
            background: white;
            padding: 20px;
            border: 1px solid #ddd;
            border-radius: 5px;
        }

        h1 {
            text-align: center;
            color: #333;
            margin-bottom: 30px;
        }

        .tabs {
            display: flex;
            margin-bottom: 20px;
        }

        .tab-button {
            flex: 1;
            padding: 10px;
            background: #f8f8f8;
            border: none;
            cursor: pointer;
            border-bottom: 2px solid transparent;
        }

        .tab-button.active {
            background: white;
            border-bottom: 2px solid #007bff;
        }

        .tab-content {
            display: none;
        }

        .tab-content.active {
            display: block;
        }

        .add-todo {
            margin-bottom: 30px;
            padding: 20px;
            background: #f8f8f8;
            border-radius: 5px;
        }

        .add-todo form {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 15px;
        }

        .form-group {
            display: flex;
            flex-direction: column;
        }

        .form-group label {
            margin-bottom: 5px;
            font-weight: bold;
        }

        .add-todo input[type="text"],
        .add-todo input[type="number"],
        .add-todo input[type="date"],
        .add-todo select,
        .add-todo textarea {
            padding: 8px;
            border: 1px solid #ccc;
            border-radius: 3px;
        }

        .add-todo textarea {
            resize: vertical;
            min-height: 80px;
        }

        .radio-group {
            display: flex;
            gap: 15px;
        }

        .radio-group label {
            display: flex;
            align-items: center;
            gap: 5px;
        }

        .add-todo button {
            grid-column: span 2;
            padding: 10px 20px;
            background: #28a745;
            color: white;
            border: none;
            border-radius: 3px;
            cursor: pointer;
        }

        .add-todo button:hover {
            background: #218838;
        }

        .todo-list {
            margin-top: 30px;
        }

        .todo-item {
            display: flex;
            align-items: center;
            padding: 15px;
            margin-bottom: 10px;
            background: white;
            border: 1px solid #ddd;
            border-radius: 5px;
            box-shadow: 0 1px 3px rgba(0, 0, 0, 0.1);
        }

        .todo-item.completed {
            background: #f8f8f8;
            opacity: 0.7;
        }

        .todo-item.completed .task-text {
            text-decoration: line-through;
            color: #666;
        }

        .task-text {
            flex: 1;
            margin-left: 15px;
        }

        .task-details {
            flex: 1;
            margin-left: 15px;
        }

        .task-title {
            font-size: 1.1em;
            margin-bottom: 5px;
        }

        .task-desc {
            margin-bottom: 5px;
            color: #555;
        }

        .task-meta {
            font-size: 0.9em;
            color: #777;
        }

        .todo-actions {
            display: flex;
            gap: 10px;
        }

        .btn {
            padding: 8px 15px;
            border: none;
            border-radius: 3px;
            cursor: pointer;
            text-decoration: none;
            display: inline-block;
        }

        .btn-complete {
            background: #007bff;
            color: white;
        }

        .btn-complete:hover {
            background: #0056b3;
        }

        .btn-delete {
            background: #dc3545;
            color: white;
        }

        .btn-delete:hover {
            background: #c82333;
        }

        .center {
            text-align: center;
            margin-top: 20px;
        }

        a {
            color: #007bff;
            text-decoration: none;
        }

        a:hover {
            text-decoration: underline;
        }

        .no-todos {
            text-align: center;
            color: #666;
            font-style: italic;
            padding: 40px;
        }
    </style>
</head>
<body>
    <div class="container">
        <h1>My Todo List</h1>

        <%
            String userEmail = (String) session.getAttribute("user");
            if (userEmail == null) {
                response.sendRedirect("login.jsp");
                return;
            }
            java.util.List<com.example.User> users = (java.util.List<com.example.User>) request.getAttribute("users");
            if (users == null) users = new java.util.ArrayList<>();
        %>

        <div class="tabs">
            <button class="tab-button active" onclick="showTab('add')">Add Todo</button>
            <button class="tab-button" onclick="showTab('list')">View Todos</button>
        </div>

        <div id="add-tab" class="tab-content active">
            <div class="add-todo">
                <h3>Add New Todo</h3>
                <form action="todo" method="post">
                    <input type="hidden" name="action" value="add">
                    <div class="form-group">
                        <label for="short_name">Short Name:</label>
                        <input type="text" id="short_name" name="short_name" placeholder="Brief title..." required maxlength="100">
                    </div>
                    <div class="form-group">
                        <label for="description">Description:</label>
                        <textarea id="description" name="description" placeholder="Detailed description..." required maxlength="1000"></textarea>
                    </div>
                    <div class="form-group">
                        <label>Type:</label>
                        <div class="radio-group">
                            <label><input type="radio" name="type" value="Personal" checked> Personal</label>
                            <label><input type="radio" name="type" value="Work"> Work</label>
                            <label><input type="radio" name="type" value="Other"> Other</label>
                        </div>
                    </div>
                    <div class="form-group">
                        <label for="priority">Priority:</label>
                        <select id="priority" name="priority">
                            <option value="Low">Low</option>
                            <option value="Medium" selected>Medium</option>
                            <option value="High">High</option>
                            <option value="Urgent">Urgent</option>
                        </select>
                    </div>
                    <div class="form-group">
                        <label for="cost_save">Cost Savings (Rs):</label>
                        <input type="number" id="cost_save" name="cost_save" placeholder="0" min="0">
                    </div>
                    <div class="form-group">
                        <label for="due_date">Due Date:</label>
                        <input type="date" id="due_date" name="due_date" onchange="updateSubtaskDateConstraints()">
                    </div>
                    <div class="form-group">
                        <label>Subtasks:</label>
                        <button type="button" onclick="addSubtask()" style="margin-bottom: 10px; padding: 5px 10px; background: #007bff; color: white; border: none; border-radius: 3px; cursor: pointer;">Add Subtask</button>
                        <div id="subtasks-container"></div>
                    </div>
                    <button type="submit">Add Todo</button>
                </form>
            </div>
        </div>

        <div id="list-tab" class="tab-content">
      `      <div class="todo-list">
                <h3>Your Todos</h3>
                <%
                    try (Connection conn = DBUtil.getConnection()) {
                        // Get user_id from email
                        String userSql = "SELECT id FROM users WHERE email = ?";
                        PreparedStatement userStmt = conn.prepareStatement(userSql);
                        userStmt.setString(1, userEmail);
                        ResultSet userRs = userStmt.executeQuery();
                        int userId = 0;
                        if (userRs.next()) {
                            userId = userRs.getInt("id");
                        } else {
                            // User not found
                            out.println("<p>Error: User not found.</p>");
                            return;
                        }
                        String sql = "SELECT * FROM todos WHERE user_id = ? ORDER BY id DESC";
                        PreparedStatement stmt = conn.prepareStatement(sql);
                        stmt.setInt(1, userId);
                        ResultSet rs = stmt.executeQuery();

                        boolean hasTodos = false;
                        while (rs.next()) {
                            hasTodos = true;
                            int id = rs.getInt("id");
                            String shortName = rs.getString("short_name");
                            String description = rs.getString("description");
                            String type = rs.getString("type");
                            String priority = rs.getString("priority");
                            Integer costSave = rs.getObject("cost_save") != null ? rs.getInt("cost_save") : null;
                            java.sql.Date dueDate = rs.getDate("due_date");
                            boolean completed = rs.getBoolean("completed");
                %>
                <div class="todo-item <%= completed ? "completed" : "" %>">
                    <div class="task-details">
                        <div class="task-title">
                            <strong><%= shortName != null ? shortName : "N/A" %></strong>
                        </div>
                        <div class="task-desc">
                            <%= description != null ? description : "" %>
                        </div>
                        <div class="task-meta">
                            Type: <%= type != null ? type : "N/A" %> |
                            Priority: <%= priority != null ? priority : "N/A" %>
                            <% if (costSave != null) { %> | Cost Save: Rs<%= costSave %><% } %>
                            <% if (dueDate != null) { %> | Due: <%= dueDate %><% } %>
                        </div>
                        <%
                            // Query subtasks for this todo
                            String subSql = "SELECT * FROM subtasks WHERE todo_id = ? ORDER BY id";
                            PreparedStatement subStmt = conn.prepareStatement(subSql);
                            subStmt.setInt(1, id);
                            ResultSet subRs = subStmt.executeQuery();
                            boolean hasSubtasks = false;
                            while (subRs.next()) {
                                if (!hasSubtasks) {
                                    hasSubtasks = true;
                        %>
                        <div class="subtasks" style="margin-top: 10px; padding-left: 20px; border-left: 2px solid #007bff;">
                            <strong>Subtasks:</strong>
                            <ul style="margin-top: 5px; padding-left: 20px;">
                                <%
                                    }
                                %>
                                <li style="margin-bottom: 5px;">
                                    <% if (subRs.getBoolean("completed")) { %>
                                    <span style="text-decoration: line-through; color: #666;">
                                        <strong><%= subRs.getString("name") %></strong>
                                        <%
                                            String assigned = subRs.getString("assigned_to");
                                            if (assigned != null) {
                                                String displayAssigned = assigned;
                                                for (com.example.User u : users) {
                                                    if (u.getEmail() != null && u.getEmail().equals(assigned)) {
                                                        displayAssigned = u.getName() + " (" + u.getEmail() + ")";
                                                        break;
                                                    }
                                                }
                                        %>
                                        - Assigned to: <%= displayAssigned %>
                                        <% } %>
                                        <% if (subRs.getDate("due_date") != null) { %> - Due: <%= subRs.getDate("due_date") %><% } %>
                                        - Priority: <%= subRs.getString("priority") %>
                                        <em>(Completed)</em>
                                    </span>
                                    <% } else { %>
                                    <form action="todo" method="post" style="display: inline;">
                                        <input type="hidden" name="action" value="complete_subtask">
                                        <input type="hidden" name="subtask_id" value="<%= subRs.getInt("id") %>">
                                        <input type="checkbox" onchange="this.form.submit()" style="margin-right: 5px;">
                                        <strong><%= subRs.getString("name") %></strong>
                                        <%
                                            String assigned = subRs.getString("assigned_to");
                                            if (assigned != null) {
                                                String displayAssigned = assigned;
                                                for (com.example.User u : users) {
                                                    if (u.getEmail() != null && u.getEmail().equals(assigned)) {
                                                        displayAssigned = u.getName() + " (" + u.getEmail() + ")";
                                                        break;
                                                    }
                                                }
                                        %>
                                        - Assigned to: <%= displayAssigned %>
                                        <% } %>
                                        <% if (subRs.getDate("due_date") != null) { %> - Due: <%= subRs.getDate("due_date") %><% } %>
                                        - Priority: <%= subRs.getString("priority") %>
                                    </form>
                                    <% } %>
                                </li>
                                <%
                                    }
                                    if (hasSubtasks) {
                                %>
                            </ul>
                        </div>
                        <%
                            }
                        %>
                    </div>
                    <div class="todo-actions">
                        <form action="todo" method="post" style="display: inline;">
                            <input type="hidden" name="action" value="delete">
                            <input type="hidden" name="id" value="<%= id %>">
                            <button type="submit" class="btn btn-delete" onclick="return confirm('Are you sure you want to delete this todo?')">Delete</button>
                        </form>
                    </div>
                </div>
                <%
                        }
                        if (!hasTodos) {
                %>
                <div class="no-todos">
                    <p>You don't have any todos yet. Add one above!</p>
                </div>
                <%
                        }
                    } catch (SQLException e) {
                        e.printStackTrace();
                %>
                <div class="no-todos">
                    <p>Error loading todos. Please try again later.</p>
                </div>
                <%
                    }
                %>
            </div>
        </div>

        <div class="center">
            <a href="index.jsp">← Back to Home</a>
        </div>
    </div>

    <script>
        function showTab(tab) {
            // Hide all tabs
            var tabs = document.querySelectorAll('.tab-content');
            tabs.forEach(function (t) {
                t.classList.remove('active');
            });
            // Remove active class from buttons
            var buttons = document.querySelectorAll('.tab-button');
            buttons.forEach(function (b) {
                b.classList.remove('active');
            });
            // Show selected tab
            document.getElementById(tab + '-tab').classList.add('active');
            // Add active class to clicked button
            event.target.classList.add('active');
        }

        function markComplete(id) {
            if (confirm('Mark this todo as completed?')) {
                var form = document.createElement('form');
                form.method = 'post';
                form.action = 'todo';

                var actionInput = document.createElement('input');
                actionInput.type = 'hidden';
                actionInput.name = 'action';
                actionInput.value = 'complete';
                form.appendChild(actionInput);

                var idInput = document.createElement('input');
                idInput.type = 'hidden';
                idInput.name = 'id';
                idInput.value = id;
                form.appendChild(idInput);

                document.body.appendChild(form);
                form.submit();
            } else {
                // Reset checkbox if user cancels
                event.target.checked = false;
            }
        }

        function updateSubtaskDateConstraints() {
            var mainDueDate = document.getElementById('due_date').value;
            var subtaskDueInputs = document.querySelectorAll('input[name="subtask_due"]');

            subtaskDueInputs.forEach(function (input) {
                if (mainDueDate) {
                    input.max = mainDueDate;
                    // Clear the value if it's after the new max date
                    if (input.value && input.value > mainDueDate) {
                        input.value = '';
                    }
                } else {
                    input.removeAttribute('max');
                }
            });
        }

        function addSubtask() {
            var container = document.getElementById('subtasks-container');
            var subtaskDiv = document.createElement('div');
            subtaskDiv.style.display = 'grid';
            subtaskDiv.style.gridTemplateColumns = '2fr 1fr 1fr 1fr auto';
            subtaskDiv.style.gap = '10px';
            subtaskDiv.style.marginBottom = '10px';
            subtaskDiv.style.alignItems = 'end';

            var nameInput = document.createElement('input');
            nameInput.type = 'text';
            nameInput.name = 'subtask_name';
            nameInput.placeholder = 'Subtask name';
            nameInput.required = true;

            var assignedSelect = document.createElement('select');
            assignedSelect.name = 'subtask_assigned';
            // populate options from hidden template
            var template = document.getElementById('users-list-data');
            if (template) {
                assignedSelect.innerHTML = template.innerHTML;
            } else {
                var defaultOption = document.createElement('option');
                defaultOption.value = '';
                defaultOption.text = 'Select Person';
                assignedSelect.appendChild(defaultOption);
            }

            var dueInput = document.createElement('input');
            dueInput.type = 'date';
            dueInput.name = 'subtask_due';

            var prioritySelect = document.createElement('select');
            prioritySelect.name = 'subtask_priority';
            var options = ['Low', 'Medium', 'High', 'Urgent'];
            options.forEach(function (opt) {
                var option = document.createElement('option');
                option.value = opt;
                option.text = opt;
                if (opt === 'Medium') option.selected = true;
                prioritySelect.appendChild(option);
            });

            var removeBtn = document.createElement('button');
            removeBtn.type = 'button';
            removeBtn.textContent = 'Remove';
            removeBtn.style.padding = '5px 10px';
            removeBtn.style.background = '#dc3545';
            removeBtn.style.color = 'white';
            removeBtn.style.border = 'none';
            removeBtn.style.borderRadius = '3px';
            removeBtn.style.cursor = 'pointer';
            removeBtn.onclick = function () { container.removeChild(subtaskDiv); };

            subtaskDiv.appendChild(nameInput);
            subtaskDiv.appendChild(assignedSelect);
            subtaskDiv.appendChild(dueInput);
            subtaskDiv.appendChild(prioritySelect);
            subtaskDiv.appendChild(removeBtn);

            container.appendChild(subtaskDiv);

            // Apply date constraints to the new subtask
            updateSubtaskDateConstraints();
        }
    </script>

    <!-- Hidden users template for subtask assignment dropdown -->
    <select id="users-list-data" style="display:none;">
        <option value="">Select Person</option>
        <% for (com.example.User u : users) { %>
        <option value="<%= u.getEmail() %>">
            <%= u.getName() %>
        </option>
        <% } %>
    </select>

    <% String successMsg = (String) request.getAttribute("successMsg"); if (successMsg != null) { %>
    <div id="successToast" style="position: fixed; top: 20px; right: 20px; background: #28a745; color: white; padding: 12px 16px; border-radius: 5px; box-shadow: 0 2px 6px rgba(0,0,0,0.2);">
        <%= successMsg %>
    </div>
    <script>
        setTimeout(function () {
            document.getElementById("successToast").remove();
        }, 3000);
    </script>
    <% } %>

</body>
</html>
