-- =============================================
-- Script: Long Running Queries
-- Author: Venkat Reddy Sorugolla
-- GitHub: github.com/venkat-reddy-dba
-- Description: Find and analyze long running
--              queries in SQL Server
-- =============================================

-- Currently running queries over 30 seconds
SELECT 
    r.session_id AS [Session ID],
    r.status AS [Status],
    r.command AS [Command],
    r.total_elapsed_time / 1000 AS [Elapsed Time (sec)],
    r.cpu_time AS [CPU Time (ms)],
    r.reads AS [Reads],
    r.writes AS [Writes],
    r.logical_reads AS [Logical Reads],
    r.blocking_session_id AS [Blocked By],
    r.wait_type AS [Wait Type],
    r.wait_time / 1000 AS [Wait Time (sec)],
    DB_NAME(r.database_id) AS [Database],
    s.login_name AS [Login],
    s.host_name AS [Host],
    s.program_name AS [Application],
    SUBSTRING(st.text, (r.statement_start_offset/2)+1,
        ((CASE r.statement_end_offset
            WHEN -1 THEN DATALENGTH(st.text)
            ELSE r.statement_end_offset END
        - r.statement_start_offset)/2)+1) AS [Current Query],
    qp.query_plan AS [Execution Plan]
FROM sys.dm_exec_requests r
JOIN sys.dm_exec_sessions s ON r.session_id = s.session_id
CROSS APPLY sys.dm_exec_sql_text(r.sql_handle) st
CROSS APPLY sys.dm_exec_query_plan(r.plan_handle) qp
WHERE r.total_elapsed_time > 30000  -- Queries running longer than 30 seconds
    AND r.session_id > 50           -- Exclude system sessions
ORDER BY r.total_elapsed_time DESC;

-- Historical long running queries from query store
-- (Requires Query Store to be enabled)
SELECT TOP 20
    qt.query_sql_text AS [Query Text],
    rs.avg_duration / 1000 AS [Avg Duration (ms)],
    rs.max_duration / 1000 AS [Max Duration (ms)],
    rs.avg_cpu_time / 1000 AS [Avg CPU (ms)],
    rs.count_executions AS [Execution Count],
    rs.last_execution_time AS [Last Executed],
    p.query_id AS [Query ID]
FROM sys.query_store_query q
JOIN sys.query_store_query_text qt ON q.query_text_id = qt.query_text_id
JOIN sys.query_store_plan p ON q.query_id = p.query_id
JOIN sys.query_store_runtime_stats rs ON p.plan_id = rs.plan_id
ORDER BY rs.avg_duration DESC;
