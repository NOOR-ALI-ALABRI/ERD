

USE SupportTicketDB;

-- Task 1: Insert Customer and Customer Profile

IF NOT EXISTS (SELECT 1 FROM role WHERE role_name = 'Customer')
    INSERT INTO role (role_name) VALUES ('Customer');

INSERT INTO [user]
(role_id, first_name, last_name, email, password_hash)
VALUES (
           (SELECT role_id FROM role WHERE role_name = 'Customer'),
           'Maya', 'Ali', 'maya@example.com', 'test_hash'
       );

INSERT INTO customer_profile
(user_id, company_name, country)
VALUES (
           (SELECT user_id FROM [user] WHERE email = 'maya@example.com'),
           'Al Noor', 'Oman'
       );

SELECT * FROM customer_profile;

-- Task 2: Insert Parent and Child Categories

INSERT INTO ticket_category (category_name)
VALUES ('Accounts');

INSERT INTO ticket_category
(category_name, parent_category_id)
VALUES (
           'Login',
           (SELECT category_id FROM ticket_category
            WHERE category_name = 'Accounts')
       );

SELECT * FROM ticket_category;

-- Task 3: Insert Ticket

INSERT INTO ticket
(ticket_number, requester_id, category_id,
 subject, description, priority, status)
VALUES (
           'T-102',
           (SELECT user_id FROM [user] WHERE email = 'maya@example.com'),
           (SELECT category_id FROM ticket_category WHERE category_name = 'Login'),
           'Login issue',
           'Cannot access account',
           'High',
           'Open'
       );

SELECT * FROM ticket;

-- Task 4: Insert Ticket Assignments

IF NOT EXISTS (SELECT 1 FROM role WHERE role_name = 'Agent')
    INSERT INTO role (role_name) VALUES ('Agent');

INSERT INTO [user]
(role_id, first_name, last_name, email, password_hash)
SELECT r.role_id, v.first_name, 'Smith', v.email, 'test_hash'
FROM (VALUES
          ('Ana', 'ana@example.com'),
          ('Ben', 'ben@example.com')
     ) v(first_name, email)
         JOIN role r ON r.role_name = 'Agent'
WHERE NOT EXISTS (
    SELECT 1 FROM [user] WHERE email = v.email
);

INSERT INTO ticket_assignment
(ticket_id, agent_id, assigned_by, responsibility)
SELECT
    t.ticket_id, u.user_id,
    (SELECT user_id FROM [user] WHERE email = 'ana@example.com'),
    v.responsibility
FROM (VALUES
          ('ana@example.com', 'Owner'),
          ('ben@example.com', 'Helper')
     ) v(email, responsibility)
         JOIN [user] u ON u.email = v.email
         CROSS JOIN ticket t
WHERE t.ticket_number = 'T-102';

SELECT * FROM ticket_assignment;


-- Task 5: Insert Tag and Ticket Tags

INSERT INTO ticket
(ticket_number, requester_id, category_id, subject, description)
SELECT 'T-100', requester_id, category_id,
       'Account issue', 'Account needs review'
FROM ticket
WHERE ticket_number = 'T-102';

INSERT INTO tag (tag_name)
VALUES ('follow-up');

INSERT INTO ticket_tag (ticket_id, tag_id, tagged_by)
SELECT ticket_id,
       (SELECT tag_id FROM tag WHERE tag_name = 'follow-up'),
       (SELECT user_id FROM [user] WHERE email = 'ana@example.com')
FROM ticket
WHERE ticket_number IN ('T-100', 'T-102');

SELECT * FROM ticket_tag;

-- Task 6: Insert Ticket Messages

INSERT INTO ticket_message
(ticket_id, author_id, message_body, is_internal)
VALUES
    (
        (SELECT ticket_id FROM ticket WHERE ticket_number = 'T-102'),
        (SELECT user_id FROM [user] WHERE email = 'maya@example.com'),
        'I cannot log in',
        0
    ),
    (
        (SELECT ticket_id FROM ticket WHERE ticket_number = 'T-102'),
        (SELECT user_id FROM [user] WHERE email = 'ana@example.com'),
        'Checking account access',
        1
    );

SELECT * FROM ticket_message;


-- Task 7: Insert Ticket Attachment

INSERT INTO ticket_attachment
(message_id, uploaded_by, file_name,
 file_path, file_type, file_size_bytes)
SELECT
    m.message_id,
    m.author_id,
    'screenshot.png',
    '/files/screenshot.png',
    'png',
    20480
