-- Document Management System, Microsoft SQL Server
CREATE DATABASE DocumentDB;

USE DocumentDB;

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
  is_active BIT NOT NULL DEFAULT 1,
  created_at DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
  CONSTRAINT fk_user_role FOREIGN KEY (role_id)
    REFERENCES [role](role_id) ON DELETE NO ACTION ON UPDATE NO ACTION,
  CONSTRAINT fk_user_department FOREIGN KEY (department_id)
    REFERENCES department(department_id) ON DELETE NO ACTION ON UPDATE NO ACTION
);

CREATE TABLE user_group (
  group_id INT IDENTITY PRIMARY KEY,
  group_name VARCHAR(100) NOT NULL CONSTRAINT uq_user_group_name UNIQUE,
  department_id INT NOT NULL,
  description VARCHAR(255) NULL,
  created_at DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
  CONSTRAINT fk_user_group_department FOREIGN KEY (department_id)
    REFERENCES department(department_id) ON DELETE NO ACTION ON UPDATE NO ACTION
);

CREATE TABLE group_member (
  group_member_id INT IDENTITY PRIMARY KEY,
  group_id INT NOT NULL,
  user_id INT NOT NULL,
  group_role VARCHAR(50) NOT NULL DEFAULT 'Member'
    CONSTRAINT ck_group_member_role CHECK (group_role IN ('Owner','Member')),
  joined_at DATE NOT NULL DEFAULT CAST(GETDATE() AS DATE),
  is_active BIT NOT NULL DEFAULT 1,
  CONSTRAINT uq_group_member_pair UNIQUE (group_id, user_id),
  CONSTRAINT fk_group_member_group FOREIGN KEY (group_id)
    REFERENCES user_group(group_id) ON DELETE CASCADE ON UPDATE NO ACTION,
  CONSTRAINT fk_group_member_user FOREIGN KEY (user_id)
    REFERENCES [user](user_id) ON DELETE NO ACTION ON UPDATE NO ACTION
);

CREATE TABLE folder (
  folder_id INT IDENTITY PRIMARY KEY,
  department_id INT NOT NULL,
  parent_folder_id INT NULL,
  created_by INT NOT NULL,
  folder_name VARCHAR(150) NOT NULL,
  folder_path VARCHAR(500) NOT NULL,
  is_public BIT NOT NULL DEFAULT 0,
  created_at DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
  updated_at DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
  CONSTRAINT uq_folder_department_id UNIQUE (department_id, folder_id),
  CONSTRAINT uq_folder_name_in_parent UNIQUE (department_id, parent_folder_id, folder_name),
  CONSTRAINT ck_folder_not_own_parent CHECK (parent_folder_id <> folder_id),
  CONSTRAINT fk_folder_department FOREIGN KEY (department_id)
    REFERENCES department(department_id) ON DELETE NO ACTION ON UPDATE NO ACTION,
  -- Composite key: a child must be in the same department as its parent
  CONSTRAINT fk_folder_parent FOREIGN KEY (department_id, parent_folder_id)
    REFERENCES folder(department_id, folder_id) ON DELETE NO ACTION ON UPDATE NO ACTION,
  CONSTRAINT fk_folder_user FOREIGN KEY (created_by)
    REFERENCES [user](user_id) ON DELETE NO ACTION ON UPDATE NO ACTION
);

CREATE TABLE document (
  document_id INT IDENTITY PRIMARY KEY,
  folder_id INT NOT NULL,
  created_by INT NOT NULL,
  title VARCHAR(200) NOT NULL,
  description NVARCHAR(MAX) NULL,
  status VARCHAR(30) NOT NULL DEFAULT 'Draft'
    CONSTRAINT ck_document_status CHECK (status IN ('Draft','Published','Archived')),
  current_version_no INT NOT NULL DEFAULT 0
    CONSTRAINT ck_document_version_no CHECK (current_version_no >= 0),
  created_at DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
  updated_at DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
  CONSTRAINT fk_document_folder FOREIGN KEY (folder_id)
    REFERENCES folder(folder_id) ON DELETE NO ACTION ON UPDATE NO ACTION,
  CONSTRAINT fk_document_user FOREIGN KEY (created_by)
    REFERENCES [user](user_id) ON DELETE NO ACTION ON UPDATE NO ACTION
);

CREATE TABLE document_version (
  version_id INT IDENTITY PRIMARY KEY,
  document_id INT NOT NULL,
  uploaded_by INT NOT NULL,
  version_number INT NOT NULL CONSTRAINT ck_version_number CHECK (version_number > 0),
  file_name VARCHAR(255) NOT NULL,
  file_path VARCHAR(500) NOT NULL,
  file_type VARCHAR(50) NOT NULL,
  file_size_bytes BIGINT NOT NULL CONSTRAINT ck_version_size CHECK (file_size_bytes >= 0),
  checksum VARCHAR(64) NOT NULL,
  change_note NVARCHAR(MAX) NULL,
  created_at DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
  CONSTRAINT uq_document_version UNIQUE (document_id, version_number),
  CONSTRAINT fk_version_document FOREIGN KEY (document_id)
    REFERENCES document(document_id) ON DELETE CASCADE ON UPDATE NO ACTION,
  CONSTRAINT fk_version_user FOREIGN KEY (uploaded_by)
    REFERENCES [user](user_id) ON DELETE NO ACTION ON UPDATE NO ACTION
);

CREATE TABLE document_share (
  share_id INT IDENTITY PRIMARY KEY,
  document_id INT NOT NULL,
  user_id INT NOT NULL,
  permission_level VARCHAR(20) NOT NULL DEFAULT 'View'
    CONSTRAINT ck_share_permission CHECK (permission_level IN ('View','Comment','Edit')),
  shared_by INT NOT NULL,
  shared_at DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
  expires_at DATETIME2 NULL,
  is_active BIT NOT NULL DEFAULT 1,
  CONSTRAINT uq_document_share_pair UNIQUE (document_id, user_id),
  CONSTRAINT fk_share_document FOREIGN KEY (document_id)
    REFERENCES document(document_id) ON DELETE CASCADE ON UPDATE NO ACTION,
  CONSTRAINT fk_share_user FOREIGN KEY (user_id)
    REFERENCES [user](user_id) ON DELETE NO ACTION ON UPDATE NO ACTION,
  CONSTRAINT fk_share_sharer FOREIGN KEY (shared_by)
    REFERENCES [user](user_id) ON DELETE NO ACTION ON UPDATE NO ACTION
);

CREATE TABLE document_lock (
  lock_id INT IDENTITY PRIMARY KEY,
  document_id INT NOT NULL CONSTRAINT uq_document_lock_document UNIQUE,
  locked_by INT NOT NULL,
  locked_at DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
  expires_at DATETIME2 NULL,
  reason VARCHAR(255) NULL,
  CONSTRAINT fk_lock_document FOREIGN KEY (document_id)
    REFERENCES document(document_id) ON DELETE CASCADE ON UPDATE NO ACTION,
  CONSTRAINT fk_lock_user FOREIGN KEY (locked_by)
    REFERENCES [user](user_id) ON DELETE NO ACTION ON UPDATE NO ACTION
);