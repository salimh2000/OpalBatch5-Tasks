-- WARNING: this empties the tables in SupportDB first. Run the whole file.
USE SupportDB;

-- Deleting tickets also deletes assignments, tag links, messages and attachments
DELETE FROM ticket;
DELETE FROM tag;
DELETE FROM ticket_category;
DELETE FROM customer_profile;
DELETE FROM [user];
DELETE FROM [role];

-- Sample data
INSERT INTO [role] (role_name)
VALUES ('Administrator'),
       ('Agent'),
       ('Customer');
INSERT INTO [user] (role_id, first_name, last_name, email, password_hash)
VALUES ((SELECT role_id FROM [role] WHERE role_name='Agent'), 'Ana', 'Demo', 'ana@example.com', 'demo_hash'),
       ((SELECT role_id FROM [role] WHERE role_name='Agent'), 'Ben', 'Demo', 'ben@example.com', 'demo_hash'),
       ((SELECT role_id FROM [role] WHERE role_name='Customer'), 'Cara', 'Demo', 'cara@example.com', 'demo_hash'),
       ((SELECT role_id FROM [role] WHERE role_name='Customer'), 'Dan', 'Demo', 'dan@example.com', 'demo_hash');
INSERT INTO customer_profile (user_id, company_name)
VALUES ((SELECT user_id FROM [user] WHERE first_name='Cara'), 'Acme'),
       ((SELECT user_id FROM [user] WHERE first_name='Dan'), 'Globex');
INSERT INTO ticket_category (category_name)
VALUES ('Billing'),
       ('Technical');
INSERT INTO ticket_category (category_name, parent_category_id)
VALUES ('Invoice', (SELECT category_id FROM ticket_category WHERE category_name='Billing'));
INSERT INTO ticket (ticket_number, requester_id, category_id, subject, description, channel, status, created_at, closed_at)
VALUES ('T-100', (SELECT user_id FROM [user] WHERE first_name='Cara'), (SELECT category_id FROM ticket_category WHERE category_name='Invoice'), 'Invoice question', 'Invoice question', 'Email', 'Open', '2026-12-01', NULL),
       ('T-101', (SELECT user_id FROM [user] WHERE first_name='Dan'), (SELECT category_id FROM ticket_category WHERE category_name='Technical'), 'Login problem', 'Login problem', 'Web', 'Closed', '2026-12-01', '2026-12-02');
INSERT INTO ticket_assignment (ticket_id, agent_id, assigned_by, responsibility)
VALUES ((SELECT ticket_id FROM ticket WHERE ticket_number='T-100'), (SELECT user_id FROM [user] WHERE first_name='Ana'), (SELECT user_id FROM [user] WHERE first_name='Ana'), 'Primary'),
       ((SELECT ticket_id FROM ticket WHERE ticket_number='T-101'), (SELECT user_id FROM [user] WHERE first_name='Ben'), (SELECT user_id FROM [user] WHERE first_name='Ana'), 'Primary');
INSERT INTO tag (tag_name)
VALUES ('urgent'),
       ('billing'),
       ('vip');
INSERT INTO ticket_tag (ticket_id, tag_id, tagged_by)
VALUES ((SELECT ticket_id FROM ticket WHERE ticket_number='T-100'), (SELECT tag_id FROM tag WHERE tag_name='urgent'), (SELECT user_id FROM [user] WHERE first_name='Ana')),
       ((SELECT ticket_id FROM ticket WHERE ticket_number='T-100'), (SELECT tag_id FROM tag WHERE tag_name='billing'), (SELECT user_id FROM [user] WHERE first_name='Ana')),
       ((SELECT ticket_id FROM ticket WHERE ticket_number='T-101'), (SELECT tag_id FROM tag WHERE tag_name='vip'), (SELECT user_id FROM [user] WHERE first_name='Ana'));
