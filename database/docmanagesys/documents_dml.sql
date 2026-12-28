-- WARNING: this empties the tables in DocumentDB first. Run the whole file.
USE DocumentDB;

-- Deleting documents also deletes their versions, shares and locks
DELETE FROM document;
DELETE FROM folder;
DELETE FROM group_member;
DELETE FROM user_group;
DELETE FROM [user];
DELETE FROM department;
DELETE FROM [role];

-- Sample data
INSERT INTO [role] (role_name)
VALUES ('Admin'), ('Manager'), ('Viewer');

INSERT INTO department (department_name)
VALUES ('Finance'), ('IT');

INSERT INTO [user] (role_id, department_id, first_name, last_name, email, password_hash)
VALUES ((SELECT role_id FROM [role] WHERE role_name='Admin'), (SELECT department_id FROM department WHERE department_name='IT'), 'Ana', 'Demo', 'ana@example.com', 'demo_hash'),
       ((SELECT role_id FROM [role] WHERE role_name='Manager'), (SELECT department_id FROM department WHERE department_name='Finance'), 'Ben', 'Demo', 'ben@example.com', 'demo_hash'),
       ((SELECT role_id FROM [role] WHERE role_name='Viewer'), (SELECT department_id FROM department WHERE department_name='Finance'), 'Cara', 'Demo', 'cara@example.com', 'demo_hash');

INSERT INTO user_group (group_name, department_id)
VALUES ('Finance', (SELECT department_id FROM department WHERE department_name='Finance')),
       ('Auditors', (SELECT department_id FROM department WHERE department_name='Finance'));

INSERT INTO group_member (group_id, user_id, group_role)
VALUES ((SELECT group_id FROM user_group WHERE group_name='Finance'), (SELECT user_id FROM [user] WHERE first_name='Ben'), 'Owner'),
       ((SELECT group_id FROM user_group WHERE group_name='Auditors'), (SELECT user_id FROM [user] WHERE first_name='Cara'), 'Member');

INSERT INTO folder (department_id, created_by, folder_name, folder_path)
VALUES ((SELECT department_id FROM department WHERE department_name='Finance'), (SELECT user_id FROM [user] WHERE first_name='Ben'), 'Reports', '/Reports'),
       ((SELECT department_id FROM department WHERE department_name='IT'), (SELECT user_id FROM [user] WHERE first_name='Ana'), 'Policies', '/Policies');

INSERT INTO folder (department_id, parent_folder_id, created_by, folder_name, folder_path)
VALUES ((SELECT department_id FROM department WHERE department_name='Finance'), (SELECT folder_id FROM folder WHERE folder_name='Reports'), (SELECT user_id FROM [user] WHERE first_name='Ben'), '2026', '/Reports/2026');

INSERT INTO document (folder_id, created_by, title)
VALUES ((SELECT folder_id FROM folder WHERE folder_name='2026'), (SELECT user_id FROM [user] WHERE first_name='Ben'), 'Annual Report'),
       ((SELECT folder_id FROM folder WHERE folder_name='Policies'), (SELECT user_id FROM [user] WHERE first_name='Ana'), 'IT Policy');

INSERT INTO document_version (document_id, uploaded_by, version_number, file_name, file_path, file_type, file_size_bytes, checksum)
VALUES ((SELECT document_id FROM document WHERE title='Annual Report'), (SELECT user_id FROM [user] WHERE first_name='Ben'), 1, 'annual_v1.pdf', '/files/annual_v1.pdf', 'pdf', 1000, 'abc'),
       ((SELECT document_id FROM document WHERE title='Annual Report'), (SELECT user_id FROM [user] WHERE first_name='Ben'), 2, 'annual_v2.pdf', '/files/annual_v2.pdf', 'pdf', 1200, 'def'),
       ((SELECT document_id FROM document WHERE title='IT Policy'), (SELECT user_id FROM [user] WHERE first_name='Ana'), 1, 'policy_v1.pdf', '/files/policy_v1.pdf', 'pdf', 800, 'ghi');

