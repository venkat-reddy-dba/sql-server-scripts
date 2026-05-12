-- =============================================
-- Script: Top Expensive Queries
-- Author: Venkat Reddy Sorugolla
-- GitHub: github.com/venkat-reddy-dba
-- Description: Finds top 10 most expensive
--              queries by CPU, I/O and memory
-- =============================================

-- Top 10 Queries by CPU Usage
SELECT TOP 10
    'CPU' AS [Sort By],
    qs.total_worker_time / qs.execution_count AS [Avg CPU Time (ms)],
    qs.total_worker_time AS [Total CPU Time (ms)],
    qs.execution_count AS [Execution Count],
    qs.total_elapsed_time / qs.execution_count AS [Avg Elapsed Time (ms)],
    qs.creation_time AS [Plan Created],
    SUBSTRING(qt.text, (qs.statement_start_offset/2)+1,
        ((CASE qs.statement_end_offset
            WHEN -1 THEN DATALENGTH(qt.text)
            ELSE qs.statement_end_offset END
        - qs.statement_start_offset)/2)+1) AS [Query Text],
    DB_NAME(qt.dbid) AS [Database Name],
    qp.query_plan AS [Query Plan]
FROM sys.dm_exec_query_stats qs
CROSS APPLY sys.dm_exec_sql_text(qs.sql_handle) qt
CROSS APPLY sys.dm_exec_query_plan(qs.plan_handle) qp
ORDER BY [Avg CPU Time (ms)] DESC;

-- Top 10 Queries by Logical Reads (I/O)
SELECT TOP 10
    'IO' AS [Sort By],
    qs.total_logical_reads / qs.execution_count AS [Avg Logical Reads],
    qs.total_logical_reads AS [Total Logical Reads],
    qs.execution_count AS [Execution Count],
    SUBSTRING(qt.text, (qs.statement_start_offset/2)+1,
        ((CASE qs.statement_end_offset
            WHEN -1 THEN DATALENGTH(qt.text)
            ELSE qs.statement_end_offset END
        - qs.statement_start_offset)/2)+1) AS [Query Text],
    DB_NAME(qt.dbid) AS [Database Name]
FROM sys.dm_exec_query_stats qs
CROSS APPLY sys.dm_exec_sql_text(qs.sql_handle) qt
ORDER BY [Avg Logical Reads] DESC;
