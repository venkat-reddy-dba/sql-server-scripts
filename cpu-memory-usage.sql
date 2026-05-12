-- =============================================
-- Script: CPU and Memory Usage Monitor
-- Author: Venkat Reddy Sorugolla
-- GitHub: github.com/venkat-reddy-dba
-- Description: Monitor SQL Server CPU and
--              memory usage in real time
-- =============================================

-- Current SQL Server Memory Usage
SELECT 
    physical_memory_in_use_kb / 1024 AS [Memory Used by SQL (MB)],
    locked_page_allocations_kb / 1024 AS [Locked Pages (MB)],
    virtual_address_space_committed_kb / 1024 AS [Virtual Memory Committed (MB)],
    page_fault_count AS [Page Faults]
FROM sys.dm_os_process_memory;

-- Memory Usage by Database
SELECT 
    DB_NAME(database_id) AS [Database Name],
    COUNT(*) AS [Cached Pages],
    COUNT(*) * 8 / 1024 AS [Cached Size (MB)]
FROM sys.dm_os_buffer_descriptors
WHERE database_id > 4
GROUP BY database_id
ORDER BY [Cached Size (MB)] DESC;

-- CPU Usage History (last 256 records)
DECLARE @ts_now BIGINT = (SELECT cpu_ticks FROM sys.dm_os_sys_info);

SELECT TOP 30
    record.value('(./Record/@id)[1]', 'int') AS [Record ID],
    record.value('(./Record/SchedulerMonitorEvent/SystemHealth/ProcessUtilization)[1]', 'int') AS [SQL Server CPU %],
    record.value('(./Record/SchedulerMonitorEvent/SystemHealth/SystemIdle)[1]', 'int') AS [System Idle %],
    100 - record.value('(./Record/SchedulerMonitorEvent/SystemHealth/SystemIdle)[1]', 'int') 
        - record.value('(./Record/SchedulerMonitorEvent/SystemHealth/ProcessUtilization)[1]', 'int') 
        AS [Other CPU %],
    DATEADD(ms, -1 * (@ts_now - [timestamp]), GETDATE()) AS [Event Time]
FROM (
    SELECT [timestamp], CONVERT(XML, record) AS record
    FROM sys.dm_os_ring_buffers
    WHERE ring_buffer_type = N'RING_BUFFER_SCHEDULER_MONITOR'
        AND record LIKE N'%<SystemHealth>%'
) AS ring_buffer
ORDER BY [Event Time] DESC;

-- Top sessions by CPU
SELECT TOP 10
    s.session_id AS [Session ID],
    s.login_name AS [Login],
    s.host_name AS [Host],
    s.program_name AS [Application],
    s.cpu_time AS [CPU Time (ms)],
    s.memory_usage * 8 AS [Memory Usage (KB)],
    s.total_elapsed_time / 1000 AS [Elapsed Time (sec)],
    s.reads AS [Reads],
    s.writes AS [Writes],
    s.status AS [Status]
FROM sys.dm_exec_sessions s
WHERE s.session_id > 50  -- Exclude system sessions
ORDER BY s.cpu_time DESC;