INSERT INTO document_share (document_id, user_id, permission_level, shared_by)
VALUES ((SELECT document_id FROM document WHERE title='Annual Report'), (SELECT user_id FROM [user] WHERE first_name='Cara'), 'View', (SELECT user_id FROM [user] WHERE first_name='Ben')),
       ((SELECT document_id FROM document WHERE title='IT Policy'), (SELECT user_id FROM [user] WHERE first_name='Ben'), 'Edit', (SELECT user_id FROM [user] WHERE first_name='Ana'));

INSERT INTO document_lock (document_id, locked_by)
VALUES ((SELECT document_id FROM document WHERE title='IT Policy'), (SELECT user_id FROM [user] WHERE first_name='Ben'));

-- Task 1
INSERT INTO department (department_name)
VALUES ('HR');
INSERT INTO [user] (role_id, department_id, first_name, last_name, email, password_hash)
VALUES ((SELECT role_id FROM [role] WHERE role_name='Viewer'), (SELECT department_id FROM department WHERE department_name='HR'), 'Dan', 'Demo', 'dan@example.com', 'demo_hash');
INSERT INTO user_group (group_name, department_id)
VALUES ('HR Team', (SELECT department_id FROM department WHERE department_name='HR'));
INSERT INTO group_member (group_id, user_id)
VALUES ((SELECT group_id FROM user_group WHERE group_name='HR Team'), (SELECT user_id FROM [user] WHERE first_name='Dan'));

-- Task 2
INSERT INTO folder (department_id, created_by, folder_name, folder_path)
VALUES ((SELECT department_id FROM department WHERE department_name='HR'), (SELECT user_id FROM [user] WHERE first_name='Dan'), 'Projects', '/Projects');
INSERT INTO folder (department_id, parent_folder_id, created_by, folder_name, folder_path)
VALUES ((SELECT department_id FROM department WHERE department_name='HR'), (SELECT folder_id FROM folder WHERE folder_name='Projects'), (SELECT user_id FROM [user] WHERE first_name='Dan'), 'Drafts', '/Projects/Drafts');

-- Task 3
INSERT INTO document (folder_id, created_by, title)
VALUES ((SELECT folder_id FROM folder WHERE folder_name='Drafts'), (SELECT user_id FROM [user] WHERE first_name='Dan'), 'Project Plan');

-- Task 4
INSERT INTO document_version (document_id, uploaded_by, version_number, file_name, file_path, file_type, file_size_bytes, checksum)
VALUES ((SELECT document_id FROM document WHERE title='Project Plan'), (SELECT user_id FROM [user] WHERE first_name='Dan'), 1, 'plan_v1.pdf', '/files/plan_v1.pdf', 'pdf', 500, 'jkl'),
       ((SELECT document_id FROM document WHERE title='Project Plan'), (SELECT user_id FROM [user] WHERE first_name='Dan'), 2, 'plan_v2.pdf', '/files/plan_v2.pdf', 'pdf', 600, 'mno');

-- Task 5
INSERT INTO document_share (document_id, user_id, permission_level, shared_by)
VALUES ((SELECT document_id FROM document WHERE title='Project Plan'), (SELECT user_id FROM [user] WHERE first_name='Ben'), 'Edit', (SELECT user_id FROM [user] WHERE first_name='Dan')),
       ((SELECT document_id FROM document WHERE title='Project Plan'), (SELECT user_id FROM [user] WHERE first_name='Cara'), 'View', (SELECT user_id FROM [user] WHERE first_name='Dan'));

-- Task 6
INSERT INTO document_lock (document_id, locked_by)
VALUES ((SELECT document_id FROM document WHERE title='Project Plan'), (SELECT user_id FROM [user] WHERE first_name='Dan'));

-- Task 7
SELECT p.folder_name AS parent_folder, f.folder_name AS child_folder
FROM folder f
LEFT JOIN folder p ON p.folder_id = f.parent_folder_id
ORDER BY p.folder_name, f.folder_name;

-- Task 8
SELECT d.title, f.folder_name, COUNT(v.version_id) AS version_count
FROM document d
JOIN folder f ON f.folder_id = d.folder_id
LEFT JOIN document_version v ON v.document_id = d.document_id
GROUP BY d.document_id, d.title, f.folder_name;

