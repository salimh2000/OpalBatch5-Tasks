CREATE DATABASE HelpDeskDB;

USE HelpDeskDB;


CREATE TABLE [role] (
  role_id INT IDENTITY PRIMARY KEY,
  role_name VARCHAR(50) NOT NULL CONSTRAINT uq_role_name UNIQUE,
  description VARCHAR(255) NULL,
  created_at DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);

CREATE TABLE department (
  department_id INT IDENTITY PRIMARY KEY,
  department_name VARCHAR(100) NOT NULL CONSTRAINT uq_department_name UNIQUE,
  location VARCHAR(100) NULL,
  created_at DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);

CREATE TABLE [user] (
  user_id INT IDENTITY PRIMARY KEY,
  role_id INT NOT NULL,
  department_id INT NOT NULL,
  first_name VARCHAR(50) NOT NULL,
  last_name VARCHAR(50) NOT NULL,
  email VARCHAR(100) NOT NULL CONSTRAINT uq_user_email UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  phone VARCHAR(20) NULL,
  is_active BIT NOT NULL DEFAULT 1,
  created_at DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
  CONSTRAINT fk_user_role FOREIGN KEY (role_id)
    REFERENCES [role](role_id) ON DELETE NO ACTION ON UPDATE NO ACTION,
  CONSTRAINT fk_user_department FOREIGN KEY (department_id)
    REFERENCES department(department_id) ON DELETE NO ACTION ON UPDATE NO ACTION
);

CREATE TABLE team (
  team_id INT IDENTITY PRIMARY KEY,
  department_id INT NOT NULL,
  team_name VARCHAR(100) NOT NULL CONSTRAINT uq_team_name UNIQUE,
  [description] VARCHAR(255) NULL,
  created_at DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
  CONSTRAINT fk_team_department FOREIGN KEY (department_id)
    REFERENCES department(department_id) ON DELETE NO ACTION ON UPDATE NO ACTION
);

CREATE TABLE team_member (
  team_member_id INT IDENTITY PRIMARY KEY,
  team_id INT NOT NULL,
  user_id INT NOT NULL,
  team_role VARCHAR(50) NOT NULL DEFAULT 'Member'
    CONSTRAINT ck_team_member_role CHECK (team_role IN ('Lead','Member')),
  joined_at DATE NOT NULL DEFAULT CAST(GETDATE() AS DATE),
  is_active BIT NOT NULL DEFAULT 1,
  CONSTRAINT uq_team_member_pair UNIQUE (team_id, user_id),
  CONSTRAINT fk_team_member_team FOREIGN KEY (team_id)
    REFERENCES team(team_id) ON DELETE CASCADE ON UPDATE NO ACTION,
  CONSTRAINT fk_team_member_user FOREIGN KEY (user_id)
    REFERENCES [user](user_id) ON DELETE NO ACTION ON UPDATE NO ACTION
);

CREATE TABLE asset (
  asset_id INT IDENTITY PRIMARY KEY,
  asset_tag VARCHAR(50) NOT NULL CONSTRAINT uq_asset_tag UNIQUE,
  asset_type VARCHAR(50) NOT NULL,
  serial_number VARCHAR(100) NULL,
  model VARCHAR(100) NULL,
  status VARCHAR(30) NOT NULL DEFAULT 'Available'
    CONSTRAINT ck_asset_status CHECK (status IN ('Available','Assigned','In Repair','Retired')),
  assigned_to INT NULL,
  purchased_at DATE NULL,
  CONSTRAINT fk_asset_user FOREIGN KEY (assigned_to)
    REFERENCES [user](user_id) ON DELETE SET NULL ON UPDATE NO ACTION
);

CREATE TABLE ticket (
  ticket_id INT IDENTITY PRIMARY KEY,
  ticket_number VARCHAR(30) NOT NULL CONSTRAINT uq_ticket_number UNIQUE,
  requester_id INT NOT NULL,
  team_id INT NOT NULL,
  asset_id INT NULL,
  title VARCHAR(200) NOT NULL,
  description NVARCHAR(MAX) NOT NULL,
  category VARCHAR(30) NOT NULL
    CONSTRAINT ck_ticket_category CHECK (category IN ('Hardware','Software','Network','Access','Other')),
  priority VARCHAR(20) NOT NULL DEFAULT 'Medium'
    CONSTRAINT ck_ticket_priority CHECK (priority IN ('Low','Medium','High','Critical')),
  status VARCHAR(20) NOT NULL DEFAULT 'Open'
    CONSTRAINT ck_ticket_status CHECK (status IN ('Open','In Progress','Resolved','Closed')),
  created_at DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
  updated_at DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
  closed_at DATETIME2 NULL,
  CONSTRAINT ck_ticket_closed CHECK (
    (status = 'Closed' AND closed_at IS NOT NULL) OR
    (status <> 'Closed' AND closed_at IS NULL)),
  CONSTRAINT fk_ticket_user FOREIGN KEY (requester_id)
    REFERENCES [user](user_id) ON DELETE NO ACTION ON UPDATE NO ACTION,
  CONSTRAINT fk_ticket_team FOREIGN KEY (team_id)
    REFERENCES team(team_id) ON DELETE NO ACTION ON UPDATE NO ACTION,
  CONSTRAINT fk_ticket_asset FOREIGN KEY (asset_id)
    REFERENCES asset(asset_id) ON DELETE SET NULL ON UPDATE NO ACTION
);

