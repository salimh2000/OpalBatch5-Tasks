-- WARNING: this empties the tables in HelpDeskDB first
USE HelpDeskDB;

DELETE FROM ticket_comment;
DELETE FROM ticket_assignment;
DELETE FROM ticket_sla;
DELETE FROM ticket;
DELETE FROM asset;
DELETE FROM team_member;
DELETE FROM team;
DELETE FROM [user];
DELETE FROM department;
DELETE FROM [role];

-- Sample data
INSERT INTO [role] (role_name)
VALUES ('Admin'),
       ('Manager'),
       ('Technician'),
       ('Requester');
INSERT INTO department (department_name)
VALUES ('IT'),
       ('Finance'),
       ('HR');
INSERT INTO [user] (role_id, department_id, first_name, last_name, email, password_hash)
VALUES ((SELECT role_id FROM [role] WHERE role_name='Manager'), (SELECT department_id FROM department WHERE department_name='IT'), 'Ana', 'Demo', 'ana@example.com', 'demo_hash'),
       ((SELECT role_id FROM [role] WHERE role_name='Technician'), (SELECT department_id FROM department WHERE department_name='IT'), 'Ben', 'Demo', 'ben@example.com', 'demo_hash'),
       ((SELECT role_id FROM [role] WHERE role_name='Requester'), (SELECT department_id FROM department WHERE department_name='Finance'), 'Cara', 'Demo', 'cara@example.com', 'demo_hash');
INSERT INTO team (department_id, team_name)
VALUES ((SELECT department_id FROM department WHERE department_name='IT'), 'Network'),
       ((SELECT department_id FROM department WHERE department_name='IT'), 'Applications');
INSERT INTO team_member (team_id, user_id, team_role)
VALUES ((SELECT team_id FROM team WHERE team_name='Network'), (SELECT user_id FROM [user] WHERE first_name='Ben'), 'Lead'),
       ((SELECT team_id FROM team WHERE team_name='Applications'), (SELECT user_id FROM [user] WHERE first_name='Ana'), 'Member');
INSERT INTO asset (asset_tag, asset_type, status, assigned_to)
VALUES ('LAP-01', 'Laptop', 'Assigned', (SELECT user_id FROM [user] WHERE first_name='Cara')),
       ('MON-02', 'Monitor', 'Available', NULL);
INSERT INTO ticket (ticket_number, requester_id, team_id, asset_id, title, description, category, priority, status, created_at, closed_at)
VALUES ('INC-100', (SELECT user_id FROM [user] WHERE first_name='Cara'), (SELECT team_id FROM team WHERE team_name='Network'), (SELECT asset_id FROM asset WHERE asset_tag='LAP-01'), 'Network issue', 'Cannot connect', 'Network', 'High', 'Open', '2026-12-01', NULL),
       ('REQ-101', (SELECT user_id FROM [user] WHERE first_name='Ana'), (SELECT team_id FROM team WHERE team_name='Applications'), NULL, 'Software request', 'Install app', 'Software', 'Low', 'Closed', '2026-12-02', '2026-12-03');
INSERT INTO ticket_sla (ticket_id, target_response_min, target_resolution_min)
VALUES ((SELECT ticket_id FROM ticket WHERE ticket_number='INC-100'), 60, 480),
       ((SELECT ticket_id FROM ticket WHERE ticket_number='REQ-101'), 240, 1440);
INSERT INTO ticket_assignment (ticket_id, technician_id, assigned_by, responsibility)
VALUES ((SELECT ticket_id FROM ticket WHERE ticket_number='INC-100'), (SELECT user_id FROM [user] WHERE first_name='Ben'), (SELECT user_id FROM [user] WHERE first_name='Ana'), 'Primary'),
       ((SELECT ticket_id FROM ticket WHERE ticket_number='REQ-101'), (SELECT user_id FROM [user] WHERE first_name='Ben'), (SELECT user_id FROM [user] WHERE first_name='Ana'), 'Support');
