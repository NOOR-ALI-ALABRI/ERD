-- 1 
SELECT COUNT(*) AS ticket_count
FROM ticket;

-- 2
SELECT COUNT(*) AS ticket_count
FROM ticket
WHERE status = 'Open';

-- 3
SELECT COUNT(DISTINCT requester_id) AS requester_count
FROM ticket;

-- 4
SELECT team_id, COUNT(*) AS ticket_count
FROM ticket
GROUP BY team_id
ORDER BY ticket_count, team_id;

-- 5
SELECT MIN(target_response_min) AS min_response,
       MAX(target_response_min) AS max_response
FROM ticket_sla;

-- 6
SELECT ticket_id, COUNT(*) AS assignment_count
FROM ticket_assignment
GROUP BY ticket_id
HAVING COUNT(*) > 1
ORDER BY ticket_id;

-- 7
SELECT team_id, COUNT(*) AS ticket_count
FROM ticket
WHERE priority IN ('High', 'Critical')
GROUP BY team_id
ORDER BY team_id;

-- 8
SELECT team_id, COUNT(*) AS ticket_count
FROM ticket
GROUP BY team_id
HAVING COUNT(*) > 1
ORDER BY team_id;

-- 9
SELECT team_id, COUNT(*) AS ticket_count
FROM ticket
GROUP BY team_id
ORDER BY ticket_count DESC, team_id;

-- 10a: WHERE
SELECT t.team_id, tk.ticket_id
FROM team t
         LEFT JOIN ticket tk
                   ON t.team_id = tk.team_id
WHERE tk.status = 'Open'
ORDER BY t.team_id, tk.ticket_id;

-- 10b: ON
SELECT t.team_id, tk.ticket_id
FROM team t
         LEFT JOIN ticket tk
                   ON t.team_id = tk.team_id
                       AND tk.status = 'Open'
ORDER BY t.team_id, tk.ticket_id;

-- 11
SELECT TOP 2 team_id, COUNT(*) AS ticket_count
FROM ticket
GROUP BY team_id
ORDER BY ticket_count DESC, team_id;

-- 12
SELECT t.team_id, COUNT(*) AS ticket_count
FROM ticket t
GROUP BY t.team_id
HAVING COUNT(*) > 1
ORDER BY t.team_id;