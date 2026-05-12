-- =============================================
-- Script: Index Fragmentation Check
-- Author: Venkat Reddy Sorugolla
-- GitHub: github.com/venkat-reddy-dba
-- Description: Checks index fragmentation and
--              suggests REBUILD or REORGANIZE
-- =============================================

SELECT 
    DB_NAME() AS [Database Name],
    OBJECT_NAME(ips.object_id) AS [Table Name],
    i.name AS [Index Name],
    i.type_desc AS [Index Type],
    ips.index_type_desc AS [Index Type Description],
    ROUND(ips.avg_fragmentation_in_percent, 2) AS [Fragmentation %],
    ips.page_count AS [Page Count],
    ips.record_count AS [Record Count],
    CASE 
        WHEN ips.avg_fragmentation_in_percent > 30 THEN 'REBUILD'
        WHEN ips.avg_fragmentation_in_percent > 10 THEN 'REORGANIZE'
        ELSE 'NO ACTION NEEDED'
    END AS [Recommended Action],
    CASE 
        WHEN ips.avg_fragmentation_in_percent > 30 
            THEN 'ALTER INDEX [' + i.name + '] ON [' + 
                 OBJECT_NAME(ips.object_id) + '] REBUILD;'
        WHEN ips.avg_fragmentation_in_percent > 10 
            THEN 'ALTER INDEX [' + i.name + '] ON [' + 
                 OBJECT_NAME(ips.object_id) + '] REORGANIZE;'
        ELSE '-- No action needed'
    END AS [Action Script]
FROM sys.dm_db_index_physical_stats(DB_ID(), NULL, NULL, NULL, 'LIMITED') ips
JOIN sys.indexes i 
    ON ips.object_id = i.object_id 
    AND ips.index_id = i.index_id
WHERE ips.page_count > 100  -- Only check indexes with more than 100 pages
    AND i.name IS NOT NULL   -- Exclude heaps
ORDER BY ips.avg_fragmentation_in_percent DESC;
