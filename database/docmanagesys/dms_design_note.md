# Document Management System: Design Note

**DBMS:** Microsoft SQL Server, version: _[paste from `SELECT @@VERSION;`]_  
**Files:** `dms_ddl.sql` (schema), `dms_tests.sql` (tests)

## Keys and relationships

- All ten tables have an `INT IDENTITY` surrogate primary key.
- `group_member` and `document_share` are junction tables with unique pairs.
- `folder` references itself. A NULL parent means a root folder.
- A composite foreign key keeps a child folder in its parent's department.
- Folder names are unique within a parent. Root names are unique within a department.
- A unique `document_lock.document_id` allows zero or one lock.