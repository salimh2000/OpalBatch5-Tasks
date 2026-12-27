-- Support Ticket System, Microsoft SQL Server
CREATE DATABASE SupportDB;



CREATE TABLE [role] (
  role_id INT IDENTITY PRIMARY KEY,
  role_name VARCHAR(50) NOT NULL CONSTRAINT uq_role_name UNIQUE
    CONSTRAINT ck_role_name CHECK (role_name IN ('Customer','Agent','Administrator')),
  description VARCHAR(255) NULL,
  created_at DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);

CREATE TABLE [user] (
  user_id INT IDENTITY PRIMARY KEY,
  role_id INT NOT NULL,
  first_name VARCHAR(50) NOT NULL,
  last_name VARCHAR(50) NOT NULL,
  email VARCHAR(100) NOT NULL CONSTRAINT uq_user_email UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  phone VARCHAR(20) NULL,
  is_active BIT NOT NULL DEFAULT 1,
  created_at DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
  CONSTRAINT fk_user_role FOREIGN KEY (role_id)
    REFERENCES [role](role_id) ON DELETE NO ACTION ON UPDATE NO ACTION
);

CREATE TABLE customer_profile (
  profile_id INT IDENTITY PRIMARY KEY,
  user_id INT NOT NULL CONSTRAINT uq_customer_profile_user UNIQUE,
  company_name VARCHAR(150) NULL,
  country VARCHAR(80) NULL,
  preferred_language VARCHAR(30) NOT NULL DEFAULT 'English',
  created_at DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
  CONSTRAINT fk_customer_profile_user FOREIGN KEY (user_id)
    REFERENCES [user](user_id) ON DELETE CASCADE ON UPDATE NO ACTION
);

CREATE TABLE ticket_category (
  category_id INT IDENTITY PRIMARY KEY,
  category_name VARCHAR(100) NOT NULL CONSTRAINT uq_category_name UNIQUE,
  description VARCHAR(255) NULL,
  parent_category_id INT NULL,
  is_active BIT NOT NULL DEFAULT 1,
  CONSTRAINT ck_category_not_own_parent CHECK (parent_category_id <> category_id),
  CONSTRAINT fk_category_parent FOREIGN KEY (parent_category_id)
    REFERENCES ticket_category(category_id) ON DELETE NO ACTION ON UPDATE NO ACTION
);

CREATE TABLE ticket (
  ticket_id INT IDENTITY PRIMARY KEY,
  ticket_number VARCHAR(30) NOT NULL CONSTRAINT uq_ticket_number UNIQUE,
  requester_id INT NOT NULL,
  category_id INT NOT NULL,
  subject VARCHAR(150) NOT NULL,
  description NVARCHAR(MAX) NOT NULL,
  channel VARCHAR(20) NOT NULL DEFAULT 'Web'
    CONSTRAINT ck_ticket_channel CHECK (channel IN ('Web','Email','Phone','Chat')),
  priority VARCHAR(20) NOT NULL DEFAULT 'Medium'
    CONSTRAINT ck_ticket_priority CHECK (priority IN ('Low','Medium','High','Urgent')),
  status VARCHAR(20) NOT NULL DEFAULT 'Open'
    CONSTRAINT ck_ticket_status CHECK (status IN ('Open','Pending','Resolved','Closed')),
  created_at DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
  updated_at DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
  closed_at DATETIME2 NULL,
  CONSTRAINT ck_ticket_closed CHECK (
    (status = 'Closed' AND closed_at IS NOT NULL) OR
    (status <> 'Closed' AND closed_at IS NULL)),
  CONSTRAINT fk_ticket_requester FOREIGN KEY (requester_id)
    REFERENCES [user](user_id) ON DELETE NO ACTION ON UPDATE NO ACTION,
  CONSTRAINT fk_ticket_category FOREIGN KEY (category_id)
    REFERENCES ticket_category(category_id) ON DELETE NO ACTION ON UPDATE NO ACTION
);

