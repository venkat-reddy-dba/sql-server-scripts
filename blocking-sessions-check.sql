-- =============================================
-- Script: Blocking Sessions Check
-- Author: Venkat Reddy Sorugolla
-- GitHub: github.com/venkat-reddy-dba
-- Description: Identify and analyze blocking
--              sessions in SQL Server
-- =============================================

-- Current blocking sessions
SELECT 
    r.session_id AS [Blocked Session ID],
    r.blocking_session_id AS [Blocking Session ID],
    r.wait_type AS [Wait Type],
    r.wait_time / 1000 AS [Wait Time (sec)],
    r.status AS [Status],
    s.login_name AS [Login],
    s.host_name AS [Host Name],
    s.program_name AS [Application],
    DB_NAME(r.database_id) AS [Database],
    SUBSTRING(st.text, (r.statement_start_offset/2)+1,
        ((CASE r.statement_end_offset
            WHEN -1 THEN DATALENGTH(st.text)
            ELSE r.statement_end_offset END
        - r.statement_start_offset)/2)+1) AS [Blocked Query],
    r.command AS [Command Type],
    r.cpu_time AS [CPU Time (ms)],
    r.total_elapsed_time / 1000 AS [Elapsed Time (sec)],
    r.reads AS [Reads],
    r.writes AS [Writes]
FROM sys.dm_exec_requests r
JOIN sys.dm_exec_sessions s ON r.session_id = s.session_id
CROSS APPLY sys.dm_exec_sql_text(r.sql_handle) st
WHERE r.blocking_session_id > 0
ORDER BY r.wait_time DESC;

-- Blocking chain (who is blocking who)
WITH BlockingChain AS (
    SELECT 
        session_id,
        blocking_session_id,
        wait_type,
        wait_time,
        CAST(session_id AS NVARCHAR(MAX)) AS [Chain]
    FROM sys.dm_exec_requests
    WHERE blocking_session_id = 0
        AND session_id IN (SELECT blocking_session_id FROM sys.dm_exec_requests WHERE blocking_session_id > 0)
    
    UNION ALL
    
    SELECT 
        r.session_id,
        r.blocking_session_id,
        r.wait_type,
        r.wait_time,
        bc.Chain + ' -> ' + CAST(r.session_id AS NVARCHAR(MAX))
    FROM sys.dm_exec_requests r
    JOIN BlockingChain bc ON r.blocking_session_id = bc.session_id
)
SELECT 
    session_id AS [Session ID],
    blocking_session_id AS [Blocked By],
    wait_type AS [Wait Type],
    wait_time / 1000 AS [Wait (sec)],
    [Chain] AS [Blocking Chain]
FROM BlockingChain
ORDER BY [Chain];

-- Kill blocking session (USE WITH CAUTION!)
-- KILL <blocking_session_id>;
