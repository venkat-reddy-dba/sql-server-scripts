-- =============================================
-- Script: Query Execution Statistics
-- Author: Venkat Reddy Sorugolla
-- GitHub: github.com/venkat-reddy-dba
-- Description: Detailed query execution stats
--              for performance analysis
-- =============================================

SELECT 
    qs.execution_count AS [Execution Count],
    qs.total_worker_time / 1000 AS [Total CPU (ms)],
    qs.total_worker_time / qs.execution_count / 1000 AS [Avg CPU (ms)],
    qs.total_elapsed_time / 1000 AS [Total Duration (ms)],
    qs.total_elapsed_time / qs.execution_count / 1000 AS [Avg Duration (ms)],
    qs.total_logical_reads AS [Total Logical Reads],
    qs.total_logical_reads / qs.execution_count AS [Avg Logical Reads],
    qs.total_logical_writes AS [Total Logical Writes],
    qs.total_physical_reads AS [Total Physical Reads],
    qs.plan_generation_num AS [Plan Recompilations],
    qs.last_execution_time AS [Last Execution],
    qs.creation_time AS [Plan Created],
    DB_NAME(qt.dbid) AS [Database],
    OBJECT_NAME(qt.objectid, qt.dbid) AS [Object Name],
    SUBSTRING(qt.text, (qs.statement_start_offset/2)+1,
        ((CASE qs.statement_end_offset
            WHEN -1 THEN DATALENGTH(qt.text)
            ELSE qs.statement_end_offset END
        - qs.statement_start_offset)/2)+1) AS [Query Text]
FROM sys.dm_exec_query_stats qs
CROSS APPLY sys.dm_exec_sql_text(qs.sql_handle) qt
WHERE qt.dbid = DB_ID()  -- Current database only
ORDER BY [Avg CPU (ms)] DESC;
