USE HelpDeskDB;

SELECT * FROM role;
SELECT * FROM department;
SELECT * FROM [user];
SELECT * FROM ticket;

-- Task 1: Insert Department, Team, Technician and Team Member

-- Ensure Technician role exists
IF NOT EXISTS (
    SELECT 1 FROM role WHERE role_name = 'Technician'
)
    BEGIN
        INSERT INTO role (role_name)
        VALUES ('Technician');
    END;

-- Insert Department
INSERT INTO department (department_name, location)
VALUES ('Customer Support', 'Muscat');

-- Insert Team
INSERT INTO team (department_id, team_name)
VALUES (
           (SELECT department_id FROM department
            WHERE department_name = 'Customer Support'),
           'Support Team'
       );

-- Insert Technician
INSERT INTO [user]
(role_id, department_id, first_name, last_name, email, password_hash)
VALUES (
           (SELECT role_id FROM role WHERE role_name = 'Technician'),
           (SELECT department_id FROM department
            WHERE department_name = 'Customer Support'),
           'Lina', 'Ahmed', 'lina@example.com', 'test_hash'
       );

-- Insert Team Member
INSERT INTO team_member (team_id, user_id, team_role)
VALUES (
           (SELECT team_id FROM team WHERE team_name = 'Support Team'),
           (SELECT user_id FROM [user] WHERE email = 'lina@example.com'),
           'Member'
       );

-- Verify results
SELECT * FROM department;
SELECT * FROM team;
SELECT * FROM [user];
SELECT * FROM team_member;



-- Prepare sample roles and departments

INSERT INTO role (role_name)
SELECT v.role_name
FROM (VALUES ('Admin'), ('Manager'),
             ('Technician'), ('Requester')) v(role_name)
WHERE NOT EXISTS (
    SELECT 1 FROM role r
    WHERE r.role_name = v.role_name
);

INSERT INTO department (department_name)
SELECT v.department_name
FROM (VALUES ('IT'), ('Finance'), ('HR')) v(department_name)
WHERE NOT EXISTS (
    SELECT 1 FROM department d
    WHERE d.department_name = v.department_name
);

-- Sample users

INSERT INTO [user]
(role_id, department_id, first_name, last_name, email, password_hash)
SELECT r.role_id, d.department_id,
       v.first_name, v.last_name, v.email, 'test_hash'
FROM (VALUES
          ('Ana', 'Smith', 'ana@example.com', 'Manager', 'IT'),
          ('Ben', 'Smith', 'ben@example.com', 'Technician', 'IT'),
          ('Cara', 'Smith', 'cara@example.com', 'Requester', 'Finance')
     ) v(first_name, last_name, email, role_name, department_name)
         JOIN role r ON r.role_name = v.role_name
         JOIN department d ON d.department_name = v.department_name
WHERE NOT EXISTS (
    SELECT 1 FROM [user] u WHERE u.email = v.email
);

-- Sample teams

INSERT INTO team (department_id, team_name)
SELECT d.department_id, v.team_name
FROM (VALUES ('Network'), ('Applications')) v(team_name)
         CROSS JOIN department d
WHERE d.department_name = 'IT'
  AND NOT EXISTS (
    SELECT 1 FROM team t WHERE t.team_name = v.team_name
);

SELECT * FROM [user];
SELECT * FROM team;

-- Sample team members

INSERT INTO team_member (team_id, user_id, team_role)
VALUES
    (
        (SELECT team_id FROM team WHERE team_name = 'Network'),
        (SELECT user_id FROM [user] WHERE email = 'ben@example.com'),
        'Lead'
    ),
    (
        (SELECT team_id FROM team WHERE team_name = 'Applications'),
        (SELECT user_id FROM [user] WHERE email = 'ana@example.com'),
        'Member'
    );

-- Sample assets

INSERT INTO asset (asset_tag, asset_type, status, assigned_to)
VALUES
    (
        'LAP-01', 'Laptop', 'Assigned',
        (SELECT user_id FROM [user] WHERE email = 'cara@example.com')
    ),
    (
        'MON-02', 'Monitor', 'Available', NULL
    );

-- Sample tickets

SET IDENTITY_INSERT ticket ON;

INSERT INTO ticket
(ticket_id, ticket_number, requester_id, team_id, asset_id,
 title, description, category, priority, status, closed_at)
VALUES
    (
        300, 'INC-100',
        (SELECT user_id FROM [user] WHERE email = 'cara@example.com'),
        (SELECT team_id FROM team WHERE team_name = 'Network'),
        (SELECT asset_id FROM asset WHERE asset_tag = 'LAP-01'),
        'Network issue', 'Connection problem',
        'Network', 'High', 'Open', NULL
    ),
    (
        301, 'REQ-101',
        (SELECT user_id FROM [user] WHERE email = 'ana@example.com'),
        (SELECT team_id FROM team WHERE team_name = 'Applications'),
        NULL,
        'Software request', 'Install software',
        'Software', 'Low', 'Closed', CURRENT_TIMESTAMP
    );

