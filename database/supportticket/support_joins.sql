-- Support Ticket: SQL Joins task
USE SupportDB;

-- 1. Ticket and category
SELECT t.ticket_number, c.category_name
FROM ticket t INNER JOIN ticket_category c ON t.category_id = c.category_id
ORDER BY t.ticket_id;

-- 2. Ticket, agent and responsibility
SELECT t.ticket_number, u.email AS agent_email, a.responsibility
FROM ticket t
INNER JOIN ticket_assignment a ON a.ticket_id = t.ticket_id
INNER JOIN [user] u ON a.agent_id = u.user_id
ORDER BY t.ticket_id, u.user_id;

-- 3. Every category with its tickets
SELECT c.category_name, t.ticket_number
FROM ticket_category c LEFT JOIN ticket t ON t.category_id = c.category_id
ORDER BY c.category_id, t.ticket_id;

-- 4. Categories with no tickets
SELECT c.category_name
FROM ticket_category c LEFT JOIN ticket t ON t.category_id = c.category_id WHERE t.ticket_id IS NULL
ORDER BY c.category_id;

-- 5. Every tag with its tickets
SELECT g.tag_name, tt.ticket_id
FROM ticket_tag tt
RIGHT JOIN tag g ON tt.tag_id = g.tag_id
ORDER BY g.tag_id, tt.ticket_id;

-- 6. All categories and all tickets
SELECT c.category_name, t.ticket_number
FROM ticket_category c
FULL OUTER JOIN ticket t ON t.category_id = c.category_id
ORDER BY c.category_id, t.ticket_id;

-- 7. Every tag and role combination
SELECT g.tag_name, r.role_name
FROM tag g
CROSS JOIN [role] r
ORDER BY g.tag_id, r.role_id;

-- 8. Child and parent categories
SELECT child.category_name AS child_category, parent.category_name AS parent_category
FROM ticket_category child INNER JOIN ticket_category parent ON child.parent_category_id = parent.category_id
ORDER BY child.category_id;

-- 9. Ticket and tag list
SELECT t.ticket_number, g.tag_name
FROM ticket_tag tt
INNER JOIN ticket t ON tt.ticket_id = t.ticket_id
INNER JOIN tag g ON tt.tag_id = g.tag_id
ORDER BY t.ticket_id, g.tag_id;

-- 10. Ticket, customer, company and category
SELECT t.ticket_number, u.email AS customer_email, p.company_name, c.category_name
FROM ticket t
INNER JOIN [user] u ON t.requester_id = u.user_id
INNER JOIN customer_profile p ON p.user_id = u.user_id
INNER JOIN ticket_category c ON t.category_id = c.category_id
ORDER BY t.ticket_id;

-- 11. Every message with any attachment
SELECT m.message_id, t.ticket_number, u.email AS author_email, f.file_name
FROM ticket_message m
INNER JOIN ticket t ON m.ticket_id = t.ticket_id
INNER JOIN [user] u ON m.author_id = u.user_id
LEFT JOIN ticket_attachment f ON f.message_id = m.message_id
ORDER BY m.message_id, f.attachment_id;

-- 12. Every ticket with its public messages
SELECT t.ticket_number, m.message_body AS public_message
FROM ticket t
LEFT JOIN ticket_message m ON m.ticket_id = t.ticket_id AND m.is_internal = 0
ORDER BY t.ticket_id, m.created_at;