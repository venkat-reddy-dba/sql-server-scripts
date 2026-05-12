-- =============================================
-- Script: Database Backup Script
-- Author: Venkat Reddy Sorugolla
-- GitHub: github.com/venkat-reddy-dba
-- Description: Full, Differential and Log
--              backup scripts with verification
-- =============================================

-- *** CHANGE THESE VARIABLES BEFORE RUNNING ***
DECLARE @DatabaseName   NVARCHAR(128) = 'YourDatabaseName'
DECLARE @BackupPath     NVARCHAR(256) = 'C:\Backups\'
DECLARE @BackupType     NVARCHAR(10)  = 'FULL'  -- FULL, DIFF, LOG
DECLARE @Compress       BIT           = 1        -- 1 = Compress, 0 = No Compress

-- Auto-generate backup file name with timestamp
DECLARE @FileName       NVARCHAR(256)
DECLARE @BackupName     NVARCHAR(256)
DECLARE @DateTime       NVARCHAR(20) = REPLACE(REPLACE(CONVERT(NVARCHAR, GETDATE(), 120), ':', ''), ' ', '_')

SET @FileName   = @BackupPath + @DatabaseName + '_' + @BackupType + '_' + @DateTime + '.bak'
SET @BackupName = @DatabaseName + ' ' + @BackupType + ' Backup ' + @DateTime

-- Full Backup
IF @BackupType = 'FULL'
BEGIN
    PRINT 'Starting FULL Backup for: ' + @DatabaseName
    BACKUP DATABASE @DatabaseName
    TO DISK = @FileName
    WITH 
        NAME = @BackupName,
        COMPRESSION,
        STATS = 10,
        CHECKSUM;
    PRINT 'FULL Backup Completed: ' + @FileName
END

-- Differential Backup
IF @BackupType = 'DIFF'
BEGIN
    PRINT 'Starting DIFFERENTIAL Backup for: ' + @DatabaseName
    BACKUP DATABASE @DatabaseName
    TO DISK = @FileName
    WITH 
        DIFFERENTIAL,
        NAME = @BackupName,
        COMPRESSION,
        STATS = 10,
        CHECKSUM;
    PRINT 'DIFFERENTIAL Backup Completed: ' + @FileName
END

-- Transaction Log Backup
IF @BackupType = 'LOG'
BEGIN
    PRINT 'Starting LOG Backup for: ' + @DatabaseName
    BACKUP LOG @DatabaseName
    TO DISK = @FileName
    WITH 
        NAME = @BackupName,
        COMPRESSION,
        STATS = 10,
        CHECKSUM;
    PRINT 'LOG Backup Completed: ' + @FileName
END

-- Verify Backup
PRINT 'Verifying Backup...'
RESTORE VERIFYONLY FROM DISK = @FileName WITH CHECKSUM;
PRINT 'Backup Verification Successful!'

-- Check Backup History
SELECT TOP 10
    bs.database_name AS [Database],
    bs.type AS [Backup Type],
    bs.backup_start_date AS [Start Time],
    bs.backup_finish_date AS [End Time],
    DATEDIFF(SECOND, bs.backup_start_date, bs.backup_finish_date) AS [Duration (sec)],
    ROUND(bs.backup_size / 1024.0 / 1024.0, 2) AS [Size (MB)],
    ROUND(bs.compressed_backup_size / 1024.0 / 1024.0, 2) AS [Compressed Size (MB)],
    bmf.physical_device_name AS [Backup File]
FROM msdb.dbo.backupset bs
JOIN msdb.dbo.backupmediafamily bmf 
    ON bs.media_set_id = bmf.media_set_id
WHERE bs.database_name = @DatabaseName
ORDER BY bs.backup_start_date DESC;
