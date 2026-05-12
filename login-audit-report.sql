-- =============================================
-- Script: Login Audit Report
-- Author: Venkat Reddy Sorugolla
-- GitHub: github.com/venkat-reddy-dba
-- Description: Audit SQL Server logins,
--              failed attempts and access patterns
-- =============================================

-- All server logins with details
SELECT 
    name AS [Login Name],
    type_desc AS [Login Type],
    create_date AS [Created Date],
    modify_date AS [Last Modified],
    is_disabled AS [Disabled],
    is_policy_checked AS [Password Policy Enforced],
    is_expiration_checked AS [Password Expiry Enforced],
    LOGINPROPERTY(name, 'BadPasswordCount') AS [Failed Login Attempts],
    LOGINPROPERTY(name, 'BadPasswordTime') AS [Last Failed Login],
    LOGINPROPERTY(name, 'LastSuccessfulLogonTime') AS [Last Successful Login],
    LOGINPROPERTY(name, 'IsLocked') AS [Is Locked],
    LOGINPROPERTY(name, 'IsExpired') AS [Password Expired],
    default_database_name AS [Default Database]
FROM sys.server_principals
WHERE type IN ('S', 'U', 'G')
ORDER BY name;

-- Failed login attempts from SQL Error Log
EXEC xp_readerrorlog 0, 1, 'Login failed';

-- Currently connected sessions
SELECT 
    s.session_id AS [Session ID],
    s.login_name AS [Login],
    s.host_name AS [Host Name],
    s.program_name AS [Application],
    s.login_time AS [Login Time],
    s.last_request_start_time AS [Last Activity],
    s.status AS [Status],
    DB_NAME(s.database_id) AS [Current Database],
    s.cpu_time AS [CPU Time (ms)],
    s.memory_usage * 8 AS [Memory (KB)],
    s.reads AS [Reads],
    s.writes AS [Writes],
    c.client_net_address AS [Client IP Address],
    c.local_net_address AS [Server IP Address],
    c.local_tcp_port AS [Port]
FROM sys.dm_exec_sessions s
LEFT JOIN sys.dm_exec_connections c ON s.session_id = c.session_id
WHERE s.session_id > 50
ORDER BY s.login_time DESC;
