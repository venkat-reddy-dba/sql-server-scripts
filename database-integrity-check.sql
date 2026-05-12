-- =============================================
-- Script: Database Integrity Check
-- Author: Venkat Reddy Sorugolla
-- GitHub: github.com/venkat-reddy-dba
-- Description: Run DBCC CHECKDB and check
--              database integrity status
-- =============================================

-- Run integrity check on current database
DBCC CHECKDB WITH NO_INFOMSGS, ALL_ERRORMSGS;

-- Check last known good DBCC CHECKDB date
SELECT 
    name AS [Database Name],
    DATABASEPROPERTYEX(name, 'LastGoodCheckDbTime') AS [Last Good CheckDB],
    DATEDIFF(DAY, 
        CAST(DATABASEPROPERTYEX(name, 'LastGoodCheckDbTime') AS DATETIME), 
        GETDATE()) AS [Days Since Last CheckDB],
    state_desc AS [Database State],
    recovery_model_desc AS [Recovery Model]
FROM sys.databases
WHERE database_id > 4  -- Exclude system databases
ORDER BY [Days Since Last CheckDB] DESC;

-- Check for database corruption errors in SQL Error Log
EXEC xp_readerrorlog 0, 1, 'corruption';
EXEC xp_readerrorlog 0, 1, 'DBCC CHECKDB';

-- Check database page verify option
SELECT 
    name AS [Database Name],
    page_verify_option_desc AS [Page Verify Option],
    is_auto_close_on AS [Auto Close],
    is_auto_shrink_on AS [Auto Shrink],
    compatibility_level AS [Compatibility Level]
FROM sys.databases
WHERE database_id > 4
ORDER BY name;
