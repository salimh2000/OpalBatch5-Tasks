-- Help Desk: SQL Joins task
USE HelpDeskDB;
 
-- 1. Ticket and team
SELECT t.ticket_number, tm.team_name FROM ticket t INNER JOIN team tm ON t.team_id = tm.team_id ORDER BY t.ticket_id;
 
-- 2. Ticket, team and department
SELECT t.ticket_number, tm.team_name, d.department_name 
FROM ticket t INNER JOIN team tm ON t.team_id = tm.team_id INNER JOIN department d ON tm.department_id = d.department_id 
ORDER BY t.ticket_id;
 
-- 3. Every team with its tickets
SELECT tm.team_name, t.ticket_number
FROM team tm LEFT JOIN ticket t ON t.team_id = tm.team_id
ORDER BY tm.team_id, t.ticket_id;
 
-- 4. Teams with no tickets
SELECT tm.team_name
FROM team tm LEFT JOIN ticket t ON t.team_id = tm.team_id WHERE t.ticket_id IS NULL
ORDER BY tm.team_id;
 
-- 5. Every user with any assignment
SELECT u.email, a.ticket_id
FROM ticket_assignment a RIGHT JOIN [user] u ON a.technician_id = u.user_id
ORDER BY u.user_id, a.ticket_id;
 
-- 6. All teams and all tickets
SELECT tm.team_name, t.ticket_number
FROM team tm FULL OUTER JOIN ticket t ON t.team_id = tm.team_id
ORDER BY tm.team_id, t.ticket_id;
 
-- 7. Every team and role combination
SELECT tm.team_name, r.role_name
FROM team tm CROSS JOIN [role] r
ORDER BY tm.team_id, r.role_id;
 
-- 8. Users who share a role
SELECT u1.first_name AS user1 , u2.first_name AS user2 , u1.role_id
FROM [user] u1 INNER JOIN [user] u2 ON u1.role_id = u2.role_id AND u1.user_id < u2.user_id
ORDER BY u1.user_id, u2.user_id;
 
-- 9. Team membership
SELECT tm.team_name, u.email AS member_email, m.team_role
FROM team_member m INNER JOIN team tm ON m.team_id = tm.team_id INNER JOIN [user] u ON m.user_id = u.user_id
ORDER BY tm.team_id, u.user_id;
 
-- 10. Assignment list
SELECT t.ticket_number, tm.team_name, u.email AS technician_email, a.responsibility AS assignment_role
FROM ticket t INNER JOIN team tm ON t.team_id = tm.team_id INNER JOIN ticket_assignment a ON a.ticket_id = t.ticket_id INNER JOIN [user] u ON a.technician_id = u.user_id
ORDER BY t.ticket_id, u.user_id;
 
-- 11. Every ticket with asset and SLA flag
SELECT t.ticket_number, a.asset_tag, s.breached
FROM ticket t LEFT JOIN asset a ON t.asset_id = a.asset_id LEFT JOIN ticket_sla s ON s.ticket_id = t.ticket_id
ORDER BY t.ticket_id;
 
-- 12. Every ticket with internal comments
SELECT t.ticket_number, c.content AS internal_comment, u.email AS author_email
FROM ticket t LEFT JOIN ticket_comment c ON c.ticket_id = t.ticket_id AND c.is_internal = 1 LEFT JOIN [user] u ON c.user_id = u.user_id
ORDER BY t.ticket_id, c.comment_id;