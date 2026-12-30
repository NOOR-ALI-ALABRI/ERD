-- Task 1: Documents with Folder, Parent Folder and Department
SELECT d.title, f.folder_name,
       p.folder_name AS parent_folder,
       dp.department_name
FROM document d
         INNER JOIN folder f ON d.folder_id = f.folder_id
         LEFT JOIN folder p ON f.parent_folder_id = p.folder_id
         INNER JOIN department dp ON f.department_id = dp.department_id
ORDER BY d.title;


-- Task 2: Shares Across Departments
SELECT d.title, u.email,
       u.department_id AS user_department,
       f.department_id AS folder_department
FROM document_share ds
         INNER JOIN document d ON ds.document_id = d.document_id
         INNER JOIN [user] u ON ds.user_id = u.user_id
         INNER JOIN folder f ON d.folder_id = f.folder_id
WHERE u.department_id <> f.department_id
ORDER BY d.title, u.email;


-- Task 3: Documents Without Matching Current Version
SELECT d.title, d.current_version_no
FROM document d
         LEFT JOIN document_version v
                   ON d.document_id = v.document_id
                       AND d.current_version_no = v.version_number
WHERE v.version_id IS NULL
ORDER BY d.title;

-- Task 4: Group Members Without Active Shares
SELECT u.email, gm.group_id
FROM group_member gm
         INNER JOIN [user] u ON gm.user_id = u.user_id
         LEFT JOIN document_share ds
                   ON gm.user_id = ds.user_id
                       AND ds.is_active = 1
WHERE ds.share_id IS NULL
ORDER BY u.email;

-- Task 5: Tickets Across Departments
SELECT t.ticket_number,
       u.department_id AS requester_department,
       tm.department_id AS team_department
FROM ticket t
         INNER JOIN [user] u ON t.requester_id = u.user_id
         INNER JOIN team tm ON t.team_id = tm.team_id
WHERE u.department_id <> tm.department_id
ORDER BY t.ticket_number;


-- Task 6: Technicians Without Comments
SELECT t.ticket_number, u.email AS technician_email
FROM ticket_assignment ta
         INNER JOIN ticket t ON ta.ticket_id = t.ticket_id
         INNER JOIN [user] u ON ta.technician_id = u.user_id
         LEFT JOIN ticket_comment c
                   ON ta.ticket_id = c.ticket_id
                       AND ta.technician_id = c.user_id
WHERE c.comment_id IS NULL
ORDER BY t.ticket_number, u.email;

-- Task 7: Technicians Working on the Same Ticket
SELECT a1.ticket_id,
       u1.email AS technician1,
       u2.email AS technician2
FROM ticket_assignment a1
         INNER JOIN ticket_assignment a2
                    ON a1.ticket_id = a2.ticket_id
                        AND a1.technician_id < a2.technician_id
         INNER JOIN [user] u1 ON a1.technician_id = u1.user_id
         INNER JOIN [user] u2 ON a2.technician_id = u2.user_id
ORDER BY a1.ticket_id, u1.email, u2.email;


-- Task 8: Teams Without Open Tickets
SELECT tm.team_name
FROM team tm
         LEFT JOIN ticket t
                   ON tm.team_id = t.team_id
                       AND t.status = 'Open'
WHERE t.ticket_id IS NULL
ORDER BY tm.team_name;

-- Task 9: Parent Categories and Tickets
SELECT p.category_name AS parent_category,
       c.category_name AS child_category,
       t.ticket_number
FROM ticket_category p
         INNER JOIN ticket_category c
                    ON p.category_id = c.parent_category_id
         INNER JOIN ticket t ON c.category_id = t.category_id
WHERE p.parent_category_id IS NULL
ORDER BY p.category_name, t.ticket_number;

-- Task 10: Tickets Sharing the Same Tag
SELECT t1.ticket_number AS ticket1,
       t2.ticket_number AS ticket2,
       tt1.tag_id
FROM ticket_tag tt1
         INNER JOIN ticket_tag tt2
                    ON tt1.tag_id = tt2.tag_id
                        AND tt1.ticket_id < tt2.ticket_id
         INNER JOIN ticket t1 ON tt1.ticket_id = t1.ticket_id
         INNER JOIN ticket t2 ON tt2.ticket_id = t2.ticket_id
ORDER BY t1.ticket_number, t2.ticket_number;

-- Task 11: Tickets Without Internal Messages
SELECT t.ticket_number
FROM ticket t
         LEFT JOIN ticket_message m
                   ON t.ticket_id = m.ticket_id
                       AND m.is_internal = 1
WHERE m.message_id IS NULL
ORDER BY t.ticket_number;


-- Task 12: Attachments Uploaded by Non-Assigned Agents
SELECT t.ticket_number, a.file_name,
       u.email AS uploader_email
FROM ticket_attachment a
         INNER JOIN ticket_message m ON a.message_id = m.message_id
         INNER JOIN ticket t ON m.ticket_id = t.ticket_id
         INNER JOIN [user] u ON a.uploaded_by = u.user_id
         LEFT JOIN ticket_assignment ta
                   ON t.ticket_id = ta.ticket_id
                       AND a.uploaded_by = ta.agent_id
WHERE ta.assignment_id IS NULL
ORDER BY t.ticket_number, a.file_name;