CREATE TABLE ticket_assignment (
  assignment_id INT IDENTITY PRIMARY KEY,
  ticket_id INT NOT NULL,
  agent_id INT NOT NULL,
  assigned_by INT NOT NULL,
  assigned_at DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
  responsibility VARCHAR(50) NOT NULL DEFAULT 'Primary'
    CONSTRAINT ck_assignment_resp CHECK (responsibility IN ('Primary','Support')),
  is_active BIT NOT NULL DEFAULT 1,
  CONSTRAINT uq_assignment_pair UNIQUE (ticket_id, agent_id),
  CONSTRAINT fk_assignment_ticket FOREIGN KEY (ticket_id)
    REFERENCES ticket(ticket_id) ON DELETE CASCADE ON UPDATE NO ACTION,
  CONSTRAINT fk_assignment_agent FOREIGN KEY (agent_id)
    REFERENCES [user](user_id) ON DELETE NO ACTION ON UPDATE NO ACTION,
  CONSTRAINT fk_assignment_assigner FOREIGN KEY (assigned_by)
    REFERENCES [user](user_id) ON DELETE NO ACTION ON UPDATE NO ACTION
);

CREATE TABLE tag (
  tag_id INT IDENTITY PRIMARY KEY,
  tag_name VARCHAR(50) NOT NULL CONSTRAINT uq_tag_name UNIQUE,
  description VARCHAR(255) NULL,
  created_at DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);

CREATE TABLE ticket_tag (
  ticket_tag_id INT IDENTITY PRIMARY KEY,
  ticket_id INT NOT NULL,
  tag_id INT NOT NULL,
  tagged_by INT NOT NULL,
  tagged_at DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
  CONSTRAINT uq_ticket_tag_pair UNIQUE (ticket_id, tag_id),
  CONSTRAINT fk_ticket_tag_ticket FOREIGN KEY (ticket_id)
    REFERENCES ticket(ticket_id) ON DELETE CASCADE ON UPDATE NO ACTION,
  CONSTRAINT fk_ticket_tag_tag FOREIGN KEY (tag_id)
    REFERENCES tag(tag_id) ON DELETE CASCADE ON UPDATE NO ACTION,
  CONSTRAINT fk_ticket_tag_user FOREIGN KEY (tagged_by)
    REFERENCES [user](user_id) ON DELETE NO ACTION ON UPDATE NO ACTION
);

CREATE TABLE ticket_message (
  message_id INT IDENTITY PRIMARY KEY,
  ticket_id INT NOT NULL,
  author_id INT NOT NULL,
  message_body NVARCHAR(MAX) NOT NULL,
  is_internal BIT NOT NULL DEFAULT 0,
  created_at DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
  updated_at DATETIME2 NULL,
  CONSTRAINT fk_message_ticket FOREIGN KEY (ticket_id)
    REFERENCES ticket(ticket_id) ON DELETE CASCADE ON UPDATE NO ACTION,
  CONSTRAINT fk_message_author FOREIGN KEY (author_id)
    REFERENCES [user](user_id) ON DELETE NO ACTION ON UPDATE NO ACTION
);

CREATE TABLE ticket_attachment (
  attachment_id INT IDENTITY PRIMARY KEY,
  message_id INT NOT NULL,
  uploaded_by INT NOT NULL,
  file_name VARCHAR(255) NOT NULL,
  file_path VARCHAR(500) NOT NULL,
  file_type VARCHAR(50) NOT NULL,
  file_size_bytes BIGINT NOT NULL,
  uploaded_at DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
  CONSTRAINT fk_attachment_message FOREIGN KEY (message_id)
    REFERENCES ticket_message(message_id) ON DELETE CASCADE ON UPDATE NO ACTION,
  CONSTRAINT fk_attachment_user FOREIGN KEY (uploaded_by)
    REFERENCES [user](user_id) ON DELETE NO ACTION ON UPDATE NO ACTION
);