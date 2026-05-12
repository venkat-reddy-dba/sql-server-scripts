# 🗄️ SQL Server DBA Scripts

> A collection of production-ready SQL Server scripts for performance tuning, maintenance, monitoring, and optimization — built from 10+ years of real-world DBA experience.

---

## 📁 Repository Structure

```
sql-server-scripts/
│
├── 📂 performance-tuning/
│   ├── find-missing-indexes.sql
│   ├── top-expensive-queries.sql
│   ├── index-fragmentation-check.sql
│   └── query-execution-stats.sql
│
├── 📂 maintenance/
│   ├── database-backup-script.sql
│   ├── update-statistics.sql
│   ├── rebuild-reorganize-indexes.sql
│   └── database-integrity-check.sql
│
├── 📂 monitoring/
│   ├── database-size-monitor.sql
│   ├── blocking-sessions-check.sql
│   ├── cpu-memory-usage.sql
│   └── long-running-queries.sql
│
├── 📂 security/
│   ├── user-permissions-audit.sql
│   ├── login-audit-report.sql
│   └── database-roles-check.sql
│
└── 📂 azure-sql/
    ├── azure-sql-dtu-monitor.sql
    ├── azure-elastic-pool-check.sql
    └── azure-sql-backup-status.sql
```

---

##  Featured Scripts

### 1. Find Missing Indexes
```sql
-- Find Missing Indexes that could improve query performance
SELECT 
    ROUND(s.avg_total_user_cost * s.avg_user_impact * (s.user_seeks + s.user_scans), 0) AS [Total Cost],
    d.[statement] AS [Table Name],
    s.avg_user_impact AS [Avg Impact %],
    id.equality_columns,
    id.inequality_columns,
    id.included_columns
FROM sys.dm_db_missing_index_groups g
JOIN sys.dm_db_missing_index_group_stats s ON g.index_group_handle = s.group_handle
JOIN sys.dm_db_missing_index_details d ON g.index_handle = d.index_handle
ORDER BY [Total Cost] DESC;
```

### 2. Top Expensive Queries
```sql
-- Find Top 10 Most Expensive Queries by CPU
SELECT TOP 10
    qs.total_worker_time / qs.execution_count AS [Avg CPU Time],
    qs.execution_count AS [Execution Count],
    qs.total_worker_time AS [Total CPU Time],
    SUBSTRING(qt.text, (qs.statement_start_offset/2)+1,
        ((CASE qs.statement_end_offset
            WHEN -1 THEN DATALENGTH(qt.text)
            ELSE qs.statement_end_offset END
        - qs.statement_start_offset)/2)+1) AS [Query Text]
FROM sys.dm_exec_query_stats qs
CROSS APPLY sys.dm_exec_sql_text(qs.sql_handle) qt
ORDER BY [Avg CPU Time] DESC;
```

### 3. Check Blocking Sessions
```sql
-- Identify Blocking Sessions
SELECT 
    blocking_session_id AS [Blocking Session],
    session_id AS [Blocked Session],
    wait_type,
    wait_time / 1000 AS [Wait Time (seconds)],
    SUBSTRING(st.text, (r.statement_start_offset/2)+1,
        ((CASE r.statement_end_offset
            WHEN -1 THEN DATALENGTH(st.text)
            ELSE r.statement_end_offset END
        - r.statement_start_offset)/2)+1) AS [Blocked Query]
FROM sys.dm_exec_requests r
CROSS APPLY sys.dm_exec_sql_text(r.sql_handle) st
WHERE blocking_session_id > 0;
```

### 4. Database Size Monitor
```sql
-- Monitor Database Size and Growth
SELECT 
    DB_NAME() AS [Database Name],
    name AS [File Name],
    physical_name AS [File Path],
    ROUND(size * 8.0 / 1024, 2) AS [Size (MB)],
    ROUND(FILEPROPERTY(name, 'SpaceUsed') * 8.0 / 1024, 2) AS [Space Used (MB)],
    ROUND((size - FILEPROPERTY(name, 'SpaceUsed')) * 8.0 / 1024, 2) AS [Free Space (MB)]
FROM sys.database_files;
```

---

##  Skills Demonstrated

![SQL Server](https://img.shields.io/badge/SQL%20Server-CC2927?style=for-the-badge&logo=microsoft-sql-server&logoColor=white)
![Azure SQL](https://img.shields.io/badge/Azure%20SQL-0078D4?style=for-the-badge&logo=microsoft-azure&logoColor=white)
![T-SQL](https://img.shields.io/badge/T--SQL-CC2927?style=for-the-badge&logo=microsoft-sql-server&logoColor=white)

-  Performance Tuning & Query Optimization
-  Index Management & Fragmentation Analysis
-  Database Monitoring & Health Checks
-  Backup & Recovery Procedures
-  Security Auditing & Compliance
-  Azure SQL Database Management

---

##  Author

**Venkat Reddy Sorugolla**
Senior Consultant | SQL Server DBA | Azure Specialist
 Hyderabad, India |  NTT Cloud Infrastructure Services

[![LinkedIn](https://img.shields.io/badge/LinkedIn-0077B5?style=for-the-badge&logo=linkedin&logoColor=white)](https://www.linkedin.com/in/venkat-reddy-sorugolla-90baa19b)
[![GitHub](https://img.shields.io/badge/GitHub-100000?style=for-the-badge&logo=github&logoColor=white)](https://github.com/venkat-reddy-dba)

---

 *If you find these scripts useful, please star this repository!*