INSERT INTO ticket_message (ticket_id, author_id, message_body, is_internal)
VALUES ((SELECT ticket_id FROM ticket WHERE ticket_number='T-100'), (SELECT user_id FROM [user] WHERE first_name='Cara'), 'Please check my invoice', 0);
INSERT INTO ticket_message (ticket_id, author_id, message_body, is_internal)
VALUES ((SELECT ticket_id FROM ticket WHERE ticket_number='T-100'), (SELECT user_id FROM [user] WHERE first_name='Ana'), 'Checking the billing record', 1);
INSERT INTO ticket_attachment (message_id, uploaded_by, file_name, file_path, file_type, file_size_bytes)
VALUES ((SELECT message_id FROM ticket_message WHERE message_body='Please check my invoice'), (SELECT user_id FROM [user] WHERE first_name='Cara'), 'invoice.pdf', '/files/invoice.pdf', 'pdf', 500),
       ((SELECT message_id FROM ticket_message WHERE message_body='Checking the billing record'), (SELECT user_id FROM [user] WHERE first_name='Ana'), 'notes.txt', '/files/notes.txt', 'txt', 100);

-- Task 1
INSERT INTO [user] (role_id, first_name, last_name, email, password_hash)
VALUES ((SELECT role_id FROM [role] WHERE role_name='Customer'), 'Eve', 'Demo', 'eve@example.com', 'demo_hash');
INSERT INTO customer_profile (user_id, company_name)
VALUES ((SELECT user_id FROM [user] WHERE first_name='Eve'), 'Initech');

-- Task 2
INSERT INTO ticket_category (category_name)
VALUES ('Hardware');
INSERT INTO ticket_category (category_name, parent_category_id)
VALUES ('Printer', (SELECT category_id FROM ticket_category WHERE category_name='Hardware'));

-- Task 3 (T-103 stays without tags, to test Task 9)
INSERT INTO ticket (ticket_number, requester_id, category_id, subject, description)
VALUES ('T-102', (SELECT user_id FROM [user] WHERE first_name='Eve'), (SELECT category_id FROM ticket_category WHERE category_name='Printer'), 'Printer broken', 'Printer broken'),
       ('T-103', (SELECT user_id FROM [user] WHERE first_name='Eve'), (SELECT category_id FROM ticket_category WHERE category_name='Hardware'), 'New keyboard', 'New keyboard');

-- Task 4
INSERT INTO ticket_assignment (ticket_id, agent_id, assigned_by, responsibility)
VALUES ((SELECT ticket_id FROM ticket WHERE ticket_number='T-102'), (SELECT user_id FROM [user] WHERE first_name='Ana'), (SELECT user_id FROM [user] WHERE first_name='Ana'), 'Primary'),
       ((SELECT ticket_id FROM ticket WHERE ticket_number='T-102'), (SELECT user_id FROM [user] WHERE first_name='Ben'), (SELECT user_id FROM [user] WHERE first_name='Ana'), 'Support');

-- Task 5
INSERT INTO tag (tag_name)
VALUES ('hardware');
INSERT INTO ticket_tag (ticket_id, tag_id, tagged_by)
VALUES ((SELECT ticket_id FROM ticket WHERE ticket_number='T-102'), (SELECT tag_id FROM tag WHERE tag_name='hardware'), (SELECT user_id FROM [user] WHERE first_name='Ana')),
       ((SELECT ticket_id FROM ticket WHERE ticket_number='T-101'), (SELECT tag_id FROM tag WHERE tag_name='hardware'), (SELECT user_id FROM [user] WHERE first_name='Ana'));

-- Task 6
INSERT INTO ticket_message (ticket_id, author_id, message_body, is_internal)
VALUES ((SELECT ticket_id FROM ticket WHERE ticket_number='T-102'), (SELECT user_id FROM [user] WHERE first_name='Eve'), 'My printer will not print', 0);
INSERT INTO ticket_message (ticket_id, author_id, message_body, is_internal)
VALUES ((SELECT ticket_id FROM ticket WHERE ticket_number='T-102'), (SELECT user_id FROM [user] WHERE first_name='Ana'), 'Check the warranty', 1);

-- Task 7
INSERT INTO ticket_attachment (message_id, uploaded_by, file_name, file_path, file_type, file_size_bytes)
VALUES ((SELECT message_id FROM ticket_message WHERE message_body='My printer will not print'), (SELECT user_id FROM [user] WHERE first_name='Eve'), 'printer.jpg', '/files/printer.jpg', 'jpg', 900);

