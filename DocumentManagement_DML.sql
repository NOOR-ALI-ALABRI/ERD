USE DocumentManagementDB;

-- Task 1: Insert Department, User, Group and Member

IF NOT EXISTS (SELECT 1 FROM role WHERE role_name = 'Viewer')
    INSERT INTO role (role_name) VALUES ('Viewer');

INSERT INTO department (department_name)
VALUES ('Legal');

INSERT INTO [user]
(role_id, department_id, first_name, last_name, email, password_hash)
VALUES (
           (SELECT role_id FROM role WHERE role_name = 'Viewer'),
           (SELECT department_id FROM department WHERE department_name = 'Legal'),
           'Sara', 'Ahmed', 'sara@example.com', 'test_hash'
       );

INSERT INTO user_group (group_name, department_id)
VALUES (
           'Legal Team',
           (SELECT department_id FROM department WHERE department_name = 'Legal')
       );

INSERT INTO group_member (group_id, user_id, group_role)
VALUES (
           (SELECT group_id FROM user_group WHERE group_name = 'Legal Team'),
           (SELECT user_id FROM [user] WHERE email = 'sara@example.com'),
           'Member'
       );

SELECT * FROM group_member;


-- Prepare Sample Data

INSERT INTO role (role_name)
SELECT v.name
FROM (VALUES ('Admin'), ('Manager'), ('Viewer')) v(name)
WHERE NOT EXISTS (
    SELECT 1 FROM role WHERE role_name = v.name
);

INSERT INTO department (department_name)
SELECT v.name
FROM (VALUES ('Finance'), ('IT')) v(name)
WHERE NOT EXISTS (
    SELECT 1 FROM department WHERE department_name = v.name
);

INSERT INTO [user]
(role_id, department_id, first_name, last_name, email, password_hash)
SELECT r.role_id, d.department_id, v.first_name,
       'Smith', v.email, 'test_hash'
FROM (VALUES
          ('Ana', 'ana@example.com', 'Admin', 'IT'),
          ('Ben', 'ben@example.com', 'Manager', 'Finance'),
          ('Cara', 'cara@example.com', 'Viewer', 'Finance')
     ) v(first_name, email, role_name, department_name)
         JOIN role r ON r.role_name = v.role_name
         JOIN department d ON d.department_name = v.department_name
WHERE NOT EXISTS (
    SELECT 1 FROM [user] WHERE email = v.email
);

SELECT * FROM [user];


-- Sample Groups

INSERT INTO user_group (group_name, department_id)
SELECT v.name, d.department_id
FROM (VALUES ('Finance'), ('Auditors')) v(name)
         CROSS JOIN department d
WHERE d.department_name = 'Finance';

INSERT INTO group_member (group_id, user_id, group_role)
VALUES
    (
        (SELECT group_id FROM user_group WHERE group_name = 'Finance'),
        (SELECT user_id FROM [user] WHERE email = 'ben@example.com'),
        'Lead'
    ),
    (
        (SELECT group_id FROM user_group WHERE group_name = 'Auditors'),
        (SELECT user_id FROM [user] WHERE email = 'cara@example.com'),
        'Member'
    );

-- Sample Root Folders

INSERT INTO folder
(department_id, parent_folder_id, created_by, folder_name, folder_path)
VALUES
    (
        (SELECT department_id FROM department WHERE department_name = 'Finance'),
        NULL,
        (SELECT user_id FROM [user] WHERE email = 'ben@example.com'),
        'Reports', '/Reports'
    ),
    (
        (SELECT department_id FROM department WHERE department_name = 'IT'),
        NULL,
        (SELECT user_id FROM [user] WHERE email = 'ana@example.com'),
        'Policies', '/Policies'
    );

-- Sample Child Folder

INSERT INTO folder
(department_id, parent_folder_id, created_by, folder_name, folder_path)
SELECT department_id, folder_id, created_by,
       '2026', '/Reports/2026'
FROM folder
WHERE folder_path = '/Reports';

SELECT * FROM folder;


-- Sample Documents

INSERT INTO document (folder_id, created_by, title, status)
SELECT folder_id, created_by, 'Annual Report', 'Active'
FROM folder WHERE folder_path = '/Reports/2026';

INSERT INTO document (folder_id, created_by, title, status)
SELECT folder_id, created_by, 'IT Policy', 'Active'
FROM folder WHERE folder_path = '/Policies';

-- Sample Versions

INSERT INTO document_version
(document_id, uploaded_by, version_number, file_name,
 file_path, file_type, file_size_bytes, checksum)
SELECT d.document_id, d.created_by, v.version_number,
       v.file_name, v.file_path, 'pdf', 10240, v.checksum