SET IDENTITY_INSERT ticket OFF;

-- Sample SLA

INSERT INTO ticket_sla
(ticket_id, target_response_min, target_resolution_min, breached)
VALUES
    (300, 60, 480, 0),
    (301, 60, 480, 0);

-- Sample assignments

INSERT INTO ticket_assignment
(ticket_id, technician_id, assigned_by, responsibility)
VALUES
    (
        300,
        (SELECT user_id FROM [user] WHERE email = 'ben@example.com'),
        (SELECT user_id FROM [user] WHERE email = 'ana@example.com'),
        'Owner'
    ),
    (
        301,
        (SELECT user_id FROM [user] WHERE email = 'ben@example.com'),
        (SELECT user_id FROM [user] WHERE email = 'ana@example.com'),
        'Helper'
    );

-- Sample comments

INSERT INTO ticket_comment
(ticket_id, user_id, content, is_internal)
VALUES
    (
        300,
        (SELECT user_id FROM [user] WHERE email = 'ben@example.com'),
        'Investigating the issue', 1
    ),
    (
        300,
        (SELECT user_id FROM [user] WHERE email = 'cara@example.com'),
        'Please check the connection', 0
    );

SELECT * FROM ticket;


-- Task 2: Insert Asset and Ticket

INSERT INTO asset (asset_tag, asset_type, status)
VALUES ('LAP-03', 'Laptop', 'Available');

INSERT INTO ticket
(ticket_number, requester_id, team_id, asset_id,
 title, description, category, priority, status)
VALUES (
           'INC-102',
           (SELECT user_id FROM [user] WHERE email = 'cara@example.com'),
           (SELECT team_id FROM team WHERE team_name = 'Network'),
           (SELECT asset_id FROM asset WHERE asset_tag = 'LAP-03'),
           'Laptop issue',
           'Laptop is not working',
           'Hardware',
           'High',
           'Open'
       );

INSERT INTO ticket_sla
(ticket_id, target_response_min, target_resolution_min)
VALUES (
           (SELECT ticket_id FROM ticket WHERE ticket_number = 'INC-102'),
           60, 480
       );

SELECT * FROM asset;
SELECT * FROM ticket;



-- Task 3: Insert Ticket Without Asset

INSERT INTO ticket
(ticket_number, requester_id, team_id, asset_id,
 title, description, category, priority, status)
VALUES (
           'REQ-103',
           (SELECT user_id FROM [user] WHERE email = 'cara@example.com'),
           (SELECT team_id FROM team WHERE team_name = 'Applications'),
           NULL,
           'Software request',
           'Install new software',
           'Software',
           'Medium',
           'Open'
       );

INSERT INTO ticket_sla
(ticket_id, target_response_min, target_resolution_min)
VALUES (
           (SELECT ticket_id FROM ticket WHERE ticket_number = 'REQ-103'),
           60, 480
       );

SELECT * FROM ticket;
SELECT * FROM ticket_sla;


-- Task 4: Insert Ticket Assignments

INSERT INTO ticket_assignment
(ticket_id, technician_id, assigned_by, responsibility)
VALUES
    (
        302,
        (SELECT user_id FROM [user] WHERE email = 'ben@example.com'),
        (SELECT user_id FROM [user] WHERE email = 'ana@example.com'),
        'Owner'
    ),
    (
        302,
        (SELECT user_id FROM [user] WHERE email = 'lina@example.com'),
        (SELECT user_id FROM [user] WHERE email = 'ana@example.com'),
        'Helper'
    );

SELECT * FROM ticket_assignment
WHERE ticket_id = 302;


-- Task 5: Insert Ticket Comments

INSERT INTO ticket_comment
(ticket_id, user_id, content, is_internal)
VALUES
    (
        302,
        (SELECT user_id FROM [user] WHERE email = 'ben@example.com'),
        'Checking the laptop issue',
        1
    ),
    (
        302,
        (SELECT user_id FROM [user] WHERE email = 'cara@example.com'),
        'Thank you for your support',
        0
    );

SELECT * FROM ticket_comment
WHERE ticket_id = 302;


-- Task 6: Open High-Priority Tickets

SELECT
    t.ticket_id,
    t.ticket_number,
    t.title,
    t.status,
    t.priority,
    CONCAT(u.first_name, ' ', u.last_name) AS requester_name,
    tm.team_name
FROM ticket t
         JOIN [user] u ON t.requester_id = u.user_id
         JOIN team tm ON t.team_id = tm.team_id
WHERE t.status = 'Open'
  AND t.priority = 'High'
ORDER BY t.ticket_id;


-- Task 7: Count Comments per Ticket

SELECT ticket_id, COUNT(*) AS comment_count
FROM ticket_comment
GROUP BY ticket_id
ORDER BY ticket_id;

-- Task 8: Assets Without Tickets

SELECT a.asset_id, a.asset_tag, a.asset_type
FROM asset a
         LEFT JOIN ticket t ON a.asset_id = t.asset_id
