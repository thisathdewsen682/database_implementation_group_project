/* =====================================================================
   06_ddl_alter_drop_examples.sql
   Practice script for the guide's DDL section: CREATE, ALTER, rename,
   index and DROP. It builds a Publishers table, links it to Books,
   then removes everything again, so the app keeps working.
   Run it one block at a time in SSMS (select a block and press F5),
   and take a screenshot after each step.

   For beginners: DDL (Data Definition Language) changes the STRUCTURE of
   the database (tables, columns, rules), not the data inside it.
     CREATE = make something new     ALTER = change something
     DROP   = delete something       sp_rename = rename something
   ===================================================================== */

-- What it does: switches on two standard settings for this connection.
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- What it does: makes LibraryDB the current database.
USE LibraryDB;
GO

-- 0. Clean up a previous run, so the script can be run again.
-- What it does: removes whatever an earlier run of this script left behind.
-- How it works:
--   OBJECT_ID(name, N'F') gives the ID of a foreign key (F) with that name,
--   or NULL if there is none, so each line only acts if the thing exists.
--   COL_LENGTH(table, column) is NULL when the column does not exist.
--   DROP TABLE IF EXISTS deletes the table only if it is there.
IF OBJECT_ID(N'dbo.FK_Books_Publishers', N'F') IS NOT NULL
    ALTER TABLE dbo.Books DROP CONSTRAINT FK_Books_Publishers;
IF COL_LENGTH(N'dbo.Books', N'PublisherId') IS NOT NULL
    ALTER TABLE dbo.Books DROP COLUMN PublisherId;
DROP TABLE IF EXISTS dbo.Publishers;
GO

-- 1. CREATE TABLE
-- What it does: creates a new table, Publishers, with two columns.
-- How it works: the primary key is written right on the column this time
--   ("CONSTRAINT PK_Publishers PRIMARY KEY"), a shorter way than in script 02.
-- You will see: "Commands completed successfully." in the Messages tab.
CREATE TABLE dbo.Publishers (
    PublisherId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Publishers PRIMARY KEY,
    Name        NVARCHAR(100)     NOT NULL
);
GO

-- 2. ALTER TABLE ... ADD a new column
-- What it does: adds a third column, Country, to the existing table.
-- How it works: a new column on a table that may already hold rows must allow
--   NULL (or have a DEFAULT), because the old rows have no value for it yet.
ALTER TABLE dbo.Publishers ADD Country NVARCHAR(50) NULL;
GO

-- 3. ALTER TABLE ... ALTER COLUMN: allow longer names
-- What it does: changes the Name column from 100 to 150 characters.
-- How it works: ALTER COLUMN gives the column's full new definition,
--   type and NULL rule together.
ALTER TABLE dbo.Publishers ALTER COLUMN Name NVARCHAR(150) NOT NULL;
GO

-- 4. Add constraints to an existing table
-- What it does: adds two rules to the table after it was created:
--   UNIQUE: no two publishers with the same name.
--   DEFAULT: when an INSERT gives no country, use 'Sri Lanka' ... FOR Country.
ALTER TABLE dbo.Publishers ADD CONSTRAINT UQ_Publishers_Name UNIQUE (Name);
ALTER TABLE dbo.Publishers ADD CONSTRAINT DF_Publishers_Country DEFAULT (N'Sri Lanka') FOR Country;
GO

-- 5. A new foreign key column on Books that points to Publishers
-- What it does: adds a PublisherId column to Books and makes it a foreign key,
--   so each book can point to one publisher (one publisher has many books).
-- How it works: NULL is allowed, because the existing books have no publisher yet.
ALTER TABLE dbo.Books
    ADD PublisherId INT NULL
        CONSTRAINT FK_Books_Publishers REFERENCES dbo.Publishers (PublisherId);
GO

-- 6. Use it: add a publisher and link two books to it
-- What it does: adds one publisher, links books 7 and 8 to it, and shows the result.
-- How it works:
--   The INSERT gives only the Name, so Country gets the DEFAULT, 'Sri Lanka'.
--   The new publisher is the first row in a new table, so its IDENTITY is 1.
--   UPDATE ... WHERE BookId IN (7, 8) changes just those two books.
--   LEFT JOIN shows every book (BookId 1-8), with NULL where no publisher is set.
-- You will see: books 7 and 8 with "Sarasavi Publishers" and "Sri Lanka".
INSERT INTO dbo.Publishers (Name) VALUES (N'Sarasavi Publishers');   -- Country gets the DEFAULT
UPDATE dbo.Books SET PublisherId = 1 WHERE BookId IN (7, 8);
SELECT b.BookId, b.Title, p.Name AS Publisher, p.Country
FROM   dbo.Books AS b
LEFT JOIN dbo.Publishers AS p ON p.PublisherId = b.PublisherId
WHERE  b.BookId <= 8;
GO

