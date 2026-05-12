-- =============================================
-- Script: User Permissions Audit
-- Author: Venkat Reddy Sorugolla
-- GitHub: github.com/venkat-reddy-dba
-- Description: Comprehensive audit of user
--              permissions and access rights
-- =============================================

-- All database users and their roles
SELECT 
    dp.name AS [User Name],
    dp.type_desc AS [User Type],
    dp.create_date AS [Created Date],
    dp.modify_date AS [Last Modified],
    ISNULL(dp2.name, 'No Role') AS [Database Role],
    dp.default_schema_name AS [Default Schema],
    CASE dp.authentication_type_desc
        WHEN 'WINDOWS' THEN 'Windows Auth'
        WHEN 'SQL' THEN 'SQL Auth'
        ELSE dp.authentication_type_desc
    END AS [Auth Type]
FROM sys.database_principals dp
LEFT JOIN sys.database_role_members drm ON dp.principal_id = drm.member_principal_id
LEFT JOIN sys.database_principals dp2 ON drm.role_principal_id = dp2.principal_id
WHERE dp.type NOT IN ('R', 'A')  -- Exclude roles
    AND dp.name NOT IN ('sys', 'INFORMATION_SCHEMA', 'guest')
ORDER BY dp.name, dp2.name;

-- Object-level permissions per user
SELECT 
    dp.name AS [User Name],
    o.name AS [Object Name],
    o.type_desc AS [Object Type],
    p.permission_name AS [Permission],
    p.state_desc AS [State]
FROM sys.database_permissions p
JOIN sys.database_principals dp ON p.grantee_principal_id = dp.principal_id
LEFT JOIN sys.objects o ON p.major_id = o.object_id
WHERE dp.type NOT IN ('R', 'A')
    AND dp.name NOT IN ('sys', 'INFORMATION_SCHEMA', 'guest', 'public')
ORDER BY dp.name, o.name, p.permission_name;

-- Server-level logins and permissions
SELECT 
    sp.name AS [Login Name],
    sp.type_desc AS [Login Type],
    sp.create_date AS [Created],
    sp.is_disabled AS [Is Disabled],
    sp.is_policy_checked AS [Password Policy],
    sp.is_expiration_checked AS [Password Expiry],
    CASE WHEN ssp.name IS NOT NULL THEN 'YES' ELSE 'NO' END AS [Sysadmin],
    sp.default_database_name AS [Default Database]
FROM sys.server_principals sp
LEFT JOIN sys.server_role_members srm ON sp.principal_id = srm.member_principal_id
LEFT JOIN sys.server_principals ssp ON srm.role_principal_id = ssp.principal_id 
    AND ssp.name = 'sysadmin'
WHERE sp.type IN ('S', 'U', 'G')  -- SQL, Windows User, Windows Group
ORDER BY sp.name;
