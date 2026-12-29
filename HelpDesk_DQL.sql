-- Task 1: Display All Tickets

SELECT * FROM ticket;

-- Task 2: Ticket Numbers with Alias
SELECT ticket_number AS ticket_no
FROM ticket
ORDER BY ticket_number ASC;

-- Task 3: Open Tickets
SELECT * FROM ticket
WHERE status = 'Open';


-- Task 4: Open High or Critical Tickets
SELECT * FROM ticket
WHERE status = 'Open'
  AND (priority = 'High' OR priority = 'Critical');


-- Task 5: Tickets Without Asset
SELECT * FROM ticket
WHERE asset_id IS NULL;

-- Task 6: Tickets Starting with INC
SELECT * FROM ticket
WHERE ticket_number LIKE 'INC%';

-- Task 7: Assets Ending with 02
SELECT * FROM asset
WHERE asset_tag LIKE '%02';

-- Task 8: Users with 'a' in Their Name
SELECT * FROM [user]
WHERE first_name LIKE '%a%';

-- Task 9: Active Unassigned Assets
-- Available is the status used in our schema.
SELECT * FROM asset
WHERE status = 'Available'
  AND assigned_to IS NULL;

-- Task 10: Breached SLA
SELECT sla_id, ticket_id,
       target_response_min,
       target_resolution_min
FROM ticket_sla
WHERE breached = 1;

-- Task 11: Top 2 Newest Tickets
SELECT TOP 2 *
FROM ticket
ORDER BY ticket_id DESC;

-- Task 12: Lowest SLA Response Target
SELECT TOP 1 *
FROM ticket_sla
WHERE target_response_min IS NOT NULL
ORDER BY target_response_min ASC;