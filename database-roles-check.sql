-- =============================================
-- Script: Database Roles Check
-- Author: Venkat Reddy Sorugolla
-- GitHub: github.com/venkat-reddy-dba
-- Description: Check database roles and
--              role memberships
-- =============================================

-- All database roles and their members
SELECT 
    r.name AS [Role Name],
    r.type_desc AS [Role Type],
    m.name AS [Member Name],
    m.type_desc AS [Member Type],
    m.create_date AS [Member Since],
    m.is_disabled AS [Is Disabled]
FROM sys.database_role_members drm
JOIN sys.database_principals r ON drm.role_principal_id = r.principal_id
JOIN sys.database_principals m ON drm.member_principal_id = m.principal_id
ORDER BY r.name, m.name;

-- Users with dangerous roles (db_owner, sysadmin)
SELECT 
    'DATABASE LEVEL' AS [Level],
    DB_NAME() AS [Database],
    r.name AS [Role],
    m.name AS [Member],
    m.type_desc AS [Member Type]
FROM sys.database_role_members drm
JOIN sys.database_principals r ON drm.role_principal_id = r.principal_id
JOIN sys.database_principals m ON drm.member_principal_id = m.principal_id
WHERE r.name IN ('db_owner', 'db_securityadmin', 'db_ddladmin')

UNION ALL

SELECT 
    'SERVER LEVEL' AS [Level],
    'ALL DATABASES' AS [Database],
    r.name AS [Role],
    m.name AS [Member],
    m.type_desc AS [Member Type]
FROM sys.server_role_members srm
JOIN sys.server_principals r ON srm.role_principal_id = r.principal_id
JOIN sys.server_principals m ON srm.member_principal_id = m.principal_id
WHERE r.name IN ('sysadmin', 'serveradmin', 'securityadmin')
ORDER BY [Level], [Role], [Member];

-- Effective permissions for a specific user
-- Replace 'username' with actual username
-- EXECUTE AS USER = 'username';
-- SELECT * FROM fn_my_permissions(NULL, 'DATABASE');
-- REVERT;