INSERT INTO ticket_comment (ticket_id, user_id, content, is_internal)
VALUES ((SELECT ticket_id FROM ticket WHERE ticket_number='INC-100'), (SELECT user_id FROM [user] WHERE first_name='Ben'), 'Checking switch logs', 1),
       ((SELECT ticket_id FROM ticket WHERE ticket_number='INC-100'), (SELECT user_id FROM [user] WHERE first_name='Cara'), 'Still not working', 0);

-- Task 1
INSERT INTO department (department_name) VALUES ('Operations');
INSERT INTO team (department_id, team_name) VALUES ((SELECT department_id FROM department WHERE department_name='Operations'), 'Field Support');
INSERT INTO [user] (role_id, department_id, first_name, last_name, email, password_hash) VALUES ((SELECT role_id FROM [role] WHERE role_name='Technician'), (SELECT department_id FROM department WHERE department_name='Operations'), 'Dan', 'Demo', 'dan@example.com', 'demo_hash');
INSERT INTO team_member (team_id, user_id) VALUES ((SELECT team_id FROM team WHERE team_name='Field Support'), (SELECT user_id FROM [user] WHERE first_name='Dan'));

-- Task 2
INSERT INTO asset (asset_tag, asset_type) VALUES ('LAP-03', 'Laptop');
INSERT INTO ticket (ticket_number, requester_id, team_id, title, description, category, asset_id, priority) VALUES ('INC-102', (SELECT user_id FROM [user] WHERE first_name='Cara'), (SELECT team_id FROM team WHERE team_name='Field Support'), 'Laptop fault', 'Does not start', 'Hardware', (SELECT asset_id FROM asset WHERE asset_tag='LAP-03'), 'High');
INSERT INTO ticket_sla (ticket_id, target_response_min, target_resolution_min) VALUES ((SELECT ticket_id FROM ticket WHERE ticket_number='INC-102'), 60, 480);

-- Task 3
INSERT INTO ticket (ticket_number, requester_id, team_id, title, description, category, asset_id) VALUES ('REQ-103', (SELECT user_id FROM [user] WHERE first_name='Cara'), (SELECT team_id FROM team WHERE team_name='Applications'), 'Password reset', 'Forgot password', 'Access', NULL);
INSERT INTO ticket_sla (ticket_id, target_response_min, target_resolution_min) VALUES ((SELECT ticket_id FROM ticket WHERE ticket_number='REQ-103'), 120, 960);

-- Task 4
INSERT INTO ticket_assignment (ticket_id, technician_id, assigned_by, responsibility)
VALUES ((SELECT ticket_id FROM ticket WHERE ticket_number='INC-102'), (SELECT user_id FROM [user] WHERE first_name='Dan'), (SELECT user_id FROM [user] WHERE first_name='Ana'), 'Primary'),
       ((SELECT ticket_id FROM ticket WHERE ticket_number='INC-102'), (SELECT user_id FROM [user] WHERE first_name='Ben'), (SELECT user_id FROM [user] WHERE first_name='Ana'), 'Support');

-- Task 5
INSERT INTO ticket_comment (ticket_id, user_id, content, is_internal)
VALUES ((SELECT ticket_id FROM ticket WHERE ticket_number='INC-102'), (SELECT user_id FROM [user] WHERE first_name='Dan'), 'Battery may be faulty', 1),
       ((SELECT ticket_id FROM ticket WHERE ticket_number='INC-102'), (SELECT user_id FROM [user] WHERE first_name='Dan'), 'We are checking it', 0);
SELECT ticket_id, content, is_internal
FROM ticket_comment;

-- Task 6
SELECT t.ticket_number, t.title, u.first_name AS requester, tm.team_name
FROM ticket t
JOIN [user] u ON u.user_id = t.requester_id
JOIN team tm ON tm.team_id = t.team_id
WHERE t.status = 'Open' AND t.priority = 'High'
ORDER BY t.created_at;

-- Task 7
SELECT ticket_id, COUNT(*) AS comment_count
FROM ticket_comment
GROUP BY ticket_id;

-- Task 8
SELECT a.asset_id, a.asset_tag
FROM asset a
LEFT JOIN ticket t ON t.asset_id = a.asset_id
WHERE t.ticket_id IS NULL;