-- Task 8
SELECT t.ticket_number, u.email, c.category_name, COUNT(a.agent_id) AS agent_count
FROM ticket t
JOIN [user] u ON u.user_id = t.requester_id
JOIN ticket_category c ON c.category_id = t.category_id
LEFT JOIN ticket_assignment a ON a.ticket_id = t.ticket_id
GROUP BY t.ticket_number, u.email, c.category_name;

-- Task 9
SELECT t.ticket_number, COUNT(tt.tag_id) AS tag_count
FROM ticket t
LEFT JOIN ticket_tag tt ON tt.ticket_id = t.ticket_id
GROUP BY t.ticket_number;

-- Task 10
SELECT message_id, message_body, is_internal, created_at
FROM ticket_message
WHERE ticket_id = (SELECT ticket_id FROM ticket WHERE ticket_number='T-102')
ORDER BY created_at, message_id;

-- Task 11 (0 rows expected: the table already requires closed_at)
UPDATE ticket SET closed_at = SYSDATETIME()
WHERE status = 'Closed' AND closed_at IS NULL;

-- Subquery and HAVING (needed for marks)
SELECT agent_id, COUNT(*) AS ticket_count
FROM ticket_assignment
WHERE ticket_id IN (SELECT ticket_id FROM ticket_message WHERE is_internal = 1)
GROUP BY agent_id
HAVING COUNT(*) > 1;

-- Task 12a: COMMIT
BEGIN TRANSACTION;
INSERT INTO ticket (ticket_number, requester_id, category_id, subject, description)
VALUES ('T-104', (SELECT user_id FROM [user] WHERE first_name='Cara'), (SELECT category_id FROM ticket_category WHERE category_name='Billing'), 'Refund request', 'Refund request');
INSERT INTO ticket_assignment (ticket_id, agent_id, assigned_by, responsibility)
VALUES ((SELECT ticket_id FROM ticket WHERE ticket_number='T-104'), (SELECT user_id FROM [user] WHERE first_name='Ben'), (SELECT user_id FROM [user] WHERE first_name='Ana'), 'Primary');
INSERT INTO ticket_tag (ticket_id, tag_id, tagged_by)
VALUES ((SELECT ticket_id FROM ticket WHERE ticket_number='T-104'), (SELECT tag_id FROM tag WHERE tag_name='urgent'), (SELECT user_id FROM [user] WHERE first_name='Ana'));
COMMIT;

-- Task 12b: ROLLBACK (the duplicate tag error is expected)
BEGIN TRANSACTION;
INSERT INTO ticket (ticket_number, requester_id, category_id, subject, description)
VALUES ('T-105', (SELECT user_id FROM [user] WHERE first_name='Cara'), (SELECT category_id FROM ticket_category WHERE category_name='Billing'), 'Refund request', 'Refund request');
INSERT INTO ticket_assignment (ticket_id, agent_id, assigned_by, responsibility)
VALUES ((SELECT ticket_id FROM ticket WHERE ticket_number='T-105'), (SELECT user_id FROM [user] WHERE first_name='Ben'), (SELECT user_id FROM [user] WHERE first_name='Ana'), 'Primary');
INSERT INTO ticket_tag (ticket_id, tag_id, tagged_by)
VALUES ((SELECT ticket_id FROM ticket WHERE ticket_number='T-105'), (SELECT tag_id FROM tag WHERE tag_name='urgent'), (SELECT user_id FROM [user] WHERE first_name='Ana'));
INSERT INTO ticket_tag (ticket_id, tag_id, tagged_by)
VALUES ((SELECT ticket_id FROM ticket WHERE ticket_number='T-105'), (SELECT tag_id FROM tag WHERE tag_name='urgent'), (SELECT user_id FROM [user] WHERE first_name='Ana'));
ROLLBACK;

-- Only T-104 should appear
SELECT ticket_number
FROM ticket
WHERE ticket_number IN ('T-104', 'T-105');
