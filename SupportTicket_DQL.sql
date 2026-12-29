-- Task 1: Display All Tickets

SELECT * FROM ticket;

-- Task 2: Company Names with Alias
SELECT company_name AS company_name
FROM customer_profile
ORDER BY company_name ASC;

-- Task 3: Open Tickets
SELECT * FROM ticket
WHERE status = 'Open';

-- Task 4: Email or Chat Tickets
SELECT * FROM ticket
WHERE channel = 'Email'
   OR channel = 'Chat';

-- Task 5: Top-Level Categories
SELECT * FROM ticket_category
WHERE parent_category_id IS NULL;

-- Task 6: Messages of Ticket 100
SELECT * FROM ticket_message
WHERE ticket_id = 100
ORDER BY created_at ASC;


-- Task 7: Internal Messages
SELECT * FROM ticket_message
WHERE is_internal = 1;

-- Task 8: Categories Starting with L
SELECT * FROM ticket_category
WHERE category_name LIKE 'L%';

-- Task 9: Companies Containing 'e'
SELECT * FROM customer_profile
WHERE company_name LIKE '%e%';

-- Task 10: PNG Attachments
SELECT * FROM ticket_attachment
WHERE file_name LIKE '%.png';


-- Task 11: Top 2 Tickets by Ticket Number
SELECT TOP 2 *
FROM ticket
ORDER BY ticket_number DESC;

-- Task 12: Top 3 Users by Name
SELECT TOP 3 *
FROM [user]
ORDER BY first_name ASC;


