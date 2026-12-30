
-- Task 1: Document and Folder

SELECT d.title AS document_title, f.folder_name
FROM document d
         INNER JOIN folder f ON d.folder_id = f.folder_id
ORDER BY d.title;

-- Task 2: Document, Folder and Department
SELECT d.title AS document_title, f.folder_name,
       dp.department_name
FROM document d
         INNER JOIN folder f ON d.folder_id = f.folder_id
         INNER JOIN department dp ON f.department_id = dp.department_id
ORDER BY d.title;

-- Task 3: All Folders with Documents
SELECT f.folder_name, d.title AS document_title
FROM folder f
         LEFT JOIN document d ON f.folder_id = d.folder_id
ORDER BY f.folder_name, d.title;


-- Task 4: Folders Without Documents
SELECT f.folder_name
FROM folder f
         LEFT JOIN document d ON f.folder_id = d.folder_id
WHERE d.document_id IS NULL
ORDER BY f.folder_name;

-- Task 5: Users and Share Permissions
SELECT u.email, s.permission_level
FROM document_share s
         RIGHT JOIN [user] u ON s.user_id = u.user_id
ORDER BY u.email, s.permission_level;


-- Task 6: All Folders and Documents
SELECT f.folder_name, d.title AS document_title
FROM folder f
         FULL OUTER JOIN document d ON f.folder_id = d.folder_id
ORDER BY f.folder_name, d.title;

-- Task 7: Role and Department Combinations
SELECT r.role_name, d.department_name
FROM role r
         CROSS JOIN department d
ORDER BY r.role_name, d.department_name;

-- Task 8: Child and Parent Folders
SELECT f.folder_name AS child_folder,
       p.folder_name AS parent_folder
FROM folder f
         INNER JOIN folder p ON f.parent_folder_id = p.folder_id
ORDER BY f.folder_name;

-- Task 9: Group Members and Roles
SELECT g.group_name, u.email AS member_email,
       gm.group_role
FROM group_member gm
         INNER JOIN user_group g ON gm.group_id = g.group_id
         INNER JOIN [user] u ON gm.user_id = u.user_id
ORDER BY g.group_name, u.email;

-- Task 10: Document Version History
SELECT d.title AS document_title, v.version_number,
       u.email AS uploader_email, dp.department_name
FROM document_version v
         INNER JOIN document d ON v.document_id = d.document_id
         INNER JOIN [user] u ON v.uploaded_by = u.user_id
         INNER JOIN department dp ON u.department_id = dp.department_id
ORDER BY d.title, v.version_number;

-- Task 11: Documents, Shares and Locks
SELECT d.title AS document_title,
       su.email AS share_recipient_email,
       lu.email AS lock_holder_email
FROM document d
         LEFT JOIN document_share s ON d.document_id = s.document_id
         LEFT JOIN [user] su ON s.user_id = su.user_id
         LEFT JOIN document_lock l ON d.document_id = l.document_id
         LEFT JOIN [user] lu ON l.locked_by = lu.user_id
ORDER BY d.title, su.email, lu.email;

-- Task 12: Documents with Active Shares
SELECT d.title AS document_title,
       u.email AS recipient_email, s.permission_level
FROM document d
         LEFT JOIN document_share s
                   ON d.document_id = s.document_id AND s.is_active = 1
         LEFT JOIN [user] u ON s.user_id = u.user_id
ORDER BY d.title, u.email;




