USE DocumentDB;
 
----------------- sample data done mostly by AI -----------------------------------
DELETE FROM document;  
DELETE FROM folder;
DELETE FROM group_member;
DELETE FROM user_group;
DELETE FROM [user];
DELETE FROM department;
DELETE FROM [role];
 
SET IDENTITY_INSERT [role] ON;
INSERT INTO [role] (role_id, role_name) VALUES (1,'Admin'), (2,'Manager'), (3,'Viewer');
SET IDENTITY_INSERT [role] OFF;
 
SET IDENTITY_INSERT department ON;
INSERT INTO department (department_id, department_name) VALUES (1,'Finance'), (2,'IT');
SET IDENTITY_INSERT department OFF;
 
SET IDENTITY_INSERT [user] ON;
INSERT INTO [user] (user_id, role_id, department_id, first_name, last_name, email, password_hash)
VALUES (1,1,2,'Ana','Demo','ana@example.com','demo'),
       (2,2,1,'Ben','Demo','ben@example.com','demo'),
       (3,3,1,'Cara','Demo','cara@example.com','demo'),
       (4,3,2,'Dan','Demo','dan@example.com','demo');
SET IDENTITY_INSERT [user] OFF;
 
SET IDENTITY_INSERT folder ON;
INSERT INTO folder (folder_id, department_id, parent_folder_id, created_by, folder_name, folder_path)
VALUES (100,1,NULL,2,'Reports','/Reports'),
       (101,1,100,2,'2026','/Reports/2026'),
       (102,2,NULL,1,'Policies','/Policies'),
       (103,1,100,2,'Archives','/Reports/Archives');
SET IDENTITY_INSERT folder OFF;
 
SET IDENTITY_INSERT document ON;
INSERT INTO document (document_id, folder_id, created_by, title)
VALUES (200,101,2,'Annual Report'), (201,102,1,'IT Policy'), (202,103,2,'Budget');
SET IDENTITY_INSERT document OFF;
 
SET IDENTITY_INSERT document_version ON;
INSERT INTO document_version (version_id, document_id, uploaded_by, version_number, file_name, file_path, file_type, file_size_bytes, checksum)
VALUES (300,200,2,1,'annual_v1.pdf','/files/annual_v1.pdf','pdf',100,'a'),
       (301,200,2,2,'annual_v2.pdf','/files/annual_v2.pdf','pdf',120,'b'),
       (302,201,1,1,'policy_v1.pdf','/files/policy_v1.pdf','pdf',90,'c');
SET IDENTITY_INSERT document_version OFF;
 
INSERT INTO document_share (document_id, user_id, permission_level, shared_by, shared_at, expires_at, is_active)
VALUES (200,3,'view',2,'2026-01-01',NULL,1),
       (201,2,'edit',1,'2026-01-01',NULL,1),
       (202,4,'view',2,'2026-01-01','2026-02-01',0);
 
UPDATE document SET current_version_no = 2 WHERE document_id = 200;
UPDATE document SET current_version_no = 1 WHERE document_id = 201;

SET IDENTITY_INSERT document_lock ON;
INSERT INTO document_lock (lock_id, document_id, locked_by) VALUES (400,201,2);
SET IDENTITY_INSERT document_lock OFF;
----------------- sample data done mostly by AI -----------------------------------

----------------- solution NO AI --------------------------------------------------------
-- Query 1. All users
SELECT * FROM [user];

-- Query 2. Folder names, A to Z
SELECT folder_name AS folder_name FROM folder ORDER BY folder_name ASC;

-- Query 3. Root folders
SELECT folder_name FROM folder WHERE parent_folder_id IS NULL ORDER BY folder_id;

-- Query 4. Folders in department 1
SELECT folder_id, folder_name FROM folder WHERE department_id = 1 ORDER BY folder_id;

-- Query 5. Documents created by user 2
SELECT title FROM document WHERE created_by = 2 ORDER BY title;

-- Query 6. Documents with a current version above 0
SELECT title, current_version_no FROM document WHERE current_version_no > 0 ORDER BY document_id;

-- Query 7. Titles starting with A
SELECT title FROM document WHERE title LIKE 'A%';

-- Query 8. Titles containing o
SELECT title FROM document WHERE title LIKE '%o%' ORDER BY document_id;

-- Query 9. Names ending with n
SELECT first_name FROM [user] WHERE first_name LIKE '%n' ORDER BY first_name;

-- Query 10. View shares
SELECT document_id, user_id, permission_level FROM document_share WHERE permission_level = 'view' ORDER BY document_id;

-- Query 11. Top 2 documents by current version
SELECT TOP 2 title, current_version_no FROM document ORDER BY current_version_no DESC;

-- Query 12. Latest version of document 200
SELECT TOP 1 version_id, version_number FROM document_version WHERE document_id = 200 ORDER BY version_number DESC;