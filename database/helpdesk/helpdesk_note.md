# Help Desk System: Design Note

**Name:** Salim  
**DBMS:** Microsoft SQL Server, version: _[paste from `SELECT @@VERSION;`]_  
**Environment:** Docker on macOS, VS Code with the MSSQL extension  
**SQL file:** `helpdesk_ddl.sql`

## Schema

Ten tables, created parents first: `role`, `department`, `user`, `team`, `team_member`, `asset`, `ticket`, `ticket_sla`, `ticket_assignment`, `ticket_comment`.

Tables are dropped in reverse order because a referenced parent cannot be dropped while its child still exists.

## Keys and relationships

- Each table has an `INT IDENTITY` surrogate primary key.
- `team_member` and `ticket_assignment` are junction tables. A unique pair in each prevents duplicates.
- A unique `ticket_sla.ticket_id` allows at most one SLA per ticket.
- `ticket.asset_id` and `asset.assigned_to` are nullable because they are optional.

## Delete and update choices

| Relationship | On delete | Reason |
|---|---|---|
| Ticket to SLA, assignments, comments | CASCADE | These have no meaning without the ticket |
| Team to team members | CASCADE | Memberships end with the team |
| Asset to ticket | SET NULL | Keep the ticket history |
| User to asset | SET NULL | The asset still exists |
| All other relationships | NO ACTION | Protect referenced records |

All foreign keys use `ON UPDATE NO ACTION` because identity keys should not change.

## Constraints and indexes

- Unique: role name, department name, user email, team name, asset tag, ticket number.
- Check: team role, asset status, ticket category, priority and status, assignment responsibility and status, positive SLA targets, closing date rules.
- Defaults: status, priority, flags and creation timestamps.
- Indexes: foreign keys not already covered by a unique constraint, plus ticket status and creation date.

## Assumptions and limitations

- The allowed values in the CHECK constraints are my own choices.
- The scenario mentions milestones, but no milestone table is specified, so none was created.
- The application must create the SLA together with its ticket and keep `updated_at` current.
- SQL Server uses `BIT`, `DATETIME2` and `NVARCHAR(MAX)` in place of BOOLEAN, TIMESTAMP and TEXT.

## Test evidence

| # | Test | Expected | Actual |
|---|---|---|---|
| 1 | Insert a ticket and one SLA row | Accepted | |
| 2 | Insert parent rows, then child rows | Accepted | |
| 3 | Insert a second SLA for the same ticket | Rejected | |
| 4 | Insert a ticket with a nonexistent `asset_id` | Rejected | |
| 5 | Duplicate a technician assignment | Rejected | |
| 6 | Insert a team with a nonexistent department | Rejected | |
| 7 | Insert a duplicate department name | Rejected | |
| 8 | Close a ticket without `closed_at` | Rejected | |

The assignment words test 4 as an invalid `asset_tag`. The ticket table stores `asset_id`, so that column was tested.

## Screenshots

_Add screenshots of the table list, the inserted data and the test results here._
