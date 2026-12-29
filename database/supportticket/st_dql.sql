USE SupportDB;

----------------- sample data done mostly by AI -----------------------------------
DELETE FROM ticket; 
DELETE FROM tag;
DELETE FROM ticket_category;
DELETE FROM customer_profile;
DELETE FROM [user];
DELETE FROM [role];

SET IDENTITY_INSERT [role] ON;
INSERT INTO [role] (role_id, role_name) VALUES (2,'Agent'), (3,'Customer');
SET IDENTITY_INSERT [role] OFF;

SET IDENTITY_INSERT [user] ON;
INSERT INTO [user] (user_id, role_id, first_name, last_name, email, password_hash)
VALUES (1,2,'Ana','Demo','ana@example.com','demo'),
       (2,2,'Ben','Demo','ben@example.com','demo'),
       (3,3,'Cara','Demo','cara@example.com','demo'),
       (4,3,'Dan','Demo','dan@example.com','demo'),
       (5,3,'Eve','Demo','eve@example.com','demo');
SET IDENTITY_INSERT [user] OFF;

SET IDENTITY_INSERT customer_profile ON;
INSERT INTO customer_profile (profile_id, user_id, company_name)
VALUES (10,3,'Acme'), (11,4,'Globex'), (12,5,'Initech');
SET IDENTITY_INSERT customer_profile OFF;

SET IDENTITY_INSERT ticket_category ON;
INSERT INTO ticket_category (category_id, category_name, parent_category_id)
VALUES (1,'Billing',NULL), (2,'Invoice',1), (3,'Technical',NULL), (4,'Login',3);
SET IDENTITY_INSERT ticket_category OFF;

SET IDENTITY_INSERT ticket ON;
INSERT INTO ticket (ticket_id, ticket_number, requester_id, category_id, subject, description, channel, status, created_at, closed_at)
VALUES (100,'T-100',3,2,'Invoice question','Check invoice','Email','Open','2026-12-01',NULL),
       (101,'T-101',4,4,'Login problem','Cannot log in','Web','Closed','2026-12-02','2026-12-03'),
       (102,'T-102',3,2,'Second invoice','Check charge','Chat','Open','2026-12-04',NULL);
SET IDENTITY_INSERT ticket OFF;

SET IDENTITY_INSERT ticket_message ON;
INSERT INTO ticket_message (message_id, ticket_id, author_id, message_body, is_internal, created_at)
VALUES (1,100,3,'Please check my invoice',0,'2026-12-01T09:00:00'),
       (2,100,1,'Checking billing records',1,'2026-12-01T10:00:00'),
       (3,101,4,'I cannot log in',0,'2026-12-02T09:00:00'),
       (4,102,3,'Here is a screenshot',0,'2026-12-04T09:00:00');
SET IDENTITY_INSERT ticket_message OFF;

SET IDENTITY_INSERT ticket_attachment ON;
INSERT INTO ticket_attachment (attachment_id, message_id, uploaded_by, file_name, file_path, file_type, file_size_bytes)
VALUES (1,1,3,'invoice.pdf','/files/invoice.pdf','pdf',100),
       (2,2,1,'notes.txt','/files/notes.txt','txt',50),
       (3,4,3,'chat.png','/files/chat.png','png',200);
SET IDENTITY_INSERT ticket_attachment OFF;

----------------- sample data above done mostly by AI -----------------------------------

----------------- solution NO AI --------------------------------------------------------

-- 1. All tickets
SELECT * FROM ticket;

-- 2. Company names, A to Z
SELECT company_name AS company_name FROM customer_profile ORDER BY company_name ASC;

-- 3. Open tickets
SELECT ticket_number, status FROM ticket WHERE status = 'Open' ORDER BY ticket_number;

-- 4. Email or Chat tickets
SELECT ticket_number, channel FROM ticket WHERE channel = 'Email' OR channel = 'Chat' ORDER BY ticket_number;

-- 5. Top-level categories
SELECT category_name FROM ticket_category WHERE parent_category_id IS NULL ORDER BY category_id;

-- 6. Messages of ticket 100, oldest first
SELECT message_id, message_body, created_at FROM ticket_message WHERE ticket_id = 100 ORDER BY created_at ASC;

-- 7. Internal messages
SELECT message_id, message_body FROM ticket_message WHERE is_internal = 1;

-- 8. Categories starting with L
SELECT category_name FROM ticket_category WHERE category_name LIKE 'L%';

-- 9. Companies containing e
SELECT company_name FROM customer_profile WHERE company_name LIKE '%e%' ORDER BY company_name;

-- 10. PNG attachments
SELECT file_name FROM ticket_attachment WHERE file_name LIKE '%.png';

-- 11. Top 2 tickets by number
SELECT TOP 2 ticket_number FROM ticket ORDER BY ticket_number DESC;

-- 12. Top 3 users by name
SELECT TOP 3 first_name FROM [user] ORDER BY first_name ASC;