FROM ticket_message m
         JOIN ticket t ON m.ticket_id = t.ticket_id
WHERE t.ticket_number = 'T-102'
  AND m.message_body = 'I cannot log in';

SELECT * FROM ticket_attachment;

-- Task 8: Tickets with Agent Count

SELECT
    t.ticket_number,
    t.subject,
    u.email AS requester_email,
    c.category_name,
    COUNT(a.assignment_id) AS agent_count
FROM ticket t
         JOIN [user] u ON t.requester_id = u.user_id
         JOIN ticket_category c ON t.category_id = c.category_id
         LEFT JOIN ticket_assignment a ON t.ticket_id = a.ticket_id
GROUP BY t.ticket_number, t.subject, u.email, c.category_name;

-- Task 9: Tickets with Tag Count

SELECT
    t.ticket_number,
    t.subject,
    COUNT(tt.tag_id) AS tag_count
FROM ticket t
         LEFT JOIN ticket_tag tt
                   ON t.ticket_id = tt.ticket_id
GROUP BY t.ticket_number, t.subject;

-- Task 10: Display Ticket Messages

SELECT
    m.message_id,
    u.email,
    m.message_body,
    m.is_internal,
    m.created_at
FROM ticket_message m
         JOIN ticket t ON m.ticket_id = t.ticket_id
         JOIN [user] u ON m.author_id = u.user_id
WHERE t.ticket_number = 'T-102'
ORDER BY m.created_at, m.message_id;


-- Task 11: Update Closed Tickets

UPDATE ticket
SET closed_at = CURRENT_TIMESTAMP
WHERE status = 'Closed'
  AND closed_at IS NULL;

SELECT @@ROWCOUNT AS updated_rows;



-- Task 12: Successful Transaction (COMMIT)

BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO ticket
    (ticket_number, requester_id, category_id, subject, description)
    SELECT 'T-103', requester_id, category_id,
           'New request', 'Transaction test'
    FROM ticket
    WHERE ticket_number = 'T-102';

    DECLARE @new_id INT = SCOPE_IDENTITY();

    INSERT INTO ticket_assignment
    (ticket_id, agent_id, assigned_by, responsibility)
    SELECT @new_id, user_id, user_id, 'Owner'
    FROM [user]
    WHERE email = 'ana@example.com';

    INSERT INTO ticket_tag (ticket_id, tag_id, tagged_by)
    VALUES (
               @new_id,
               (SELECT tag_id FROM tag WHERE tag_name = 'follow-up'),
               (SELECT user_id FROM [user] WHERE email = 'ana@example.com')
           );

    COMMIT TRANSACTION;

    SELECT 'COMMIT Successful' AS result;

END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;
    THROW;
END CATCH;


-- Failed Transaction (ROLLBACK)

DECLARE @bad_id INT;

BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO ticket
    (ticket_number, requester_id, category_id, subject, description)
    SELECT 'T-104', requester_id, category_id,
           'Rollback test', 'Testing duplicate tag'
    FROM ticket
    WHERE ticket_number = 'T-102';

    SET @bad_id = SCOPE_IDENTITY();

    INSERT INTO ticket_assignment
    (ticket_id, agent_id, assigned_by, responsibility)
    SELECT @bad_id, user_id, user_id, 'Owner'
    FROM [user]
    WHERE email = 'ana@example.com';

    INSERT INTO ticket_tag (ticket_id, tag_id, tagged_by)
    VALUES (
               @bad_id,
               (SELECT tag_id FROM tag WHERE tag_name = 'follow-up'),
               (SELECT user_id FROM [user] WHERE email = 'ana@example.com')
           );

    INSERT INTO ticket_tag (ticket_id, tag_id, tagged_by)
    SELECT ticket_id, tag_id, tagged_by
    FROM ticket_tag
    WHERE ticket_id = @bad_id;

    ROLLBACK TRANSACTION;
    SELECT 'FAIL: Duplicate accepted' AS result;

END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    SELECT CASE
               WHEN ERROR_NUMBER() IN (2601, 2627)
                   THEN 'ROLLBACK Successful'
               ELSE 'Unexpected error'
               END AS result;
END CATCH;

SELECT * FROM ticket WHERE ticket_number = 'T-104';
SELECT * FROM ticket_assignment WHERE ticket_id = @bad_id;
SELECT * FROM ticket_tag WHERE ticket_id = @bad_id;

