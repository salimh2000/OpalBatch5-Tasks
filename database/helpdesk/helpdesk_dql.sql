USE HelpDeskDB;

----------------- sample data done mostly by AI -----------------------------------
DELETE FROM ticket_comment; DELETE FROM ticket_assignment; DELETE FROM ticket_sla;
DELETE FROM ticket; DELETE FROM asset; DELETE FROM team_member; DELETE FROM team;
DELETE FROM [user]; DELETE FROM department; DELETE FROM [role];

INSERT INTO [role] (role_name) VALUES ('Admin'), ('Manager'), ('Technician'), ('Requester');
INSERT INTO department (department_name) VALUES ('IT'), ('Finance');

INSERT INTO [user] (role_id, department_id, first_name, last_name, email, password_hash)
SELECT r.role_id, d.department_id, v.name, 'Demo', v.name + '@example.com', 'demo'
FROM (VALUES ('Ana','Manager','IT'), ('Ben','Technician','IT'),
             ('Cara','Requester','Finance'), ('Dan','Technician','IT')) v(name, role_name, dept)
JOIN [role] r ON r.role_name = v.role_name
JOIN department d ON d.department_name = v.dept;

INSERT INTO team (department_id, team_name)
SELECT department_id, v.name FROM department
CROSS JOIN (VALUES ('Network'), ('Applications')) v(name)
WHERE department_name = 'IT';

INSERT INTO asset (asset_tag, asset_type, status, assigned_to)
VALUES ('LAP-01','Laptop','Active', (SELECT user_id FROM [user] WHERE first_name='Cara')),
       ('MON-02','Monitor','Active', NULL),
       ('PRN-03','Printer','Retired', NULL);

SET IDENTITY_INSERT ticket ON;
INSERT INTO ticket (ticket_id, ticket_number, requester_id, team_id, asset_id, title, description, category, priority, status, created_at, closed_at)
VALUES (300,'INC-100', (SELECT user_id FROM [user] WHERE first_name='Cara'), (SELECT team_id FROM team WHERE team_name='Network'), (SELECT asset_id FROM asset WHERE asset_tag='LAP-01'), 'Network issue','No connection','Network','High','Open','2026-12-01',NULL),
       (301,'REQ-101', (SELECT user_id FROM [user] WHERE first_name='Ana'), (SELECT team_id FROM team WHERE team_name='Applications'), NULL, 'Software request','Install app','Software','Low','Closed','2026-12-02','2026-12-03'),
       (302,'INC-102', (SELECT user_id FROM [user] WHERE first_name='Cara'), (SELECT team_id FROM team WHERE team_name='Network'), NULL, 'Server down','No server','Network','Critical','Open','2026-12-04',NULL);
SET IDENTITY_INSERT ticket OFF;

SET IDENTITY_INSERT ticket_sla ON;
INSERT INTO ticket_sla (sla_id, ticket_id, target_response_min, target_resolution_min, breached)
VALUES (400, (SELECT ticket_id FROM ticket WHERE ticket_number='INC-100'), 60, 480, 0),
       (401, (SELECT ticket_id FROM ticket WHERE ticket_number='REQ-101'), 240, 1440, 0),
       (402, (SELECT ticket_id FROM ticket WHERE ticket_number='INC-102'), 15, 120, 1);
SET IDENTITY_INSERT ticket_sla OFF;

INSERT INTO ticket_comment (ticket_id, user_id, content, is_internal)
VALUES (300, (SELECT user_id FROM [user] WHERE first_name='Ben'), 'Checking logs', 1),
       (300, (SELECT user_id FROM [user] WHERE first_name='Cara'), 'Still not working', 0),
       (302, (SELECT user_id FROM [user] WHERE first_name='Ben'), 'Restarting server', 1);

----------------- sample data above done mostly by AI -----------------------------------


----------------- solution NO AI --------------------------------------------------------

-- Query 1: All tickets
SELECT * FROM ticket;

-- Query 2: Rename and sort (AS ticket_no is the alias required by the task its not necessary in this acse)
SELECT ticket_number AS ticket_no FROM ticket ORDER BY ticket_no ASC;

-- Query 3: Open tickets
SELECT ticket_number, [status] FROM ticket WHERE [status] = 'Open';

-- Query 4: Open and urgent
SELECT ticket_number, priority, [status] FROM ticket WHERE [status] = 'Open' and (priority = 'High' OR priority = 'Critical');

-- Query 5: No asset
SELECT ticket_number, asset_id FROM ticket WHERE asset_id IS NULL;

-- Query 6: Starts with INC
SELECT ticket_number FROM ticket WHERE ticket_number LIKE 'INC%';

-- Query 7: Ends with 02
SELECT asset_tag FROM asset WHERE asset_tag LIKE '%02';

-- Query 8: Names containing "a"
SELECT first_name FROM [user] where first_name LIKE '%a%';

-- Query 9: Active and unassigned
SELECT asset_tag , [status] FROM asset WHERE [status] = 'Active' AND assigned_to IS NULL;

-- Query 10: Breached SLAs
SELECT sla_id, target_response_min, target_resolution_min FROM ticket_sla WHERE breached = 1;

-- Query 11: Two newest/top tickets
SELECT TOP 2 ticket_id, ticket_number FROM ticket ORDER BY ticket_id DESC;

-- Query 12: Fastest response target
SELECT TOP 1 sla_id, target_response_min FROM ticket_sla WHERE target_response_min IS NOT NULL ORDER BY target_response_min ASC;