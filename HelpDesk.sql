CREATE DATABASE HelpDeskDB;
GO

USE HelpDeskDB;
GO

-- 1. Role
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
                        phone VARCHAR(20) NULL,
                        is_active BIT NOT NULL DEFAULT 1,
                        created_at DATETIME2 NOT NULL DEFAULT CURRENT_TIMESTAMP,

                        CONSTRAINT fk_user_role
                            FOREIGN KEY (role_id) REFERENCES role(role_id)
                                ON DELETE NO ACTION ON UPDATE NO ACTION,

                        CONSTRAINT fk_user_department
                            FOREIGN KEY (department_id) REFERENCES department(department_id)
                                ON DELETE NO ACTION ON UPDATE NO ACTION
);

-- 4. Team
CREATE TABLE team (
                      team_id INT IDENTITY(1,1) PRIMARY KEY,
                      department_id INT NOT NULL,
                      team_name VARCHAR(100) NOT NULL UNIQUE,
                      description VARCHAR(255) NULL,
                      created_at DATETIME2 NOT NULL DEFAULT CURRENT_TIMESTAMP,

                      CONSTRAINT fk_team_department
                          FOREIGN KEY (department_id) REFERENCES department(department_id)
                              ON DELETE NO ACTION ON UPDATE NO ACTION
);

-- 5. Team Member
CREATE TABLE team_member (
                             team_member_id INT IDENTITY(1,1) PRIMARY KEY,
                             team_id INT NOT NULL,
                             user_id INT NOT NULL,
                             team_role VARCHAR(50) NOT NULL,
                             joined_at DATE NOT NULL DEFAULT CURRENT_TIMESTAMP,
                             is_active BIT NOT NULL DEFAULT 1,

                             CONSTRAINT fk_team_member_team
                                 FOREIGN KEY (team_id) REFERENCES team(team_id)
                                     ON DELETE CASCADE ON UPDATE NO ACTION,

                             CONSTRAINT fk_team_member_user
                                 FOREIGN KEY (user_id) REFERENCES [user](user_id)
                                     ON DELETE CASCADE ON UPDATE NO ACTION,

                             CONSTRAINT uq_team_member_pair
                                 UNIQUE (team_id, user_id),

                             CONSTRAINT ck_team_member_role
                                 CHECK (team_role IN ('Lead', 'Member'))
);

-- 6. Asset
CREATE TABLE asset (
                       asset_id INT IDENTITY(1,1) PRIMARY KEY,
                       asset_tag VARCHAR(50) NOT NULL UNIQUE,
                       asset_type VARCHAR(50) NOT NULL,
                       serial_number VARCHAR(100) NULL,
                       model VARCHAR(100) NULL,
                       status VARCHAR(30) NOT NULL DEFAULT 'Available',
                       assigned_to INT NULL,
                       purchased_at DATE NULL,

                       CONSTRAINT fk_asset_user
                           FOREIGN KEY (assigned_to) REFERENCES [user](user_id)
                               ON DELETE SET NULL ON UPDATE NO ACTION,

                       CONSTRAINT ck_asset_status
                           CHECK (status IN ('Available', 'Assigned', 'Maintenance', 'Retired'))
);

-- 7. Ticket
CREATE TABLE ticket (
                        ticket_id INT IDENTITY(1,1) PRIMARY KEY,
                        ticket_number VARCHAR(30) NOT NULL UNIQUE,
                        requester_id INT NOT NULL,
                        team_id INT NOT NULL,
                        asset_id INT NULL,
                        title VARCHAR(200) NOT NULL,
                        description VARCHAR(MAX) NOT NULL,
                        category VARCHAR(50) NOT NULL,
                        priority VARCHAR(20) NOT NULL DEFAULT 'Medium',
                        status VARCHAR(30) NOT NULL DEFAULT 'Open',
                        created_at DATETIME2 NOT NULL DEFAULT CURRENT_TIMESTAMP,
                        updated_at DATETIME2 NULL,
                        closed_at DATETIME2 NULL,

                        CONSTRAINT fk_ticket_requester
                            FOREIGN KEY (requester_id) REFERENCES [user](user_id)
                                ON DELETE NO ACTION ON UPDATE NO ACTION,

                        CONSTRAINT fk_ticket_team
                            FOREIGN KEY (team_id) REFERENCES team(team_id)
                                ON DELETE NO ACTION ON UPDATE NO ACTION,

                        CONSTRAINT fk_ticket_asset
                            FOREIGN KEY (asset_id) REFERENCES asset(asset_id)
                                ON DELETE SET NULL ON UPDATE NO ACTION,

                        CONSTRAINT ck_ticket_priority
                            CHECK (priority IN ('Low', 'Medium', 'High', 'Critical')),

                        CONSTRAINT ck_ticket_status
                            CHECK (status IN ('Open', 'In Progress', 'Resolved', 'Closed'))
);

