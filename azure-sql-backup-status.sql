-- =============================================
-- Script: Azure SQL Backup Status
-- Author: Venkat Reddy Sorugolla
-- GitHub: github.com/venkat-reddy-dba
-- Description: Check Azure SQL backup status
--              and long term retention details
-- =============================================

-- Recent backup history for all databases
SELECT 
    bs.database_name AS [Database],
    CASE bs.type 
        WHEN 'D' THEN 'Full'
        WHEN 'I' THEN 'Differential'
        WHEN 'L' THEN 'Log'
        ELSE bs.type
    END AS [Backup Type],
    bs.backup_start_date AS [Start Time],
    bs.backup_finish_date AS [End Time],
    DATEDIFF(SECOND, bs.backup_start_date, bs.backup_finish_date) AS [Duration (sec)],
    ROUND(bs.backup_size / 1024.0 / 1024.0, 2) AS [Size (MB)],
    ROUND(bs.compressed_backup_size / 1024.0 / 1024.0, 2) AS [Compressed (MB)],
    ROUND(100 - (bs.compressed_backup_size * 100.0 / bs.backup_size), 2) AS [Compression %],
    bs.recovery_model AS [Recovery Model],
    bmf.physical_device_name AS [Backup Location]
FROM msdb.dbo.backupset bs
JOIN msdb.dbo.backupmediafamily bmf ON bs.media_set_id = bmf.media_set_id
WHERE bs.backup_start_date >= DATEADD(DAY, -7, GETDATE())
ORDER BY bs.backup_start_date DESC;

-- Databases without recent backup (last 24 hours)
SELECT 
    d.name AS [Database Name],
    d.recovery_model_desc AS [Recovery Model],
    MAX(bs.backup_finish_date) AS [Last Backup],
    DATEDIFF(HOUR, MAX(bs.backup_finish_date), GETDATE()) AS [Hours Since Backup],
    CASE 
        WHEN MAX(bs.backup_finish_date) IS NULL THEN '⚠️ NEVER BACKED UP'
        WHEN DATEDIFF(HOUR, MAX(bs.backup_finish_date), GETDATE()) > 24 THEN '⚠️ OVERDUE'
        ELSE '✅ OK'
    END AS [Backup Status]
FROM sys.databases d
LEFT JOIN msdb.dbo.backupset bs ON d.name = bs.database_name
    AND bs.type = 'D'  -- Full backups only
WHERE d.database_id > 4
GROUP BY d.name, d.recovery_model_desc
ORDER BY [Hours Since Backup] DESC;
