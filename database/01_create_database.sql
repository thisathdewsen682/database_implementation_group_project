/* =====================================================================
   01_create_database.sql
   Creates the LibraryDB database.
   Run in SSMS while connected as an administrator (Windows login or sa).
   Running it again deletes LibraryDB and starts from an empty database.

   HOW TO READ THESE SCRIPTS (for beginners)
   - A line that starts with two dashes (--) is a comment: a note for
     people. SQL Server ignores it. A longer note is written inside a
     comment block like this one.
   - "What it does" says what a statement is for, "How it works" explains
     the parts, and "You will see" tells you what SSMS shows afterwards.
   - GO is not SQL. It tells SSMS: "send everything above this line to the
     server now, as one batch". The next part starts after it.
   - In SSMS, F5 runs the whole script. Select some lines first, then
     press F5, to run only those lines.
   - Words in CAPITALS (CREATE, SELECT ...) are SQL keywords. SQL Server
     does not care about capitals; we use them so the code is easy to read.
   ===================================================================== */

-- What it does: switches on two standard settings for this connection.
-- Why: some SQL Server features need them, and SSMS normally has them on
--      already, so keeping them here is just a safety step.
SET ANSI_NULLS ON;         -- compare with NULL the standard way: write IS NULL, never = NULL
SET QUOTED_IDENTIFIER ON;  -- "double quotes" can surround a name; 'single quotes' always mean text
GO

-- What it does: moves you into the "master" system database.
-- Why: you cannot delete a database while you are inside it, and master
--      is where SQL Server keeps its list of all databases.
USE master;
GO

-- What it does: deletes the old LibraryDB, but only if one already exists.
-- How it works: DB_ID(N'LibraryDB') gives the database's ID number, or NULL
--   when there is no database with that name, so the code between BEGIN and
--   END runs only when LibraryDB exists. N'...' means Unicode text.
IF DB_ID(N'LibraryDB') IS NOT NULL
BEGIN
    -- Close other connections (for example the running API) first.
    -- SINGLE_USER allows only one connection; ROLLBACK IMMEDIATE disconnects
    -- everyone else right now and undoes any work they had not finished.
    ALTER DATABASE LibraryDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    -- Delete the database and its files for good.
    DROP DATABASE LibraryDB;
END
GO

-- What it does: creates a new, empty database called LibraryDB.
-- How it works: with no file options, SQL Server copies its "model" template
--   database and creates two files in its default data folder:
--     LibraryDB.mdf      the data file: tables, rows and indexes
--     LibraryDB_log.ldf  the transaction log: a record of every change
CREATE DATABASE LibraryDB;
GO

-- What it does: shows the files that were just created and where they are.
-- How it works: sys.master_files is a system view that lists every file of
--   every database; WHERE keeps only LibraryDB's files. "size" is counted in
--   8 KB pages, so size * 8 / 1024 turns it into megabytes (MB).
--   AS gives a column a friendlier name in the result.
-- You will see: two rows. ROWS is the .mdf data file, LOG is the .ldf log file.
SELECT name AS LogicalName, type_desc AS FileType, physical_name AS FilePath,
       size * 8 / 1024 AS SizeMB
FROM   sys.master_files
WHERE  database_id = DB_ID(N'LibraryDB');
GO
