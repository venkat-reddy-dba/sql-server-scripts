-- =============================================
-- Script: Database Size Monitor
-- Author: Venkat Reddy Sorugolla
-- GitHub: github.com/venkat-reddy-dba
-- Description: Monitor database sizes, growth
--              and available free space
-- =============================================

-- All databases size overview
SELECT 
    d.name AS [Database Name],
    d.state_desc AS [State],
    d.recovery_model_desc AS [Recovery Model],
    SUM(CASE WHEN mf.type = 0 THEN mf.size END) * 8 / 1024 AS [Data Size (MB)],
    SUM(CASE WHEN mf.type = 1 THEN mf.size END) * 8 / 1024 AS [Log Size (MB)],
    SUM(mf.size) * 8 / 1024 AS [Total Size (MB)],
    SUM(mf.size) * 8 / 1024 / 1024 AS [Total Size (GB)]
FROM sys.databases d
JOIN sys.master_files mf ON d.database_id = mf.database_id
WHERE d.database_id > 4
GROUP BY d.name, d.state_desc, d.recovery_model_desc
ORDER BY [Total Size (MB)] DESC;

-- Detailed file-level size and free space for current database
SELECT 
    DB_NAME() AS [Database Name],
    name AS [File Name],
    type_desc AS [File Type],
    physical_name AS [File Path],
    ROUND(size * 8.0 / 1024, 2) AS [Total Size (MB)],
    ROUND(FILEPROPERTY(name, 'SpaceUsed') * 8.0 / 1024, 2) AS [Used Space (MB)],
    ROUND((size - FILEPROPERTY(name, 'SpaceUsed')) * 8.0 / 1024, 2) AS [Free Space (MB)],
    ROUND((CAST(FILEPROPERTY(name, 'SpaceUsed') AS FLOAT) / size) * 100, 2) AS [Used %],
    CASE is_percent_growth 
        WHEN 1 THEN CAST(growth AS NVARCHAR) + '%'
        ELSE CAST(growth * 8 / 1024 AS NVARCHAR) + ' MB'
    END AS [Auto Growth Setting],
    CASE max_size 
        WHEN -1 THEN 'Unlimited'
        WHEN 0 THEN 'No Growth'
        ELSE CAST(max_size * 8 / 1024 AS NVARCHAR) + ' MB'
    END AS [Max Size]
FROM sys.database_files
ORDER BY type_desc, name;

-- Top 10 largest tables in current database
SELECT TOP 10
    OBJECT_NAME(i.object_id) AS [Table Name],
    SUM(a.total_pages) * 8 / 1024 AS [Total Size (MB)],
    SUM(a.used_pages) * 8 / 1024 AS [Used Size (MB)],
    SUM(p.rows) AS [Row Count]
FROM sys.indexes i
JOIN sys.partitions p ON i.object_id = p.object_id AND i.index_id = p.index_id
JOIN sys.allocation_units a ON p.partition_id = a.container_id
WHERE OBJECT_SCHEMA_NAME(i.object_id) != 'sys'
GROUP BY i.object_id
ORDER BY [Total Size (MB)] DESC;