CREATE TABLE ticket_sla (
  sla_id INT IDENTITY PRIMARY KEY,
  ticket_id INT NOT NULL CONSTRAINT uq_ticket_sla_ticket UNIQUE,
  target_response_min INT NOT NULL CHECK (target_response_min > 0),
  target_resolution_min INT NOT NULL CHECK (target_resolution_min > 0),
  first_response_at DATETIME2 NULL,
  resolved_at DATETIME2 NULL,
  breached BIT NOT NULL DEFAULT 0,
  CONSTRAINT fk_ticket_sla_ticket FOREIGN KEY (ticket_id)
    REFERENCES ticket(ticket_id) ON DELETE CASCADE ON UPDATE NO ACTION
);

CREATE TABLE ticket_assignment (
  assignment_id INT IDENTITY PRIMARY KEY,
  ticket_id INT NOT NULL,
  technician_id INT NOT NULL,
  assigned_by INT NOT NULL,
  assigned_at DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
  responsibility VARCHAR(50) NOT NULL DEFAULT 'Primary'
    CONSTRAINT ck_assignment_resp CHECK (responsibility IN ('Primary','Support')),
  status VARCHAR(50) NOT NULL DEFAULT 'Assigned'
    CONSTRAINT ck_assignment_status CHECK (status IN ('Assigned','In Progress','Completed')),
  CONSTRAINT uq_ticket_assignment_pair UNIQUE (ticket_id, technician_id),
  CONSTRAINT fk_assignment_ticket FOREIGN KEY (ticket_id)
    REFERENCES ticket(ticket_id) ON DELETE CASCADE ON UPDATE NO ACTION,
  CONSTRAINT fk_assignment_technician FOREIGN KEY (technician_id)
    REFERENCES [user](user_id) ON DELETE NO ACTION ON UPDATE NO ACTION,
  CONSTRAINT fk_assignment_assigner FOREIGN KEY (assigned_by)
    REFERENCES [user](user_id) ON DELETE NO ACTION ON UPDATE NO ACTION
);

CREATE TABLE ticket_comment (
  comment_id INT IDENTITY PRIMARY KEY,
  ticket_id INT NOT NULL,
  user_id INT NOT NULL,
  content NVARCHAR(MAX) NOT NULL,
  is_internal BIT NOT NULL DEFAULT 0,
  created_at DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
  updated_at DATETIME2 NULL,
  CONSTRAINT fk_comment_ticket FOREIGN KEY (ticket_id)
    REFERENCES ticket(ticket_id) ON DELETE CASCADE ON UPDATE NO ACTION,
  CONSTRAINT fk_comment_user FOREIGN KEY (user_id)
    REFERENCES [user](user_id) ON DELETE NO ACTION ON UPDATE NO ACTION
);

SET XACT_ABORT ON;

DECLARE @role INT, @dept INT, @user INT, @team INT, @asset INT, @ticket INT;

INSERT INTO [role] (role_name) VALUES ('Technician');
SET @role = SCOPE_IDENTITY();

INSERT INTO department (department_name) VALUES ('IT');
SET @dept = SCOPE_IDENTITY();

INSERT INTO [user] (role_id, department_id, first_name, last_name, email, password_hash)
VALUES (@role, @dept, 'Salim', 'Test', 'salim@example.com', 'demo_hash');
SET @user = SCOPE_IDENTITY();

INSERT INTO team (department_id, team_name) VALUES (@dept, 'Support');
SET @team = SCOPE_IDENTITY();

INSERT INTO team_member (team_id, user_id) VALUES (@team, @user);

INSERT INTO asset (asset_tag, asset_type) VALUES ('LT-001', 'Laptop');
SET @asset = SCOPE_IDENTITY();

INSERT INTO ticket (ticket_number, requester_id, team_id, asset_id, title, description, category)
VALUES ('T-001', @user, @team, @asset, 'No Wi-Fi', 'Cannot connect', 'Network');
SET @ticket = SCOPE_IDENTITY();

INSERT INTO ticket_sla (ticket_id, target_response_min, target_resolution_min)
VALUES (@ticket, 30, 240);

INSERT INTO ticket_assignment (ticket_id, technician_id, assigned_by)
VALUES (@ticket, @user, @user);

INSERT INTO ticket_comment (ticket_id, user_id, content)
VALUES (@ticket, @user, 'Checking the router');