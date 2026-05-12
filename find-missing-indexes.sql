-- =============================================
-- Script: Find Missing Indexes
-- Author: Venkat Reddy Sorugolla
-- GitHub: github.com/venkat-reddy-dba
-- Description: Identifies missing indexes that
--              could improve query performance
-- =============================================

SELECT 
    ROUND(s.avg_total_user_cost * s.avg_user_impact * (s.user_seeks + s.user_scans), 0) AS [Total Cost],
    d.[statement] AS [Table Name],
    s.avg_user_impact AS [Avg Impact %],
    s.user_seeks AS [User Seeks],
    s.user_scans AS [User Scans],
    s.last_user_seek AS [Last User Seek],
    id.equality_columns AS [Equality Columns],
    id.inequality_columns AS [Inequality Columns],
    id.included_columns AS [Included Columns],
    'CREATE INDEX IX_' + 
        REPLACE(REPLACE(d.[statement], '[', ''), ']', '') + 
        '_missing ON ' + d.[statement] + 
        ' (' + ISNULL(id.equality_columns, '') + 
        CASE WHEN id.inequality_columns IS NOT NULL 
             THEN ',' + id.inequality_columns ELSE '' END + ')' +
        CASE WHEN id.included_columns IS NOT NULL 
             THEN ' INCLUDE (' + id.included_columns + ')' ELSE '' END 
    AS [Create Index Statement]
FROM sys.dm_db_missing_index_groups g
JOIN sys.dm_db_missing_index_group_stats s 
    ON g.index_group_handle = s.group_handle
JOIN sys.dm_db_missing_index_details d 
    ON g.index_handle = d.index_handle
WHERE d.database_id = DB_ID()
ORDER BY [Total Cost] DESC;
