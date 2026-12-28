CREATE DATABASE SupportTicketDB;
GO

USE SupportTicketDB;
GO


-- 1. Role
CREATE TABLE role (
                      role_id INT IDENTITY(1,1) PRIMARY KEY,
                      role_name VARCHAR(50) NOT NULL UNIQUE,
                      description VARCHAR(255) NULL,
                      created_at DATETIME2 NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 2. User
CREATE TABLE [user] (
                        user_id INT IDENTITY(1,1) PRIMARY KEY,
                        role_id INT NOT NULL,
                        first_name VARCHAR(50) NOT NULL,
                        last_name VARCHAR(50) NOT NULL,
                        email VARCHAR(100) NOT NULL UNIQUE,
                        password_hash VARCHAR(255) NOT NULL,
                        phone VARCHAR(20) NULL,
                        is_active BIT NOT NULL DEFAULT 1,
                        created_at DATETIME2 NOT NULL DEFAULT CURRENT_TIMESTAMP,

                        CONSTRAINT fk_user_role
                            FOREIGN KEY (role_id) REFERENCES role(role_id)
                                ON DELETE NO ACTION ON UPDATE NO ACTION
);

-- 3. Customer Profile
CREATE TABLE customer_profile (
                                  profile_id INT IDENTITY(1,1) PRIMARY KEY,
                                  user_id INT NOT NULL UNIQUE,
                                  company_name VARCHAR(150) NULL,
                                  country VARCHAR(80) NULL,
                                  preferred_language VARCHAR(30) NOT NULL DEFAULT 'English',
                                  created_at DATETIME2 NOT NULL DEFAULT CURRENT_TIMESTAMP,

                                  CONSTRAINT fk_profile_user
                                      FOREIGN KEY (user_id) REFERENCES [user](user_id)
                                          ON DELETE CASCADE ON UPDATE NO ACTION
);

-- 4. Ticket Category
CREATE TABLE ticket_category (
                                 category_id INT IDENTITY(1,1) PRIMARY KEY,
                                 category_name VARCHAR(100) NOT NULL UNIQUE,
                                 description VARCHAR(255) NULL,
                                 parent_category_id INT NULL,
                                 is_active BIT NOT NULL DEFAULT 1,

                                 CONSTRAINT fk_category_parent
                                     FOREIGN KEY (parent_category_id)
                                         REFERENCES ticket_category(category_id)
                                         ON DELETE NO ACTION ON UPDATE NO ACTION
);

-- 5. Ticket
CREATE TABLE ticket (
                        ticket_id INT IDENTITY(1,1) PRIMARY KEY,
                        ticket_number VARCHAR(30) NOT NULL UNIQUE,
                        requester_id INT NOT NULL,
                        category_id INT NOT NULL,
                        subject VARCHAR(150) NOT NULL,
                        description VARCHAR(MAX) NOT NULL,
                        channel VARCHAR(30) NOT NULL DEFAULT 'Web',
                        priority VARCHAR(20) NOT NULL DEFAULT 'Medium',
                        status VARCHAR(30) NOT NULL DEFAULT 'Open',
                        created_at DATETIME2 NOT NULL DEFAULT CURRENT_TIMESTAMP,
                        updated_at DATETIME2 NULL,
                        closed_at DATETIME2 NULL,

                        CONSTRAINT fk_ticket_requester
                            FOREIGN KEY (requester_id) REFERENCES [user](user_id)
                                ON DELETE NO ACTION ON UPDATE NO ACTION,

                        CONSTRAINT fk_ticket_category
                            FOREIGN KEY (category_id) REFERENCES ticket_category(category_id)
                                ON DELETE NO ACTION ON UPDATE NO ACTION,

                        CONSTRAINT ck_ticket_channel
                            CHECK (channel IN ('Web', 'Email', 'Phone', 'Chat')),

                        CONSTRAINT ck_ticket_priority
                            CHECK (priority IN ('Low', 'Medium', 'High', 'Critical')),

                        CONSTRAINT ck_ticket_status
                            CHECK (status IN ('Open', 'In Progress', 'Resolved', 'Closed'))
);

-- 6. Ticket Assignment
CREATE TABLE ticket_assignment (
                                   assignment_id INT IDENTITY(1,1) PRIMARY KEY,
                                   ticket_id INT NOT NULL,
                                   agent_id INT NOT NULL,
                                   assigned_by INT NOT NULL,
                                   assigned_at DATETIME2 NOT NULL DEFAULT CURRENT_TIMESTAMP,
                                   responsibility VARCHAR(50) NOT NULL,
                                   is_active BIT NOT NULL DEFAULT 1,

                                   CONSTRAINT fk_assignment_ticket
                                       FOREIGN KEY (ticket_id) REFERENCES ticket(ticket_id)
                                           ON DELETE CASCADE ON UPDATE NO ACTION,

                                   CONSTRAINT fk_assignment_agent
                                       FOREIGN KEY (agent_id) REFERENCES [user](user_id)
                                           ON DELETE NO ACTION ON UPDATE NO ACTION,

                                   CONSTRAINT fk_assignment_assigned_by
                                       FOREIGN KEY (assigned_by) REFERENCES [user](user_id)
                                           ON DELETE NO ACTION ON UPDATE NO ACTION,

                                   CONSTRAINT uq_assignment_pair
                                       UNIQUE (ticket_id, agent_id)
);

-- 7. Tag
CREATE TABLE tag (
                     tag_id INT IDENTITY(1,1) PRIMARY KEY,
                     tag_name VARCHAR(50) NOT NULL UNIQUE,
                     description VARCHAR(255) NULL,
                     created_at DATETIME2 NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 8. Ticket Tag
CREATE TABLE ticket_tag (
                            ticket_tag_id INT IDENTITY(1,1) PRIMARY KEY,
                            ticket_id INT NOT NULL,
                            tag_id INT NOT NULL,
                            tagged_by INT NOT NULL,
                            tagged_at DATETIME2 NOT NULL DEFAULT CURRENT_TIMESTAMP,

                            CONSTRAINT fk_ticket_tag_ticket
                                FOREIGN KEY (ticket_id) REFERENCES ticket(ticket_id)
                                    ON DELETE CASCADE ON UPDATE NO ACTION,

                            CONSTRAINT fk_ticket_tag_tag
                                FOREIGN KEY (tag_id) REFERENCES tag(tag_id)
                                    ON DELETE CASCADE ON UPDATE NO ACTION,

                            CONSTRAINT fk_ticket_tag_user
                                FOREIGN KEY (tagged_by) REFERENCES [user](user_id)
                                    ON DELETE NO ACTION ON UPDATE NO ACTION,

                            CONSTRAINT uq_ticket_tag_pair
                                UNIQUE (ticket_id, tag_id)
);

-- 9. Ticket Message
CREATE TABLE ticket_message (
                                message_id INT IDENTITY(1,1) PRIMARY KEY,
                                ticket_id INT NOT NULL,
                                author_id INT NOT NULL,
                                message_body VARCHAR(MAX) NOT NULL,
                                is_internal BIT NOT NULL DEFAULT 0,
                                created_at DATETIME2 NOT NULL DEFAULT CURRENT_TIMESTAMP,
                                updated_at DATETIME2 NULL,

                                CONSTRAINT fk_message_ticket
                                    FOREIGN KEY (ticket_id) REFERENCES ticket(ticket_id)
                                        ON DELETE CASCADE ON UPDATE NO ACTION,

                                CONSTRAINT fk_message_author
                                    FOREIGN KEY (author_id) REFERENCES [user](user_id)
                                        ON DELETE NO ACTION ON UPDATE NO ACTION
);

-- 10. Ticket Attachment
CREATE TABLE ticket_attachment (
                                   attachment_id INT IDENTITY(1,1) PRIMARY KEY,
                                   message_id INT NOT NULL,
                                   uploaded_by INT NOT NULL,
                                   file_name VARCHAR(255) NOT NULL,
                                   file_path VARCHAR(500) NOT NULL,
                                   file_type VARCHAR(50) NOT NULL,
                                   file_size_bytes BIGINT NOT NULL,
                                   uploaded_at DATETIME2 NOT NULL DEFAULT CURRENT_TIMESTAMP,

                                   CONSTRAINT fk_attachment_message
                                       FOREIGN KEY (message_id) REFERENCES ticket_message(message_id)
                                           ON DELETE CASCADE ON UPDATE NO ACTION,

                                   CONSTRAINT fk_attachment_user
                                       FOREIGN KEY (uploaded_by) REFERENCES [user](user_id)
                                           ON DELETE NO ACTION ON UPDATE NO ACTION,

                                   CONSTRAINT ck_attachment_size
                                       CHECK (file_size_bytes >= 0)
);

-- Verify created tables

SELECT name FROM sys.tables;

-- ALTER TABLE
ALTER TABLE ticket
    ADD CONSTRAINT ck_ticket_closed_at
        CHECK (status <> 'Closed' OR closed_at IS NOT NULL);

ALTER TABLE ticket_category
    ADD CONSTRAINT ck_category_parent
        CHECK (parent_category_id IS NULL OR parent_category_id <> category_id);

-- INDEXES
CREATE INDEX idx_user_role ON [user](role_id);

CREATE INDEX idx_category_parent ON ticket_category(parent_category_id);

CREATE INDEX idx_ticket_requester ON ticket(requester_id);
CREATE INDEX idx_ticket_category ON ticket(category_id);
CREATE INDEX idx_ticket_status ON ticket(status);
CREATE INDEX idx_ticket_created_at ON ticket(created_at);

CREATE INDEX idx_assignment_agent ON ticket_assignment(agent_id);
CREATE INDEX idx_assignment_assigned_by ON ticket_assignment(assigned_by);

CREATE INDEX idx_ticket_tag_tag ON ticket_tag(tag_id);
CREATE INDEX idx_ticket_tag_user ON ticket_tag(tagged_by);

CREATE INDEX idx_message_ticket ON ticket_message(ticket_id);
CREATE INDEX idx_message_author ON ticket_message(author_id);

CREATE INDEX idx_attachment_message ON ticket_attachment(message_id);
CREATE INDEX idx_attachment_user ON ticket_attachment(uploaded_by);

-- Verify indexes
SELECT name FROM sys.indexes
WHERE name LIKE 'idx[_]%';



-- VALIDATION TESTS

BEGIN
    DECLARE @results TABLE (
                               test_name VARCHAR(100),
                               result VARCHAR(10),
                               details VARCHAR(MAX)
                           );

    DECLARE @role_id INT,
        @user_id INT,
        @root_id INT,
        @category_id INT,
        @ticket_id INT,
        @tag_id INT,
        @message_id INT;

    -- Prepare test data

    INSERT INTO role (role_name)
    VALUES ('TestRole');

    SET @role_id = SCOPE_IDENTITY();

    INSERT INTO [user]
    (role_id, first_name, last_name, email, password_hash)
    VALUES
        (@role_id, 'Test', 'User', 'test@example.com', 'test_hash');

    SET @user_id = SCOPE_IDENTITY();

    -- Test 5: Valid parent and child

    INSERT INTO @results
    VALUES ('5. Valid parent and child', 'PASS', 'Insert successful');

    -- Test 1: Customer profile

    INSERT INTO customer_profile (user_id)
    VALUES (@user_id);

    INSERT INTO @results
    VALUES (
               '1. Customer profile',
               CASE WHEN (
                             SELECT COUNT(*) FROM customer_profile
                             WHERE user_id = @user_id
                         ) = 1 THEN 'PASS' ELSE 'FAIL' END,
               'Verify one customer profile'
           );

    -- Test 2: Root and child categories

    INSERT INTO ticket_category (category_name, parent_category_id)
    VALUES ('TestRoot', NULL);

    SET @root_id = SCOPE_IDENTITY();

    INSERT INTO ticket_category (category_name, parent_category_id)
    VALUES ('TestChild', @root_id);

    SET @category_id = SCOPE_IDENTITY();

    INSERT INTO @results
    VALUES ('2. Root and child categories', 'PASS', 'Insert successful');

    -- Prepare ticket and tag

    INSERT INTO ticket
    (ticket_number, requester_id, category_id, subject, description)
    VALUES
        ('T-TEST-101', @user_id, @category_id, 'Test ticket', 'Test description');

    SET @ticket_id = SCOPE_IDENTITY();

    INSERT INTO tag (tag_name)
    VALUES ('TestTag');

    SET @tag_id = SCOPE_IDENTITY();

    INSERT INTO ticket_tag (ticket_id, tag_id, tagged_by)
    VALUES (@ticket_id, @tag_id, @user_id);

    -- Test 3: Duplicate ticket tag

    BEGIN TRY
        INSERT INTO ticket_tag (ticket_id, tag_id, tagged_by)
        VALUES (@ticket_id, @tag_id, @user_id);

        INSERT INTO @results
        VALUES ('3. Duplicate ticket tag', 'FAIL', 'Duplicate accepted');
    END TRY
    BEGIN CATCH
        INSERT INTO @results
        VALUES (
                   '3. Duplicate ticket tag',
                   CASE WHEN ERROR_NUMBER() IN (2601, 2627)
                            THEN 'PASS' ELSE 'FAIL' END,
                   ERROR_MESSAGE()
               );
    END CATCH;

    -- Test 4: Internal message

    INSERT INTO ticket_message
    (ticket_id, author_id, message_body, is_internal)
    VALUES
        (@ticket_id, @user_id, 'Internal test message', 1);

    SET @message_id = SCOPE_IDENTITY();

    INSERT INTO @results
    VALUES (
               '4. Internal message',
               CASE WHEN EXISTS (
                   SELECT 1 FROM ticket_message
                   WHERE message_id = @message_id
                     AND is_internal = 1
               ) THEN 'PASS' ELSE 'FAIL' END,
               'Verify internal message flag'
           );

    -- Test 6: Invalid foreign key

    BEGIN TRY
        INSERT INTO ticket_category
        (category_name, parent_category_id)
        VALUES ('InvalidCategory', -1);

        INSERT INTO @results
        VALUES ('6. Invalid foreign key', 'FAIL', 'Invalid parent accepted');
    END TRY
    BEGIN CATCH
        INSERT INTO @results
        VALUES (
                   '6. Invalid foreign key',
                   CASE WHEN ERROR_NUMBER() = 547
                            THEN 'PASS' ELSE 'FAIL' END,
                   ERROR_MESSAGE()
               );
    END CATCH;

    -- Test 7: Duplicate unique value

    BEGIN TRY
        INSERT INTO role (role_name)
        VALUES ('TestRole');

        INSERT INTO @results
        VALUES ('7. Duplicate unique value', 'FAIL', 'Duplicate accepted');
    END TRY
    BEGIN CATCH
        INSERT INTO @results
        VALUES (
                   '7. Duplicate unique value',
                   CASE WHEN ERROR_NUMBER() IN (2601, 2627)
                            THEN 'PASS' ELSE 'FAIL' END,
                   ERROR_MESSAGE()
               );
    END CATCH;

    -- Display test results

    SELECT * FROM @results
    ORDER BY test_name;
END;

-- DROP TABLES
/*
DROP TABLE IF EXISTS ticket_attachment;
DROP TABLE IF EXISTS ticket_message;
DROP TABLE IF EXISTS ticket_tag;
DROP TABLE IF EXISTS tag;
DROP TABLE IF EXISTS ticket_assignment;
DROP TABLE IF EXISTS ticket;
DROP TABLE IF EXISTS ticket_category;
DROP TABLE IF EXISTS customer_profile;
DROP TABLE IF EXISTS [user];
DROP TABLE IF EXISTS role;
*/