FROM (VALUES
          ('Annual Report', 1, 'report_v1.pdf', '/files/report/v1.pdf', 'abc'),
          ('Annual Report', 2, 'report_v2.pdf', '/files/report/v2.pdf', 'def'),
          ('IT Policy', 1, 'policy_v1.pdf', '/files/policy/v1.pdf', 'ghi')
     ) v(title, version_number, file_name, file_path, checksum)
         JOIN document d ON d.title = v.title;

-- Sample Shares

INSERT INTO document_share
(document_id, user_id, permission_level, shared_by)
VALUES
    (
        (SELECT document_id FROM document WHERE title = 'Annual Report'),
        (SELECT user_id FROM [user] WHERE email = 'cara@example.com'),
        'View',
        (SELECT user_id FROM [user] WHERE email = 'ben@example.com')
    ),
    (
        (SELECT document_id FROM document WHERE title = 'IT Policy'),
        (SELECT user_id FROM [user] WHERE email = 'ben@example.com'),
        'Edit',
        (SELECT user_id FROM [user] WHERE email = 'ana@example.com')
    );

-- Sample Lock

INSERT INTO document_lock (document_id, locked_by)
VALUES (
           (SELECT document_id FROM document WHERE title = 'IT Policy'),
           (SELECT user_id FROM [user] WHERE email = 'ben@example.com')
       );

SELECT * FROM document;



-- Task 2: Insert Root and Child Folders

INSERT INTO folder
(department_id, parent_folder_id, created_by, folder_name, folder_path)
VALUES (
           (SELECT department_id FROM department WHERE department_name = 'Legal'),
           NULL,
           (SELECT user_id FROM [user] WHERE email = 'sara@example.com'),
           'Legal', '/Legal'
       );

INSERT INTO folder
(department_id, parent_folder_id, created_by, folder_name, folder_path)
SELECT department_id, folder_id, created_by,
       'Contracts', '/Legal/Contracts'
FROM folder
WHERE folder_path = '/Legal';

SELECT * FROM folder;



-- Task 3: Insert Document

INSERT INTO document
(folder_id, created_by, title, description, status)
SELECT folder_id, created_by,
       'Legal Contract', 'Company contract', 'Draft'
FROM folder
WHERE folder_path = '/Legal/Contracts';

SELECT * FROM document
WHERE title = 'Legal Contract';


-- Task 4: Insert Document Versions

INSERT INTO document_version
(document_id, uploaded_by, version_number, file_name,
 file_path, file_type, file_size_bytes, checksum)
SELECT d.document_id, d.created_by, v.version_number,
       v.file_name, v.file_path, 'pdf', 10240, v.checksum
FROM document d
         CROSS JOIN (VALUES
                         (1, 'contract_v1.pdf', '/files/contract/v1.pdf', 'c1'),
                         (2, 'contract_v2.pdf', '/files/contract/v2.pdf', 'c2')
) v(version_number, file_name, file_path, checksum)
WHERE d.title = 'Legal Contract';

SELECT * FROM document_version
WHERE document_id = (
    SELECT document_id FROM document WHERE title = 'Legal Contract'
);

SELECT title, current_version_no
FROM document WHERE title = 'Legal Contract';



-- Task 5: Insert Document Shares

INSERT INTO document_share
(document_id, user_id, permission_level, shared_by)
SELECT d.document_id, u.user_id, v.permission, d.created_by
FROM document d
         CROSS JOIN (VALUES
                         ('ben@example.com', 'Edit'),
                         ('cara@example.com', 'View')
) v(email, permission)
         JOIN [user] u ON u.email = v.email
WHERE d.title = 'Legal Contract';

SELECT * FROM document_share
WHERE document_id = (
    SELECT document_id FROM document WHERE title = 'Legal Contract'
);


-- Task 6: Insert Document Lock

INSERT INTO document_lock
(document_id, locked_by, expires_at, reason)
SELECT document_id, created_by,
       DATEADD(DAY, 1, CURRENT_TIMESTAMP),
       'Document under review'
FROM document
WHERE title = 'Legal Contract';

SELECT * FROM document_lock;

-- Task 7: Folder Hierarchy

SELECT f.folder_id,
       f.folder_name,
       p.folder_name AS parent_folder,
       f.folder_path
FROM folder f
         LEFT JOIN folder p
                   ON f.parent_folder_id = p.folder_id
ORDER BY f.folder_path;


-- Task 8: Documents and Version Count

SELECT d.document_id,
       d.title,
       f.folder_name,
       COUNT(v.version_id) AS version_count
FROM document d
         JOIN folder f ON d.folder_id = f.folder_id
         LEFT JOIN document_version v ON d.document_id = v.document_id
GROUP BY d.document_id, d.title, f.folder_name
ORDER BY d.document_id;



-- Task 9: Latest Document Version

SELECT d.document_id, d.title,
       v.version_number, v.file_name
FROM document d
         JOIN document_version v
              ON d.document_id = v.document_id
