-- =============================================
-- Script: Rebuild and Reorganize Indexes
-- Author: Venkat Reddy Sorugolla
-- GitHub: github.com/venkat-reddy-dba
-- Description: Smart index maintenance script
--              Rebuilds >30% and Reorganizes >10%
-- =============================================

DECLARE @TableName      NVARCHAR(256)
DECLARE @IndexName      NVARCHAR(256)
DECLARE @Fragmentation  FLOAT
DECLARE @SQL            NVARCHAR(1024)
DECLARE @PageCount      INT

DECLARE index_cursor CURSOR FOR
    SELECT 
        QUOTENAME(OBJECT_SCHEMA_NAME(ips.object_id)) + '.' + 
        QUOTENAME(OBJECT_NAME(ips.object_id)) AS [Table Name],
        QUOTENAME(i.name) AS [Index Name],
        ips.avg_fragmentation_in_percent AS [Fragmentation],
        ips.page_count AS [Page Count]
    FROM sys.dm_db_index_physical_stats(DB_ID(), NULL, NULL, NULL, 'LIMITED') ips
    JOIN sys.indexes i 
        ON ips.object_id = i.object_id 
        AND ips.index_id = i.index_id
    WHERE ips.page_count > 100
        AND i.name IS NOT NULL
        AND ips.avg_fragmentation_in_percent > 10
    ORDER BY ips.avg_fragmentation_in_percent DESC;

OPEN index_cursor;
FETCH NEXT FROM index_cursor INTO @TableName, @IndexName, @Fragmentation, @PageCount;

WHILE @@FETCH_STATUS = 0
BEGIN
    IF @Fragmentation > 30
    BEGIN
        -- REBUILD for high fragmentation (>30%)
        SET @SQL = 'ALTER INDEX ' + @IndexName + ' ON ' + @TableName + 
                   ' REBUILD WITH (ONLINE = ON, FILLFACTOR = 80);'
        PRINT 'REBUILDING: ' + @TableName + ' -> ' + @IndexName + 
              ' (' + CAST(ROUND(@Fragmentation,2) AS NVARCHAR) + '% fragmented)'
        EXEC sp_executesql @SQL;
    END
    ELSE IF @Fragmentation > 10
    BEGIN
        -- REORGANIZE for moderate fragmentation (10-30%)
        SET @SQL = 'ALTER INDEX ' + @IndexName + ' ON ' + @TableName + ' REORGANIZE;'
        PRINT 'REORGANIZING: ' + @TableName + ' -> ' + @IndexName + 
              ' (' + CAST(ROUND(@Fragmentation,2) AS NVARCHAR) + '% fragmented)'
        EXEC sp_executesql @SQL;
    END

    FETCH NEXT FROM index_cursor INTO @TableName, @IndexName, @Fragmentation, @PageCount;
END

CLOSE index_cursor;
DEALLOCATE index_cursor;

PRINT 'Index maintenance completed successfully!';