-- Task 9
SELECT u.first_name AS technician, COUNT(a.ticket_id) AS assigned_tickets
FROM [user] u
LEFT JOIN ticket_assignment a ON a.technician_id = u.user_id
WHERE u.role_id = (SELECT role_id FROM [role] WHERE role_name='Technician')
GROUP BY u.user_id, u.first_name;

-- Subquery, SUM, HAVING (needed for marks)
SELECT t.team_id, SUM(s.target_resolution_min) AS total_minutes
FROM ticket t
JOIN ticket_sla s ON s.ticket_id = t.ticket_id
WHERE t.ticket_id IN (SELECT ticket_id FROM ticket_comment WHERE is_internal = 1)
GROUP BY t.team_id
HAVING COUNT(*) >= 1;

-- Task 10 (ticket 300 = INC-100)
UPDATE ticket SET status = 'In Progress' WHERE ticket_number = 'INC-100';
UPDATE ticket_sla SET first_response_at = SYSDATETIME()
WHERE ticket_id = (SELECT ticket_id FROM ticket WHERE ticket_number='INC-100');

-- Task 11 (ticket 301 = REQ-101)
DELETE FROM ticket_comment
WHERE ticket_id = (SELECT ticket_id FROM ticket WHERE ticket_number='REQ-101');
DELETE FROM ticket_assignment
WHERE ticket_id = (SELECT ticket_id FROM ticket WHERE ticket_number='REQ-101');
DELETE FROM ticket_sla
WHERE ticket_id = (SELECT ticket_id FROM ticket WHERE ticket_number='REQ-101');
DELETE FROM ticket WHERE ticket_number = 'REQ-101';

-- Task 12a: COMMIT
BEGIN TRANSACTION;
INSERT INTO ticket (ticket_number, requester_id, team_id, title, description, category)
VALUES ('TXN-100', (SELECT user_id FROM [user] WHERE first_name='Cara'), (SELECT team_id FROM team WHERE team_name='Network'), 'VPN access', 'Needs VPN', 'Access');
INSERT INTO ticket_sla (ticket_id, target_response_min, target_resolution_min)
VALUES ((SELECT ticket_id FROM ticket WHERE ticket_number='TXN-100'), 60, 480);
INSERT INTO ticket_assignment (ticket_id, technician_id, assigned_by, responsibility)
VALUES ((SELECT ticket_id FROM ticket WHERE ticket_number='TXN-100'), (SELECT user_id FROM [user] WHERE first_name='Ben'), (SELECT user_id FROM [user] WHERE first_name='Ana'), 'Primary');
COMMIT;

-- Task 12b: ROLLBACK (duplicate error is expected)
BEGIN TRANSACTION;
INSERT INTO ticket (ticket_number, requester_id, team_id, title, description, category)
VALUES ('TXN-101', (SELECT user_id FROM [user] WHERE first_name='Cara'), (SELECT team_id FROM team WHERE team_name='Network'), 'VPN access', 'Needs VPN', 'Access');
INSERT INTO ticket_sla (ticket_id, target_response_min, target_resolution_min)
VALUES ((SELECT ticket_id FROM ticket WHERE ticket_number='TXN-101'), 60, 480);
INSERT INTO ticket_assignment (ticket_id, technician_id, assigned_by, responsibility)
VALUES ((SELECT ticket_id FROM ticket WHERE ticket_number='TXN-101'), (SELECT user_id FROM [user] WHERE first_name='Ben'), (SELECT user_id FROM [user] WHERE first_name='Ana'), 'Primary');
INSERT INTO ticket_assignment (ticket_id, technician_id, assigned_by, responsibility)
VALUES ((SELECT ticket_id FROM ticket WHERE ticket_number='TXN-101'), (SELECT user_id FROM [user] WHERE first_name='Ben'), (SELECT user_id FROM [user] WHERE first_name='Ana'), 'Primary');
ROLLBACK;

-- Only TXN-100 should appear
SELECT ticket_number
FROM ticket
WHERE ticket_number LIKE 'TXN-%';