WHERE v.version_number = (
    SELECT MAX(version_number)
    FROM document_version
    WHERE document_id = d.document_id
)
ORDER BY d.document_id;


-- Task 10: Shared Documents for a User

SELECT d.title, u.first_name, s.permission_level
FROM document_share s
         JOIN document d ON s.document_id = d.document_id
         JOIN [user] u ON s.user_id = u.user_id
WHERE u.email = 'cara@example.com'
  AND s.is_active = 1
  AND (s.expires_at IS NULL
    OR s.expires_at > CURRENT_TIMESTAMP)
ORDER BY d.title;


-- Task 11: Locked Documents and Lock Owner

SELECT d.title,
       CONCAT(u.first_name, ' ', u.last_name) AS locked_by,
       l.locked_at, l.expires_at, l.reason
FROM document_lock l
         JOIN document d ON l.document_id = d.document_id
         JOIN [user] u ON l.locked_by = u.user_id
WHERE l.expires_at IS NULL
   OR l.expires_at > CURRENT_TIMESTAMP
ORDER BY d.title;




-- Task 12A: Successful Transaction

BEGIN
    DECLARE @doc_id INT;

    BEGIN TRY
        BEGIN TRANSACTION;

        INSERT INTO document (folder_id, created_by, title)
        SELECT folder_id, created_by, 'Legal Agreement'
        FROM folder
        WHERE folder_path = '/Legal/Contracts';

        SET @doc_id = SCOPE_IDENTITY();

        INSERT INTO document_version
        (document_id, uploaded_by, version_number, file_name,
         file_path, file_type, file_size_bytes, checksum)
        SELECT document_id, created_by, 1, 'agreement.pdf',
               '/files/agreement.pdf', 'pdf', 10240, 'ag1'
        FROM document WHERE document_id = @doc_id;

        INSERT INTO document_share
        (document_id, user_id, permission_level, shared_by)
        SELECT document_id,
               (SELECT user_id FROM [user] WHERE email = 'cara@example.com'),
               'View', created_by
        FROM document WHERE document_id = @doc_id;

        COMMIT TRANSACTION;

        SELECT 'COMMIT Successful' AS result;

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        SELECT ERROR_MESSAGE() AS error;
    END CATCH;

    SELECT * FROM document WHERE document_id = @doc_id;
END;

-- Task 12B: Failed Transaction

BEGIN
    DECLARE @bad_id INT;

    BEGIN TRY
        BEGIN TRANSACTION;

        INSERT INTO document (folder_id, created_by, title)
        SELECT folder_id, created_by, 'Rollback Document'
        FROM folder
        WHERE folder_path = '/Legal/Contracts';

        SET @bad_id = SCOPE_IDENTITY();

        INSERT INTO document_version
        (document_id, uploaded_by, version_number, file_name,
         file_path, file_type, file_size_bytes, checksum)
        SELECT document_id, created_by, 1, 'test.pdf',
               '/files/test.pdf', 'pdf', 1024, 'test1'
        FROM document WHERE document_id = @bad_id;

        INSERT INTO document_share
        (document_id, user_id, permission_level, shared_by)
        SELECT document_id,
               (SELECT user_id FROM [user] WHERE email = 'cara@example.com'),
               'View', created_by
        FROM document WHERE document_id = @bad_id;

        -- Intentional duplicate version

        INSERT INTO document_version
        (document_id, uploaded_by, version_number, file_name,
         file_path, file_type, file_size_bytes, checksum)
        SELECT document_id, uploaded_by, version_number,
               file_name, file_path, file_type, file_size_bytes, checksum
        FROM document_version
        WHERE document_id = @bad_id;

        ROLLBACK TRANSACTION;
        SELECT 'FAIL: Duplicate accepted' AS result;

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        SELECT CASE WHEN ERROR_NUMBER() IN (2601, 2627)
                        THEN 'ROLLBACK Successful'
                    ELSE 'Unexpected error'
                   END AS result,
               ERROR_MESSAGE() AS details;
    END CATCH;

    SELECT * FROM document WHERE document_id = @bad_id;
    SELECT * FROM document_version WHERE document_id = @bad_id;
    SELECT * FROM document_share WHERE document_id = @bad_id;
END;


-- UPDATE Example

UPDATE document
SET description = 'Updated company contract'
WHERE title = 'Legal Contract';

SELECT @@ROWCOUNT AS updated_rows;

-- DELETE Example

INSERT INTO document_lock (document_id, locked_by, reason)
SELECT document_id, created_by, 'Temporary lock'
FROM document
WHERE title = 'Legal Agreement';

DELETE FROM document_lock
WHERE reason = 'Temporary lock'
  AND document_id = (
    SELECT document_id FROM document WHERE title = 'Legal Agreement'
);

SELECT @@ROWCOUNT AS deleted_rows;