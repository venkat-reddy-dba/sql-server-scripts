-- =============================================
-- Script: Update Statistics
-- Author: Venkat Reddy Sorugolla
-- GitHub: github.com/venkat-reddy-dba
-- Description: Update statistics for all tables
--              or specific tables in a database
-- =============================================

-- Option 1: Update statistics for ALL tables in current database
EXEC sp_updatestats;
PRINT 'Statistics updated for all tables in: ' + DB_NAME();

-- Option 2: Update statistics for a SPECIFIC table
-- UPDATE STATISTICS [dbo].[YourTableName] WITH FULLSCAN;

-- Option 3: Update statistics for ALL tables with FULLSCAN (thorough but slow)
DECLARE @TableName  NVARCHAR(256)
DECLARE @SQL        NVARCHAR(512)

DECLARE table_cursor CURSOR FOR
    SELECT QUOTENAME(SCHEMA_NAME(schema_id)) + '.' + QUOTENAME(name)
    FROM sys.tables
    WHERE is_ms_shipped = 0
    ORDER BY name;

OPEN table_cursor;
FETCH NEXT FROM table_cursor INTO @TableName;

WHILE @@FETCH_STATUS = 0
BEGIN
    SET @SQL = 'UPDATE STATISTICS ' + @TableName + ' WITH FULLSCAN;'
    PRINT 'Updating statistics for: ' + @TableName
    EXEC sp_executesql @SQL;
    FETCH NEXT FROM table_cursor INTO @TableName;
END

CLOSE table_cursor;
DEALLOCATE table_cursor;

PRINT 'All statistics updated successfully!';

-- Check Statistics Last Updated Date
SELECT 
    OBJECT_NAME(s.object_id) AS [Table Name],
    s.name AS [Statistics Name],
    sp.last_updated AS [Last Updated],
    sp.rows AS [Row Count],
    sp.rows_sampled AS [Rows Sampled],
    sp.modification_counter AS [Modifications Since Last Update]
FROM sys.stats s
CROSS APPLY sys.dm_db_stats_properties(s.object_id, s.stats_id) sp
WHERE OBJECT_NAME(s.object_id) IS NOT NULL
ORDER BY sp.last_updated ASC;  -- Show oldest statistics first