-- 8. Ticket SLA
CREATE TABLE ticket_sla (
                            sla_id INT IDENTITY(1,1) PRIMARY KEY,
                            ticket_id INT NOT NULL UNIQUE,
                            target_response_min INT NOT NULL,
                            target_resolution_min INT NOT NULL,
                            first_response_at DATETIME2 NULL,
                            resolved_at DATETIME2 NULL,
                            breached BIT NOT NULL DEFAULT 0,

                            CONSTRAINT fk_ticket_sla_ticket
                                FOREIGN KEY (ticket_id) REFERENCES ticket(ticket_id)
                                    ON DELETE CASCADE ON UPDATE NO ACTION,

                            CONSTRAINT ck_sla_response
                                CHECK (target_response_min > 0),

                            CONSTRAINT ck_sla_resolution
                                CHECK (target_resolution_min > 0)
);

-- 9. Ticket Assignment
CREATE TABLE ticket_assignment (
                                   assignment_id INT IDENTITY(1,1) PRIMARY KEY,
                                   ticket_id INT NOT NULL,
                                   technician_id INT NOT NULL,
                                   assigned_by INT NOT NULL,
                                   assigned_at DATETIME2 NOT NULL DEFAULT CURRENT_TIMESTAMP,
                                   responsibility VARCHAR(50) NOT NULL,
                                   status VARCHAR(50) NOT NULL DEFAULT 'Assigned',

                                   CONSTRAINT fk_assignment_ticket
                                       FOREIGN KEY (ticket_id) REFERENCES ticket(ticket_id)
                                           ON DELETE CASCADE ON UPDATE NO ACTION,

                                   CONSTRAINT fk_assignment_technician
                                       FOREIGN KEY (technician_id) REFERENCES [user](user_id)
                                           ON DELETE NO ACTION ON UPDATE NO ACTION,

                                   CONSTRAINT fk_assignment_assigned_by
                                       FOREIGN KEY (assigned_by) REFERENCES [user](user_id)
                                           ON DELETE NO ACTION ON UPDATE NO ACTION,

                                   CONSTRAINT uq_assignment_pair
                                       UNIQUE (ticket_id, technician_id),

                                   CONSTRAINT ck_assignment_status
                                       CHECK (status IN ('Assigned', 'In Progress', 'Completed'))
);

-- 10. Ticket Comment
CREATE TABLE ticket_comment (
                                comment_id INT IDENTITY(1,1) PRIMARY KEY,
                                ticket_id INT NOT NULL,
                                user_id INT NOT NULL,
                                content VARCHAR(MAX) NOT NULL,
                                is_internal BIT NOT NULL DEFAULT 0,
                                created_at DATETIME2 NOT NULL DEFAULT CURRENT_TIMESTAMP,
                                updated_at DATETIME2 NULL,

                                CONSTRAINT fk_comment_ticket
                                    FOREIGN KEY (ticket_id) REFERENCES ticket(ticket_id)
                                        ON DELETE CASCADE ON UPDATE NO ACTION,

                                CONSTRAINT fk_comment_user
                                    FOREIGN KEY (user_id) REFERENCES [user](user_id)
                                        ON DELETE NO ACTION ON UPDATE NO ACTION
);

-- ALTER TABLE
ALTER TABLE ticket
    ADD CONSTRAINT ck_ticket_closed_at
        CHECK (status <> 'Closed' OR closed_at IS NOT NULL);

-- INDEXES
CREATE INDEX idx_user_role ON [user](role_id);
CREATE INDEX idx_user_department ON [user](department_id);

CREATE INDEX idx_team_department ON team(department_id);
CREATE INDEX idx_team_member_user ON team_member(user_id);

CREATE INDEX idx_asset_assigned_to ON asset(assigned_to);

CREATE INDEX idx_ticket_requester ON ticket(requester_id);
CREATE INDEX idx_ticket_team ON ticket(team_id);
CREATE INDEX idx_ticket_asset ON ticket(asset_id);
CREATE INDEX idx_ticket_status ON ticket(status);
CREATE INDEX idx_ticket_created_at ON ticket(created_at);

CREATE INDEX idx_assignment_technician ON ticket_assignment(technician_id);
CREATE INDEX idx_assignment_assigned_by ON ticket_assignment(assigned_by);
CREATE INDEX idx_comment_ticket ON ticket_comment(ticket_id);
CREATE INDEX idx_comment_user ON ticket_comment(user_id);

-- View all created tables
SELECT name FROM sys.tables;

-- DROP TABLES
-- Child tables must be dropped before parent tables.

/*
DROP TABLE IF EXISTS ticket_comment;
DROP TABLE IF EXISTS ticket_assignment;
DROP TABLE IF EXISTS ticket_sla;
DROP TABLE IF EXISTS ticket;
DROP TABLE IF EXISTS asset;
DROP TABLE IF EXISTS team_member;
DROP TABLE IF EXISTS team;
DROP TABLE IF EXISTS [user];
DROP TABLE IF EXISTS department;
DROP TABLE IF EXISTS role;
*/


