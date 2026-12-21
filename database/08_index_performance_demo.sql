/* =====================================================================
   08_index_performance_demo.sql
   Extra operation: how an index changes the work SQL Server does.
   1. In SSMS press Ctrl+M ("Include Actual Execution Plan") first.
   2. Run the blocks one at a time.
   3. Compare "logical reads" in the Messages tab and the operators in
      the Execution plan tab: Clustered Index Scan before the index,
      Index Seek after it.

   For beginners
   - SQL Server stores a table in 8 KB "pages". A "logical read" is one page
     read from memory, so fewer logical reads means less work and a faster query.
   - An execution plan is SQL Server's step-by-step recipe for a query.
     A "Scan" reads every page; a "Seek" jumps straight to the rows it needs.
   ===================================================================== */

-- What it does: switches on two standard settings for this connection.
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- What it does: makes LibraryDB the current database.
USE LibraryDB;
GO

-- 1. A test table with 100,000 rows (about 25 MB)
-- What it does: creates a practice table, PerfTest, and fills it with
--   100,000 made-up rows, so the difference an index makes is easy to see.
-- How it works:
--   DROP TABLE IF EXISTS removes an old copy first.
--   Filler CHAR(200) just makes each row bigger, so the table has many pages.
--   sys.all_objects is a system view with a few thousand rows; joining it to
--   itself (CROSS JOIN = every row with every row) gives millions of rows,
--   and ROW_NUMBER() numbers them 1, 2, 3 ...
--   TOP (100000) keeps the first 100,000 numbers.
--   'C' + RIGHT('0000000' + number, 7) makes codes such as C0000001.
--   n % 1000 is the remainder after dividing by 1000, used as a sample amount.
-- You will see: "(100000 rows affected)".
DROP TABLE IF EXISTS dbo.PerfTest;
CREATE TABLE dbo.PerfTest (
    Id      INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_PerfTest PRIMARY KEY,
    Code    CHAR(8)           NOT NULL,
    Amount  DECIMAL(10,2)     NOT NULL,
    Filler  CHAR(200)         NOT NULL CONSTRAINT DF_PerfTest_Filler DEFAULT ('x')
);

INSERT INTO dbo.PerfTest (Code, Amount)
SELECT TOP (100000)
       'C' + RIGHT('0000000' + CAST(n AS VARCHAR(7)), 7),
       n % 1000
FROM  (SELECT ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
       FROM sys.all_objects AS a CROSS JOIN sys.all_objects AS b) AS numbers;
GO

-- 2. Search WITHOUT an index on Code: SQL Server reads every page (a scan)
-- What it does: looks for one code before there is an index on Code.
-- How it works: SET STATISTICS IO ON prints how many pages each query reads,
--   and SET STATISTICS TIME ON prints how long it took, in the Messages tab.
--   With no index on Code, SQL Server must check every row.
-- You will see: 1 row in Results, and about 2,900 "logical reads" in Messages.
--   The Execution plan tab shows a "Clustered Index Scan".
SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT Id, Code, Amount FROM dbo.PerfTest WHERE Code = 'C0054321';
GO

-- 3. Create the index, then run the same search: now it is an Index Seek
-- What it does: creates an index on Code, then runs exactly the same search.
-- How it works: the index is a sorted copy of the Code values (a B-tree) that
--   points to the rows, so SQL Server walks down it straight to C0054321.
--   INCLUDE (Amount) stores Amount in the index too, so it can answer
--   without opening the table at all.
-- You will see: the same row, but only 2 or 3 logical reads.
--   The Execution plan tab now shows an "Index Seek".
CREATE NONCLUSTERED INDEX IX_PerfTest_Code ON dbo.PerfTest (Code) INCLUDE (Amount);
GO

SELECT Id, Code, Amount FROM dbo.PerfTest WHERE Code = 'C0054321';
GO

-- What it does: stops printing the reads and the times.
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
GO

-- 4. The indexes on the table and their size
-- What it does: lists the indexes of PerfTest and how much space each one uses.
-- How it works: sys.indexes lists the indexes; sys.dm_db_partition_stats
--   gives the pages each one uses. Pages x 8 / 1024 turns 8 KB pages into MB.
-- You will see: PK_PerfTest (CLUSTERED, the table itself, about 22 MB) and
--   IX_PerfTest_Code (NONCLUSTERED, much smaller).
SELECT  i.name AS IndexName, i.type_desc AS IndexType,
        SUM(s.used_page_count) AS Pages,
        SUM(s.used_page_count) * 8 / 1024.0 AS SizeMB
FROM    sys.indexes AS i
JOIN    sys.dm_db_partition_stats AS s
        ON s.object_id = i.object_id AND s.index_id = i.index_id
WHERE   i.object_id = OBJECT_ID(N'dbo.PerfTest')
GROUP BY i.name, i.type_desc;
GO

-- 5. When you have your screenshots, remove the test table:
-- What it does: deletes the practice table. Remove the two dashes at the
-- start of the next line, select it, and press F5.
-- DROP TABLE dbo.PerfTest;
