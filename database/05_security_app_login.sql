/* =====================================================================
   05_security_app_login.sql
   Security: a login for the Node.js API, with only the rights it needs.

   BEFORE YOU RUN IT
   1. Replace CHANGE_ME_Str0ng! below with your own strong password, and put
      the same password in backend/.env (DB_PASSWORD). Never commit .env.
   2. SQL Server must allow "SQL Server and Windows Authentication mode":
      SSMS > right-click the server > Properties > Security, then restart
      the SQL Server service. Express is installed with Windows-only mode.

   Login  = who may connect to the SERVER    (lives in master)
   User   = who that login is in a DATABASE  (lives in LibraryDB)
   Role   = a group of permissions given to users

   For beginners
   - A LOGIN is like the key to the building (the SQL Server). A USER
     is that person's key to one room (one database). A ROLE is a named
     group of permissions: give a role to a user and the user gets them.
   - "Least privilege": give a program only the rights it really needs.
   ===================================================================== */
-- What it does: switches on two standard settings for this connection.
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- What it does: moves you into master. Logins belong to the whole server,
-- and master is where SQL Server keeps the list of logins.
USE master;
GO

-- What it does: creates the login library_app, unless it already exists.
-- How it works: sys.server_principals lists the server's logins, so
--   IF NOT EXISTS (...) runs CREATE LOGIN only when no login has this name.
--   DEFAULT_DATABASE is the database the login starts in after connecting.
--   CHECK_POLICY = ON makes the password follow the Windows password rules
--   (long enough, with upper and lower case letters, numbers and symbols).
-- IMPORTANT: never upload this file to GitHub, or show it in a screenshot,
--   with your real password in it. After running the script, change the
--   password back to CHANGE_ME_Str0ng! before you save the file.
--   Tip: if you create the login in SSMS first (Security > Logins >
--   New Login), this part is skipped and the placeholder can stay.
IF NOT EXISTS (SELECT 1 FROM sys.server_principals WHERE name = N'library_app')
    CREATE LOGIN library_app
        WITH PASSWORD = N'CHANGE_ME_Str0ng!',
             DEFAULT_DATABASE = LibraryDB,
             CHECK_POLICY = ON;            -- apply the Windows password rules
GO

-- What it does: moves into LibraryDB. Users and roles belong to one database.
USE LibraryDB;
GO

-- What it does: creates the database user library_app for the login library_app.
-- How it works: sys.database_principals lists this database's users and roles.
--   CREATE USER ... FOR LOGIN ... links the two: when library_app logs in
--   and opens LibraryDB, SQL Server knows it as this user.
IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = N'library_app')
    CREATE USER library_app FOR LOGIN library_app;
GO

-- A custom role: read and change data, and run procedures. No DDL rights,
-- so the app can never CREATE, ALTER or DROP tables (least privilege).
-- What it does: creates the role app_role, unless it already exists.
-- How it works: DATABASE_PRINCIPAL_ID(N'app_role') gives the role's ID, or
--   NULL when there is no such role yet. AUTHORIZATION dbo makes dbo its owner.
IF DATABASE_PRINCIPAL_ID(N'app_role') IS NULL
    CREATE ROLE app_role AUTHORIZATION dbo;
GO

-- What it does: lets app_role read (SELECT), add (INSERT), change (UPDATE)
-- and remove (DELETE) rows in every table and view of the dbo schema.
GRANT SELECT, INSERT, UPDATE, DELETE ON SCHEMA::dbo TO app_role;
-- What it does: lets app_role run (EXECUTE) the stored procedures in dbo,
-- such as usp_IssueBook.
GRANT EXECUTE                        ON SCHEMA::dbo TO app_role;

-- The audit history must not be edited or deleted by the app.
-- (The trigger can still add rows: it is owned by dbo, like the table.)
-- What it does: DENY forbids something, and a DENY beats a GRANT. So the
-- app may change other tables but can never edit or delete BookAudit rows.
DENY UPDATE, DELETE ON dbo.BookAudit TO app_role;

-- What it does: makes the user library_app a member of app_role, so it gets
-- every permission given to the role above.
ALTER ROLE app_role ADD MEMBER library_app;
GO

-- Check 1: what app_role may do.
-- How it works: sys.database_permissions lists every GRANT and DENY; joining
--   it to sys.database_principals gives the name of who received each one.
--   CASE shows the schema's name or the object's (table's) name.
-- You will see: 7 rows. GRANT for DELETE, EXECUTE, INSERT, SELECT and UPDATE
--   on schema dbo, and DENY for DELETE and UPDATE on BookAudit.
SELECT  dp.name AS Grantee, p.state_desc AS [State], p.permission_name AS Permission,
        p.class_desc AS OnWhat,
        CASE p.class_desc WHEN 'SCHEMA' THEN SCHEMA_NAME(p.major_id)
                          ELSE OBJECT_NAME(p.major_id) END AS ObjectName
FROM    sys.database_permissions AS p
JOIN    sys.database_principals  AS dp ON dp.principal_id = p.grantee_principal_id
WHERE   dp.name = N'app_role'
ORDER BY p.state_desc, p.permission_name;
GO

-- Check 2: act as the app user. Reading works; creating a table is refused.
-- What it does: from here on, act as the user library_app (the app) to test
-- its permissions. Only an administrator may do this; REVERT ends it.
EXECUTE AS USER = N'library_app';

-- What it does: shows who we are acting as, and counts the books it can read.
-- You will see: ActingAs = library_app and BooksVisible = 12.
SELECT USER_NAME() AS ActingAs, COUNT(*) AS BooksVisible FROM dbo.Books;

-- What it does: tries to create a table as library_app, which must be refused.
-- How it works: EXEC (N'...') runs the SQL written inside the text. TRY...CATCH
--   catches the error and shows it as a result row instead of a red message.
-- You will see: ErrorNumber 262, "CREATE TABLE permission denied ...".
BEGIN TRY
    EXEC (N'CREATE TABLE dbo.ShouldFail (Id INT);');
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
END CATCH;

-- What it does: stops acting as library_app; you are yourself again.
REVERT;   -- go back to being yourself
GO
