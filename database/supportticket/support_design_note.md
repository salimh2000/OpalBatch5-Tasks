# Support Ticket System: Design Note

**DBMS:** Microsoft SQL Server, version: _[paste from `SELECT @@VERSION;`]_  
**Files:** `support_ddl.sql` (schema), `support_tests.sql` (tests)

## Keys and relationships

- All ten tables have an `INT IDENTITY` surrogate primary key.
- A unique `customer_profile.user_id` allows at most one profile per user.
- `ticket_assignment` and `ticket_tag` are junction tables with unique pairs.
- `ticket_category` references itself. A NULL parent means a root category.