-- Task 9
SELECT d.title, v.version_number, v.file_name
FROM document d
JOIN document_version v ON v.document_id = d.document_id
WHERE v.version_number = (SELECT MAX(version_number) FROM document_version WHERE document_id = d.document_id);

-- Task 10 (documents shared with Cara)
SELECT d.title, s.permission_level
FROM document_share s
JOIN document d ON d.document_id = s.document_id
JOIN [user] u ON u.user_id = s.user_id
WHERE u.first_name = 'Cara' AND s.is_active = 1 AND (s.expires_at IS NULL OR s.expires_at > SYSDATETIME());

-- Task 11
SELECT d.title, u.first_name AS locked_by, l.locked_at
FROM document_lock l
JOIN document d ON d.document_id = l.document_id
JOIN [user] u ON u.user_id = l.locked_by
WHERE l.expires_at IS NULL OR l.expires_at > SYSDATETIME();

-- UPDATE (1 row each)
UPDATE document SET status = 'Published' WHERE title = 'Project Plan';
UPDATE document_share SET is_active = 0
WHERE document_id = (SELECT document_id FROM document WHERE title='Project Plan')
  AND user_id = (SELECT user_id FROM [user] WHERE first_name='Cara');

-- DELETE (1 row each)
DELETE FROM document_share WHERE is_active = 0;
DELETE FROM document_lock
WHERE document_id = (SELECT document_id FROM document WHERE title='Project Plan');

-- Task 12a: COMMIT
BEGIN TRANSACTION;
INSERT INTO document (folder_id, created_by, title)
VALUES ((SELECT folder_id FROM folder WHERE folder_name='Reports'), (SELECT user_id FROM [user] WHERE first_name='Ben'), 'Budget');
INSERT INTO document_version (document_id, uploaded_by, version_number, file_name, file_path, file_type, file_size_bytes, checksum)
VALUES ((SELECT document_id FROM document WHERE title='Budget'), (SELECT user_id FROM [user] WHERE first_name='Ben'), 1, 'budget_v1.pdf', '/files/budget_v1.pdf', 'pdf', 300, 'pqr');
INSERT INTO document_share (document_id, user_id, permission_level, shared_by)
VALUES ((SELECT document_id FROM document WHERE title='Budget'), (SELECT user_id FROM [user] WHERE first_name='Cara'), 'View', (SELECT user_id FROM [user] WHERE first_name='Ben'));
COMMIT;

-- Task 12b: ROLLBACK (the duplicate version error is expected)
BEGIN TRANSACTION;
INSERT INTO document (folder_id, created_by, title)
VALUES ((SELECT folder_id FROM folder WHERE folder_name='Reports'), (SELECT user_id FROM [user] WHERE first_name='Ben'), 'Rollback Test');
INSERT INTO document_version (document_id, uploaded_by, version_number, file_name, file_path, file_type, file_size_bytes, checksum)
VALUES ((SELECT document_id FROM document WHERE title='Rollback Test'), (SELECT user_id FROM [user] WHERE first_name='Ben'), 1, 'test_v1.pdf', '/files/test_v1.pdf', 'pdf', 100, 'stu');
INSERT INTO document_share (document_id, user_id, permission_level, shared_by)
VALUES ((SELECT document_id FROM document WHERE title='Rollback Test'), (SELECT user_id FROM [user] WHERE first_name='Cara'), 'View', (SELECT user_id FROM [user] WHERE first_name='Ben'));
INSERT INTO document_version (document_id, uploaded_by, version_number, file_name, file_path, file_type, file_size_bytes, checksum)
VALUES ((SELECT document_id FROM document WHERE title='Rollback Test'), (SELECT user_id FROM [user] WHERE first_name='Ben'), 1, 'copy.pdf', '/files/copy.pdf', 'pdf', 100, 'vwx');
ROLLBACK;

-- Only Budget should appear
SELECT title, current_version_no
FROM document
WHERE title IN ('Budget', 'Rollback Test');
