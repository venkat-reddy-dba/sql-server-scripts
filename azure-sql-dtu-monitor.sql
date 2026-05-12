-- =============================================
-- Script: Azure SQL DTU Monitor
-- Author: Venkat Reddy Sorugolla
-- GitHub: github.com/venkat-reddy-dba
-- Description: Monitor Azure SQL Database DTU
--              consumption and performance
-- =============================================

-- Current DTU consumption (Azure SQL Database only)
SELECT 
    end_time AS [Time],
    ROUND(avg_cpu_percent, 2) AS [CPU %],
    ROUND(avg_data_io_percent, 2) AS [Data IO %],
    ROUND(avg_log_write_percent, 2) AS [Log Write %],
    ROUND(avg_memory_usage_percent, 2) AS [Memory %],
    ROUND(avg_instance_cpu_percent, 2) AS [Instance CPU %],
    ROUND(avg_instance_memory_percent, 2) AS [Instance Memory %],
    -- DTU is max of CPU, Data IO and Log Write
    ROUND(CASE 
        WHEN avg_cpu_percent > avg_data_io_percent 
             AND avg_cpu_percent > avg_log_write_percent THEN avg_cpu_percent
        WHEN avg_data_io_percent > avg_log_write_percent THEN avg_data_io_percent
        ELSE avg_log_write_percent
    END, 2) AS [Effective DTU %]
FROM sys.dm_db_resource_stats
ORDER BY end_time DESC;

-- DTU usage over last hour - average per 5 minutes
SELECT 
    DATEADD(MINUTE, DATEDIFF(MINUTE, 0, end_time) / 5 * 5, 0) AS [Time Bucket],
    ROUND(AVG(avg_cpu_percent), 2) AS [Avg CPU %],
    ROUND(MAX(avg_cpu_percent), 2) AS [Max CPU %],
    ROUND(AVG(avg_data_io_percent), 2) AS [Avg Data IO %],
    ROUND(MAX(avg_data_io_percent), 2) AS [Max Data IO %],
    ROUND(AVG(avg_log_write_percent), 2) AS [Avg Log Write %]
FROM sys.dm_db_resource_stats
WHERE end_time >= DATEADD(HOUR, -1, GETUTCDATE())
GROUP BY DATEADD(MINUTE, DATEDIFF(MINUTE, 0, end_time) / 5 * 5, 0)
ORDER BY [Time Bucket] DESC;

-- Azure SQL Database connection info
SELECT 
    DB_NAME() AS [Database Name],
    SERVERPROPERTY('ServerName') AS [Server Name],
    SERVERPROPERTY('Edition') AS [Edition],
    SERVERPROPERTY('EngineEdition') AS [Engine Edition],
    SERVERPROPERTY('ProductVersion') AS [Version];
