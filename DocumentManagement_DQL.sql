-- Task 1: Display All Users

SELECT * FROM [user];

-- Task 2: Folder Names with Alias
SELECT folder_name AS folder_name
FROM folder
ORDER BY folder_name ASC;


-- Task 3: Root Folders
SELECT * FROM folder
WHERE parent_folder_id IS NULL;

-- Task 4: Folders in Department 1
SELECT * FROM folder
WHERE department_id = 1;

-- Task 5: Documents Created by User 2
SELECT * FROM document
WHERE created_by = 2
ORDER BY title ASC;

-- Task 6: Documents with Versions
SELECT * FROM document
WHERE current_version_no > 0;

-- Task 7: Documents Starting with A
SELECT * FROM document
WHERE title LIKE 'A%';

-- Task 8: Documents Containing 'o'
SELECT * FROM document
WHERE title LIKE '%o%';


-- Task 9: Users Ending with 'n'
SELECT * FROM [user]
WHERE first_name LIKE '%n';


-- Task 10: Shares with View Permission
SELECT * FROM document_share
WHERE permission_level = 'View'
ORDER BY document_id ASC;

-- Task 11: Top 2 Documents by Version
SELECT TOP 2 *
FROM document
ORDER BY current_version_no DESC;


-- Task 12: Latest Version of Document 200
SELECT TOP 1 *
FROM document_version
WHERE document_id = 200
ORDER BY version_number DESC;