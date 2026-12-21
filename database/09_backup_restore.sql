/* =====================================================================
   09_backup_restore.sql
   Extra operation: full backup, check it, and restore it as a copy.
   A file name with no folder goes to SQL Server's default backup folder,
   which the SQL Server service is always allowed to write to.
   (Express does not support WITH COMPRESSION, so it is not used.)

   For beginners
   - A BACKUP copies the whole database into one file (.bak).
   - A RESTORE builds a database from that file, for example after a
     disk failure or a mistake.
   - Here we restore the backup as a SECOND database, LibraryDB_Restored,
     so you can prove the backup works without touching LibraryDB.
   ===================================================================== */

-- What it does: switches on two standard settings for this connection.
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- What it does: moves into master, because you cannot restore a database
-- while you are inside it.
USE master;
GO

-- 1. Where does SQL Server keep backups and data files?
-- What it does: shows the three default folders of this SQL Server.
-- How it works: SERVERPROPERTY('name') reads one setting of the server.
-- You will see: one row with the backup, data and log folder paths.
SELECT SERVERPROPERTY('InstanceDefaultBackupPath') AS BackupFolder,
       SERVERPROPERTY('InstanceDefaultDataPath')   AS DataFolder,
       SERVERPROPERTY('InstanceDefaultLogPath')    AS LogFolder;
GO

-- 2. Full backup (INIT = overwrite the file, CHECKSUM = check every page)
-- What it does: makes a full backup of LibraryDB into LibraryDB_full.bak.
-- How it works:
--   TO DISK = N'file' is where the backup goes; with no folder, it goes to
--   the BackupFolder shown in block 1.
--   INIT overwrites an older backup in the same file instead of adding to it.
--   CHECKSUM checks every page while copying, to catch damaged data.
--   NAME labels the backup; STATS = 25 reports progress every 25 percent.
-- You will see: "BACKUP DATABASE successfully processed ... pages" in Messages.
BACKUP DATABASE LibraryDB
    TO DISK = N'LibraryDB_full.bak'
    WITH INIT, CHECKSUM, NAME = N'LibraryDB full backup', STATS = 25;
GO

-- 3. Is the backup file readable and complete?
-- What it does: checks the backup file WITHOUT restoring it.
-- You will see: "The backup set on file 1 is valid."
RESTORE VERIFYONLY FROM DISK = N'LibraryDB_full.bak' WITH CHECKSUM;
GO

-- 4. What is inside it? (the logical file names are needed for MOVE)
-- What it does: lists the database files stored inside the backup.
-- You will see: two rows, LibraryDB (the data file) and LibraryDB_log (the
--   log file). These "logical names" are used by MOVE in block 5.
RESTORE FILELISTONLY FROM DISK = N'LibraryDB_full.bak';
GO

-- 5. Restore it as a second database, LibraryDB_Restored.
--    MOVE gives the copy new file names, so it does not overwrite LibraryDB.
-- What it does: builds a new database, LibraryDB_Restored, from the backup.
-- How it works:
--   The two DECLAREs read the default data and log folders into variables.
--   The RESTORE command is built as text in @Sql, because the folder paths
--   are only known while the script runs. Two single quotes '' inside text
--   stand for one quote character.
--   MOVE 'logical name' TO 'new file' puts each file under a new name, so
--   the copy does not overwrite LibraryDB's own files.
--   REPLACE allows running it again; RECOVERY makes the database ready to use.
--   sys.sp_executesql runs the text in @Sql as a command.
-- You will see: "RESTORE DATABASE successfully processed ... pages".
DECLARE @DataFolder NVARCHAR(260) = CAST(SERVERPROPERTY('InstanceDefaultDataPath') AS NVARCHAR(260));
DECLARE @LogFolder  NVARCHAR(260) = CAST(SERVERPROPERTY('InstanceDefaultLogPath')  AS NVARCHAR(260));
DECLARE @Sql NVARCHAR(MAX) =
    N'RESTORE DATABASE LibraryDB_Restored FROM DISK = N''LibraryDB_full.bak'' WITH ' +
    N'MOVE N''LibraryDB'' TO N''' + @DataFolder + N'LibraryDB_Restored.mdf'', ' +
    N'MOVE N''LibraryDB_log'' TO N''' + @LogFolder + N'LibraryDB_Restored_log.ldf'', ' +
    N'REPLACE, RECOVERY, STATS = 25;';
EXEC sys.sp_executesql @Sql;
GO

-- 6. Prove the copy has the same data
-- What it does: counts the books in the original and in the restored copy.
-- How it works: database.schema.table (a three-part name) reads a table in
--   another database; UNION ALL puts both counts in one result.
-- You will see: the same number of books in both rows.
SELECT 'LibraryDB'          AS DatabaseName, COUNT(*) AS Books FROM LibraryDB.dbo.Books
UNION ALL
SELECT 'LibraryDB_Restored',                 COUNT(*)          FROM LibraryDB_Restored.dbo.Books;
GO

-- 7. Backup history that SQL Server keeps in msdb
-- What it does: shows the 5 newest backups of LibraryDB.
-- How it works: SQL Server records every backup in two tables in the msdb
--   system database: backupset (when and how big) and backupmediafamily
--   (which file). The JOIN matches them; backup_size / 1048576.0 turns bytes into MB.
-- You will see: your backup with its start and finish time, size and file path.
SELECT TOP (5) database_name, backup_start_date, backup_finish_date,
       CAST(backup_size / 1048576.0 AS DECIMAL(10,2)) AS SizeMB, physical_device_name
FROM   msdb.dbo.backupset AS s
JOIN   msdb.dbo.backupmediafamily AS f ON f.media_set_id = s.media_set_id
WHERE  database_name = N'LibraryDB'
ORDER BY backup_finish_date DESC;
GO

-- 8. When you have your screenshots, remove the copy:
-- What it does: deletes the restored copy. Remove the two dashes at the
-- start of the next line, select it, and press F5.
-- DROP DATABASE LibraryDB_Restored;
