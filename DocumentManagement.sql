
CREATE DATABASE DocumentManagementDB;
GO

USE DocumentManagementDB;
GO

--1. Role
CREATE TABLE role (
                      role_id INT IDENTITY(1,1) PRIMARY KEY,
                      role_name VARCHAR(50) NOT NULL UNIQUE,
                      description VARCHAR(255) NULL,
                      created_at DATETIME2 NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 2. Department
CREATE TABLE department (
                            department_id INT IDENTITY(1,1) PRIMARY KEY,
                            department_name VARCHAR(100) NOT NULL UNIQUE,
                            location VARCHAR(100) NULL,
                            created_at DATETIME2 NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 3. User
CREATE TABLE [user] (
                        user_id INT IDENTITY(1,1) PRIMARY KEY,
                        role_id INT NOT NULL,
                        department_id INT NOT NULL,
                        first_name VARCHAR(50) NOT NULL,
                        last_name VARCHAR(50) NOT NULL,
                        email VARCHAR(100) NOT NULL UNIQUE,
                        password_hash VARCHAR(255) NOT NULL,
                        is_active BIT NOT NULL DEFAULT 1,
                        created_at DATETIME2 NOT NULL DEFAULT CURRENT_TIMESTAMP,

                        CONSTRAINT fk_user_role
                            FOREIGN KEY (role_id) REFERENCES role(role_id)
                                ON DELETE NO ACTION ON UPDATE NO ACTION,

                        CONSTRAINT fk_user_department
                            FOREIGN KEY (department_id) REFERENCES department(department_id)
                                ON DELETE NO ACTION ON UPDATE NO ACTION
);

-- 4. User Group
CREATE TABLE user_group (
                            group_id INT IDENTITY(1,1) PRIMARY KEY,
                            group_name VARCHAR(100) NOT NULL UNIQUE,
                            department_id INT NOT NULL,
                            description VARCHAR(255) NULL,
                            created_at DATETIME2 NOT NULL DEFAULT CURRENT_TIMESTAMP,

                            CONSTRAINT fk_user_group_department
                                FOREIGN KEY (department_id) REFERENCES department(department_id)
                                    ON DELETE NO ACTION ON UPDATE NO ACTION
);

-- 5. Group Member
CREATE TABLE group_member (
                              group_member_id INT IDENTITY(1,1) PRIMARY KEY,
                              group_id INT NOT NULL,
                              user_id INT NOT NULL,
                              group_role VARCHAR(50) NOT NULL,
                              joined_at DATE NOT NULL DEFAULT CURRENT_TIMESTAMP,
                              is_active BIT NOT NULL DEFAULT 1,

                              CONSTRAINT fk_group_member_group
                                  FOREIGN KEY (group_id) REFERENCES user_group(group_id)
                                      ON DELETE CASCADE ON UPDATE NO ACTION,

                              CONSTRAINT fk_group_member_user
                                  FOREIGN KEY (user_id) REFERENCES [user](user_id)
                                      ON DELETE CASCADE ON UPDATE NO ACTION,

                              CONSTRAINT uq_group_member_pair
                                  UNIQUE (group_id, user_id),

                              CONSTRAINT ck_group_member_role
                                  CHECK (group_role IN ('Lead', 'Member'))
);

-- 6. Folder
CREATE TABLE folder (
                        folder_id INT IDENTITY(1,1) PRIMARY KEY,
                        department_id INT NOT NULL,
                        parent_folder_id INT NULL,
                        created_by INT NOT NULL,
                        folder_name VARCHAR(150) NOT NULL,
                        folder_path VARCHAR(500) NOT NULL,
                        is_public BIT NOT NULL DEFAULT 0,
                        created_at DATETIME2 NOT NULL DEFAULT CURRENT_TIMESTAMP,
                        updated_at DATETIME2 NULL,

                        CONSTRAINT fk_folder_department
                            FOREIGN KEY (department_id) REFERENCES department(department_id)
                                ON DELETE NO ACTION ON UPDATE NO ACTION,

                        CONSTRAINT fk_folder_parent
                            FOREIGN KEY (parent_folder_id) REFERENCES folder(folder_id)
                                ON DELETE NO ACTION ON UPDATE NO ACTION,

                        CONSTRAINT fk_folder_user
                            FOREIGN KEY (created_by) REFERENCES [user](user_id)
                                ON DELETE NO ACTION ON UPDATE NO ACTION,

                        CONSTRAINT uq_folder_name
                            UNIQUE (parent_folder_id, folder_name)
);

-- 7. Document
CREATE TABLE document (
                          document_id INT IDENTITY(1,1) PRIMARY KEY,
                          folder_id INT NOT NULL,
                          created_by INT NOT NULL,
                          title VARCHAR(200) NOT NULL,
                          description VARCHAR(MAX) NULL,
                          status VARCHAR(30) NOT NULL DEFAULT 'Draft',
                          current_version_no INT NOT NULL DEFAULT 0,
                          created_at DATETIME2 NOT NULL DEFAULT CURRENT_TIMESTAMP,
                          updated_at DATETIME2 NULL,

                          CONSTRAINT fk_document_folder
                              FOREIGN KEY (folder_id) REFERENCES folder(folder_id)
                                  ON DELETE NO ACTION ON UPDATE NO ACTION,

                          CONSTRAINT fk_document_user
                              FOREIGN KEY (created_by) REFERENCES [user](user_id)
                                  ON DELETE NO ACTION ON UPDATE NO ACTION,

                          CONSTRAINT ck_document_status
                              CHECK (status IN ('Draft', 'Active', 'Archived')),

                          CONSTRAINT ck_document_version_no
                              CHECK (current_version_no >= 0)
);

-- 8. Document Version
CREATE TABLE document_version (
                                  version_id INT IDENTITY(1,1) PRIMARY KEY,
                                  document_id INT NOT NULL,
                                  uploaded_by INT NOT NULL,
                                  version_number INT NOT NULL,
                                  file_name VARCHAR(255) NOT NULL,
                                  file_path VARCHAR(500) NOT NULL,
                                  file_type VARCHAR(50) NOT NULL,
                                  file_size_bytes BIGINT NOT NULL,
                                  checksum VARCHAR(64) NOT NULL,
                                  change_note VARCHAR(MAX) NULL,
                                  created_at DATETIME2 NOT NULL DEFAULT CURRENT_TIMESTAMP,

                                  CONSTRAINT fk_version_document
                                      FOREIGN KEY (document_id) REFERENCES document(document_id)
                                          ON DELETE NO ACTION ON UPDATE NO ACTION,

                                  CONSTRAINT fk_version_user
                                      FOREIGN KEY (uploaded_by) REFERENCES [user](user_id)
                                          ON DELETE NO ACTION ON UPDATE NO ACTION,

                                  CONSTRAINT uq_document_version
                                      UNIQUE (document_id, version_number),

                                  CONSTRAINT ck_version_number
                                      CHECK (version_number > 0),

                                  CONSTRAINT ck_file_size
                                      CHECK (file_size_bytes >= 0)
);

-- 9. Document Share
CREATE TABLE document_share (
                                share_id INT IDENTITY(1,1) PRIMARY KEY,
                                document_id INT NOT NULL,
                                user_id INT NOT NULL,
                                permission_level VARCHAR(20) NOT NULL DEFAULT 'View',
                                shared_by INT NOT NULL,
                                shared_at DATETIME2 NOT NULL DEFAULT CURRENT_TIMESTAMP,
                                expires_at DATETIME2 NULL,
                                is_active BIT NOT NULL DEFAULT 1,

                                CONSTRAINT fk_share_document
                                    FOREIGN KEY (document_id) REFERENCES document(document_id)
                                        ON DELETE CASCADE ON UPDATE NO ACTION,

                                CONSTRAINT fk_share_user
                                    FOREIGN KEY (user_id) REFERENCES [user](user_id)
                                        ON DELETE NO ACTION ON UPDATE NO ACTION,

                                CONSTRAINT fk_share_shared_by
                                    FOREIGN KEY (shared_by) REFERENCES [user](user_id)
                                        ON DELETE NO ACTION ON UPDATE NO ACTION,

                                CONSTRAINT uq_document_share
                                    UNIQUE (document_id, user_id),

                                CONSTRAINT ck_share_permission
                                    CHECK (permission_level IN ('View', 'Edit', 'Owner'))
);

-- 10. Document Lock
CREATE TABLE document_lock (
                               lock_id INT IDENTITY(1,1) PRIMARY KEY,
                               document_id INT NOT NULL UNIQUE,
                               locked_by INT NOT NULL,
                               locked_at DATETIME2 NOT NULL DEFAULT CURRENT_TIMESTAMP,
                               expires_at DATETIME2 NULL,
                               reason VARCHAR(255) NULL,

                               CONSTRAINT fk_lock_document
                                   FOREIGN KEY (document_id) REFERENCES document(document_id)
                                       ON DELETE CASCADE ON UPDATE NO ACTION,

                               CONSTRAINT fk_lock_user
                                   FOREIGN KEY (locked_by) REFERENCES [user](user_id)
                                       ON DELETE NO ACTION ON UPDATE NO ACTION
);

-- Verify created tables
SELECT name FROM sys.tables;



-- ALTER TABLE
ALTER TABLE folder
    ADD CONSTRAINT ck_folder_parent
        CHECK (parent_folder_id IS NULL OR parent_folder_id <> folder_id);

-- INDEXES
CREATE INDEX idx_user_role ON [user](role_id);
CREATE INDEX idx_user_department ON [user](department_id);

CREATE INDEX idx_group_department ON user_group(department_id);
CREATE INDEX idx_group_member_user ON group_member(user_id);

CREATE INDEX idx_folder_department ON folder(department_id);
CREATE INDEX idx_folder_created_by ON folder(created_by);

CREATE INDEX idx_document_folder ON document(folder_id);
CREATE INDEX idx_document_created_by ON document(created_by);
CREATE INDEX idx_document_status ON document(status);
CREATE INDEX idx_document_created_at ON document(created_at);

CREATE INDEX idx_version_uploaded_by ON document_version(uploaded_by);

CREATE INDEX idx_share_user ON document_share(user_id);
CREATE INDEX idx_share_shared_by ON document_share(shared_by);

CREATE INDEX idx_lock_user ON document_lock(locked_by);

-- Verify indexes
SELECT name FROM sys.indexes
WHERE name LIKE 'idx[_]%';




-- TRIGGERS
GO

CREATE OR ALTER TRIGGER trg_document_version
    ON document_version
    AFTER INSERT, UPDATE, DELETE
    AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM deleted)
        BEGIN
            THROW 50001, 'Document versions cannot be modified or deleted.', 1;
        END;

    UPDATE document
    SET current_version_no = (
        SELECT MAX(version_number)
        FROM document_version
        WHERE document_version.document_id = document.document_id
    )
    WHERE document_id IN (
        SELECT document_id FROM inserted
    );
END;

GO

CREATE OR ALTER TRIGGER trg_current_version
    ON document
    AFTER INSERT, UPDATE
    AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted i
        WHERE i.current_version_no <> ISNULL((
                                                 SELECT MAX(v.version_number)
                                                 FROM document_version v
                                                 WHERE v.document_id = i.document_id
                                             ), 0)
    )
        BEGIN
            THROW 50002, 'Invalid current version number.', 1;
        END;
END;

GO

-- DROP TABLES
-- Child tables must be dropped before parent tables.

/*
DROP TABLE IF EXISTS document_lock;
DROP TABLE IF EXISTS document_share;
DROP TABLE IF EXISTS document_version;
DROP TABLE IF EXISTS document;
DROP TABLE IF EXISTS folder;
DROP TABLE IF EXISTS group_member;
DROP TABLE IF EXISTS user_group;
DROP TABLE IF EXISTS [user];
DROP TABLE IF EXISTS department;
DROP TABLE IF EXISTS role;
*/