WHERE t.ticket_id IS NULL;


-- Task 9: Count Tickets per Technician

SELECT u.user_id,
       CONCAT(u.first_name, ' ', u.last_name) AS technician_name,
       COUNT(ta.ticket_id) AS ticket_count
FROM [user] u
         JOIN role r ON u.role_id = r.role_id
         LEFT JOIN ticket_assignment ta ON u.user_id = ta.technician_id
WHERE r.role_name = 'Technician'
GROUP BY u.user_id, u.first_name, u.last_name
ORDER BY ticket_count DESC;

---------------------------------------------------------

-- Task 10: Update Ticket and SLA

UPDATE ticket
SET status = 'In Progress'
WHERE ticket_id = 300;

SELECT @@ROWCOUNT AS updated_tickets;

UPDATE ticket_sla
SET first_response_at = CURRENT_TIMESTAMP
WHERE ticket_id = 300;

SELECT @@ROWCOUNT AS updated_sla;

SELECT * FROM ticket WHERE ticket_id = 300;
SELECT * FROM ticket_sla WHERE ticket_id = 300;



-- Task 11: Delete Ticket and Related Records

DELETE FROM ticket_comment WHERE ticket_id = 301;
SELECT @@ROWCOUNT AS deleted_comments;

DELETE FROM ticket_assignment WHERE ticket_id = 301;
SELECT @@ROWCOUNT AS deleted_assignments;

DELETE FROM ticket_sla WHERE ticket_id = 301;
SELECT @@ROWCOUNT AS deleted_sla;

DELETE FROM ticket WHERE ticket_id = 301;
SELECT @@ROWCOUNT AS deleted_tickets;

SELECT * FROM ticket WHERE ticket_id = 301;



-- Task 12: Successful Transaction (COMMIT)

BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO ticket
    (ticket_number, requester_id, team_id, title, description, category)
    VALUES (
               'INC-104',
               (SELECT user_id FROM [user] WHERE email = 'cara@example.com'),
               (SELECT team_id FROM team WHERE team_name = 'Network'),
               'Network issue', 'Connection failed', 'Network'
           );

    INSERT INTO ticket_sla
    (ticket_id, target_response_min, target_resolution_min)
    VALUES (
               (SELECT ticket_id FROM ticket WHERE ticket_number = 'INC-104'),
               60, 480
           );

    INSERT INTO ticket_assignment
    (ticket_id, technician_id, assigned_by, responsibility)
    VALUES (
               (SELECT ticket_id FROM ticket WHERE ticket_number = 'INC-104'),
               (SELECT user_id FROM [user] WHERE email = 'ben@example.com'),
               (SELECT user_id FROM [user] WHERE email = 'ana@example.com'),
               'Owner'
           );

    COMMIT TRANSACTION;

    SELECT 'COMMIT Successful' AS result;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    SELECT ERROR_MESSAGE() AS error;
END CATCH;

SELECT * FROM ticket WHERE ticket_number = 'INC-104';



-- Task 12: Failed Transaction (ROLLBACK)

BEGIN
    DECLARE @rollback_id INT;

    BEGIN TRY
        BEGIN TRANSACTION;

        INSERT INTO ticket
        (ticket_number, requester_id, team_id, title, description, category)
        VALUES (
                   'INC-105',
                   (SELECT user_id FROM [user] WHERE email = 'cara@example.com'),
                   (SELECT team_id FROM team WHERE team_name = 'Network'),
                   'Test ticket', 'Rollback test', 'Network'
               );

        SET @rollback_id = SCOPE_IDENTITY();

        INSERT INTO ticket_sla
        (ticket_id, target_response_min, target_resolution_min)
        VALUES (@rollback_id, 60, 480);

        INSERT INTO ticket_assignment
        (ticket_id, technician_id, assigned_by, responsibility)
        VALUES (
                   @rollback_id,
                   (SELECT user_id FROM [user] WHERE email = 'ben@example.com'),
                   (SELECT user_id FROM [user] WHERE email = 'ana@example.com'),
                   'Owner'
               );

        -- Intentional duplicate assignment
        INSERT INTO ticket_assignment
        (ticket_id, technician_id, assigned_by, responsibility)
        SELECT ticket_id, technician_id, assigned_by, responsibility
        FROM ticket_assignment
        WHERE ticket_id = @rollback_id;

        ROLLBACK TRANSACTION;
        SELECT 'FAIL: Duplicate accepted' AS result;

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        SELECT
            CASE WHEN ERROR_NUMBER() IN (2601, 2627)
                     THEN 'ROLLBACK Successful'
                 ELSE 'Unexpected error'
                END AS result,
            ERROR_MESSAGE() AS details;
    END CATCH;

    SELECT * FROM ticket WHERE ticket_number = 'INC-105';
    SELECT * FROM ticket_sla WHERE ticket_id = @rollback_id;
    SELECT * FROM ticket_assignment WHERE ticket_id = @rollback_id;
END;