-- 7. CREATE INDEX, look at the table's structure, DROP INDEX
-- What it does: creates an index on Country, shows the table's structure,
--   then deletes the index again.
-- How it works: sp_help is a built-in "system stored procedure" that prints
--   a table's columns, identity, indexes and constraints.
-- You will see: several result grids from sp_help, including IX_Publishers_Country.
CREATE NONCLUSTERED INDEX IX_Publishers_Country ON dbo.Publishers (Country);
EXEC sp_help N'dbo.Publishers';      -- columns, constraints and indexes in one view
DROP INDEX IX_Publishers_Country ON dbo.Publishers;
GO

-- 8. Rename a column with sp_rename
-- What it does: renames the column Country to CountryName.
-- How it works: sp_rename 'table.oldname', 'newname', 'COLUMN'.
-- You will see: a caution message that renaming can break scripts and
--   procedures that still use the old name. That is normal.
EXEC sp_rename N'dbo.Publishers.Country', N'CountryName', N'COLUMN';
GO

-- 9. DROP: remove the foreign key first, then the column, then the table.
--    (Try DROP TABLE dbo.Publishers first: SQL Server refuses while
--     FK_Books_Publishers still points at it.)
-- What it does: undoes steps 1 to 6 in the safe order.
-- How it works: SQL Server will not delete a table while a foreign key still
--   points at it, so: drop the constraint, then the column, then the table.
ALTER TABLE dbo.Books DROP CONSTRAINT FK_Books_Publishers;
ALTER TABLE dbo.Books DROP COLUMN PublisherId;
DROP TABLE dbo.Publishers;
GO

-- 10. Check: Publishers is gone and Books is back to its original columns.
-- What it does: proves the clean-up worked.
-- You will see: NULL in both columns. OBJECT_ID is NULL when the table no
--   longer exists, and COL_LENGTH is NULL when the column no longer exists.
SELECT OBJECT_ID(N'dbo.Publishers') AS PublishersObjectId,          -- NULL = dropped
       COL_LENGTH(N'dbo.Books', N'PublisherId') AS PublisherIdColumn; -- NULL = dropped
GO

-- 11. Constraints in action: SQL Server refuses each of these rows.
--     TRY...CATCH shows the error message as a result row.
-- What it does: tries four INSERTs that each break a different rule. Every
--   one is refused, so nothing is saved.
-- How it works: if the statement inside BEGIN TRY fails, SQL Server jumps to
--   BEGIN CATCH, where ERROR_NUMBER() and ERROR_MESSAGE() describe the error.
-- You will see: four result grids, one per rule, with error 515, 2627, 547 and 547.
BEGIN TRY   -- NOT NULL: a category must have a name (error 515)
    INSERT INTO dbo.Categories (Description) VALUES (N'No name');
END TRY
BEGIN CATCH
    SELECT 'NOT NULL' AS RuleTested, ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
END CATCH;

BEGIN TRY   -- UNIQUE: two categories with the same name (error 2627)
    -- Both rows are in ONE statement, so when the second fails, the first
    -- is not saved either: one statement succeeds or fails as a whole.
    INSERT INTO dbo.Categories (Name) VALUES (N'Duplicate test'), (N'Duplicate test');
END TRY
BEGIN CATCH
    SELECT 'UNIQUE' AS RuleTested, ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
END CATCH;

BEGIN TRY   -- CHECK: the e-mail must look like an e-mail (error 547)
    INSERT INTO dbo.Members (FullName, Email) VALUES (N'Bad Email', 'not-an-email');
END TRY
BEGIN CATCH
    SELECT 'CHECK' AS RuleTested, ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
END CATCH;

BEGIN TRY   -- FOREIGN KEY: category 999 does not exist (error 547)
    INSERT INTO dbo.Books (Title, Author, ISBN, CategoryId) VALUES (N'Orphan', N'Nobody', '9780000000001', 999);
END TRY
BEGIN CATCH
    SELECT 'FOREIGN KEY' AS RuleTested, ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
END CATCH;
GO
