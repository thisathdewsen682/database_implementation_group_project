# Group notes: our assignment files and the screenshot guide

This file is for our group only. `lecturer-repo.gitignore` keeps it, the draft documents and the
`screenshot` folder out of the repository we show the lecturer (see the end of this file).

## Our assignment files (in this `docs` folder)

| File | What it is | What you do with it |
| --- | --- | --- |
| `A2_Guide_SQLServer.docx` | the full technology guide, sections 1 to 11, with every screenshot in place | fill the yellow parts, update the table of contents, **File > Save as > PDF** as `Group7_A2_Guide.pdf` |
| `A2_Poster_SQLServer.pptx` | the A2 portrait poster | add the logo, your app screenshot and the GitHub QR code, then **File > Export > PDF** as `Group7_A2_Poster.pdf` |
| `DEMO_VIDEO_SCRIPT.md` | a 4-minute plan for the demo video | record it, upload it unlisted, put the link on the guide's cover page |
| `diagrams/` | the architecture and ER diagrams used in the guide and poster | reuse them, or redraw them in your own style |

## Before you submit the guide

1. Replace every yellow placeholder in `A2_Guide_SQLServer.docx` with your own details: Member 3, the lecturer, the date, the demo video link and the GitHub link.
2. Read every section and change the wording into your own words. You must be able to explain everything in the viva.
3. Fill in Appendix A (who did what) and the last sentence of Appendix B (AI tools used) honestly.
4. Update the contents: right-click the table of contents > **Update Field** > **Update entire table**.
5. **File > Save As > PDF**, named `Group7_A2_Guide.pdf`.

## Screenshot guide: how to take every figure

The brief says screenshots must be **your own**, taken on **your group's computers**, and that copied screenshots get 0.
Every grey box in `docs/A2_Guide_SQLServer.docx` has a figure number. This list tells you how to take each one.

**How to take a good screenshot**

- Press **Win+Shift+S**, drag around the window, then paste (**Ctrl+V**) into the grey box in Word. Delete the grey box text.
- Capture the **whole window** when you can, so the title bar, your **Windows user name** and the database user show (the brief asks for this).
- Before you capture, zoom SSMS / VS Code to 100-125 % so the text is readable. In SSMS press **Ctrl+R** to show or hide the results pane.
- **Never show a password.** Cover it, or type it after you capture.
- Keep the caption under each picture as it is ("Figure 5.4: ..."): the numbers are referred to in the text.
- Take the installation screenshots (section 5) on a member's computer that does not have SQL Server yet. This also shows that every member took part.
- Save a copy of each picture as `fig-5-4.png` in a shared folder, so the poster and the video can reuse them.

### 1. Introduction

- [x] **Figure 1.1: The SQL Server version and edition used in this guide (SELECT @@VERSION in SSMS)** (done: `Figure 1.1.png`)  
  1. Open SSMS and connect to your server.
  2. Click New Query, type: SELECT @@VERSION AS Version, SERVERPROPERTY('Edition') AS Edition;
  3. Press F5 and capture the query and the Results grid.

  *Must show:* The version number (17.0...), the edition, and your Windows user name in the SSMS status bar.

### 4. Architecture and key terms

- [x] **Figure 4.1: How a request travels from a client to the SQL Server Database Engine**  
  A diagram, not a screenshot: it is already in the guide (`docs/diagrams/architecture.png`).

- [x] **Figure 4.2: LibraryDB is stored as a data file (.mdf) and a log file (.ldf)** (done: `Figure 4.2.png`)  
  1. Right-click LibraryDB > Properties > Files page.
  2. Or run the last SELECT in database/01_create_database.sql.
  3. Capture the file list with the paths.

  *Must show:* LibraryDB.mdf (ROWS) and LibraryDB_log.ldf (LOG) with their folder.

- [x] **Figure 4.3: Entity-relationship diagram of the LibraryDB database**  
  A diagram, not a screenshot: it is already in the guide (`docs/diagrams/er-diagram.png`).

### 5. Installation and setup

- [x] **Figure 5.1: The SQL Server downloads page with the free Express and Developer editions** (done: `Figure 5.1.png`)  
  1. In your browser open microsoft.com and search "SQL Server downloads".
  2. Capture the page showing the Express and Developer download buttons.

  *Must show:* The page address and both free editions.

- [x] **Figure 5.2: The SQL Server installer: (a) choosing the installation type, (b) a new, empty folder for the setup files** (done: `Figure 5.2a.png`, `Figure 5.2b.png`)  
  1. Run the downloaded installer (for example SQL2025-SSEI-Expr.exe).
  2. Capture the first screen with Basic, Custom and Download Media (a).
  3. Choose Custom and capture the next page with a new folder such as C:\SQL2025 as the media location (b).

  *Must show:* The three installation types, and the new setup-files folder.

- [x] **Figure 5.3: Feature selection: Database Engine Services** (done: `Figure 5.3.png`)  
  1. Choose Custom, accept the licence, continue to Feature Selection.
  2. Capture the page with Database Engine Services ticked.

  *Must show:* The selected features and the instance root folder.

- [x] **Figure 5.4: Instance configuration: the named instance SQLEXPRESS** (done: `Figure 5.4.png`)  
  1. Continue to Instance Configuration.
  2. Capture it with Named instance = SQLEXPRESS (or Default instance for Developer).

  *Must show:* The instance name and Instance ID.

- [x] **Figure 5.5: Database Engine configuration: the authentication mode and our Windows account as administrator** (done: `Figure 5.5.png`)  
  1. On Database Engine Configuration choose Mixed Mode, type a strong sa password.
  2. Click Add Current User.
  3. Capture the page (the password is shown as dots).

  *Must show:* Mixed Mode selected and YOUR Windows user in the administrators list.

- [x] **Figure 5.6: Installation finished: every feature succeeded** (done: `Figure 5.6.png`)  
  1. Wait for the installer to finish.
  2. Capture the Complete page.

  *Must show:* Status "Succeeded" for each feature.

- [x] **Figure 5.7: SQL Server Management Studio 22 is installed (Help > About)** (done: `Figure 5.7.png`)  
  1. Download SSMS from Microsoft (search "download SSMS") and run the installer with the default options.
  2. Open SSMS and click Help > About.
  3. Capture the window.

  *Must show:* The SSMS version (22.x) and its components.

- [x] **Figure 5.8: The SQL Server (SQLEXPRESS) service is running (Get-Service in PowerShell)** (done: `Figure 5.8.png`)  
  1. Open PowerShell.
  2. Run: Get-Service -DisplayName 'SQL Server*' | Select-Object Status, StartType, Name, DisplayName | Format-Table -AutoSize
  3. (Or press Win+R, type services.msc and find SQL Server (SQLEXPRESS).)
  4. Capture the window.

  *Must show:* SQL Server (SQLEXPRESS) with Status Running and StartType Automatic.

- [x] **Figure 5.9: SQL Server Configuration Manager: TCP/IP enabled for SQLEXPRESS** (done: `Figure 5.9.png`)  
  1. Open "SQL Server 2025 Configuration Manager" from the Start menu.
  2. Go to SQL Server Network Configuration > Protocols for SQLEXPRESS.
  3. Right-click TCP/IP > Enable, then capture the list.

  *Must show:* TCP/IP with Status Enabled.

- [x] **Figure 5.10: TCP/IP properties: SQL Server listens on a fixed port (14330 on our computer)** (done: `Figure 5.10.png`)  
  1. Double-click TCP/IP > IP Addresses tab, scroll to IPAll.
  2. Empty "TCP Dynamic Ports", set "TCP Port" to 1433, or another free port if 1433 is taken (we used 14330), click OK.
  3. Capture the IPAll part, then restart the SQL Server (SQLEXPRESS) service.

  *Must show:* IPAll: TCP Dynamic Ports empty and the TCP Port you chose.

- [x] **Figure 5.11: Connecting with SSMS using Windows Authentication** (done: `Figure 5.11.png`)  
  1. Open SSMS. In Connect to Server type the server name: localhost\SQLEXPRESS (or localhost for a default instance).
  2. Authentication: Windows Authentication. Tick Trust server certificate.
  3. Capture the dialog before you click Connect.

  *Must show:* The server name, the authentication type and your Windows user name.

- [x] **Figure 5.12: SSMS connected: Object Explorer shows the server and its version** (done: `Figure 5.12.png`)  
  1. After connecting, capture the Object Explorer panel.

  *Must show:* The server node with "(SQL Server 17.0...)" and your user name.

- [x] **Figure 5.13: Server properties: SQL Server and Windows Authentication mode** (done: `Figure 5.13.png`)  
  1. Right-click the server > Properties > Security page.
  2. Select "SQL Server and Windows Authentication mode", click OK.
  3. Capture the page, then restart the service (right-click the server > Restart).

  *Must show:* The mixed-mode option selected.

- [x] **Figure 5.14: Connecting from the command line with sqlcmd** (done: `Figure 5.14.png`)  
  1. Open PowerShell. sqlcmd comes with SQL Server 2025; if it is missing, install it with: winget install sqlcmd
  2. Run: sqlcmd -S "localhost,14330" -E -C -h -1 -Q "SELECT @@VERSION" (use your own port).
  3. Then: sqlcmd -S "localhost,14330" -E -C -d LibraryDB -W -Q "SELECT SUSER_SNAME() AS LoginName, COUNT(*) AS Books FROM dbo.Books"
  4. Capture the window.

  *Must show:* The version text, your Windows login and the number of books.

- [x] **Figure 5.15: Creating the SQL login library_app in SSMS** (done: `Figure 5.15.png`)  
  1. In Object Explorer expand Security, right-click Logins > New Login.
  2. Login name library_app, choose SQL Server authentication, type the password, untick "User must change password".
  3. Capture the General page before clicking OK.

  *Must show:* The login name and SQL Server authentication selected (password hidden).

### 6. DDL: defining data

- [x] **Figure 6.1: Running 01_create_database.sql creates LibraryDB and its two files** (done: `Figure 6.1.png`)  
  1. File > Open > File, open database/01_create_database.sql.
  2. Press F5.
  3. Capture the script and the Results grid.

  *Must show:* CREATE DATABASE in the script and the .mdf/.ldf rows in the results.

- [x] **Figure 6.2: Running 02_create_tables.sql: the five tables and their columns** (done: `Figure 6.2.png`)  
  1. Open database/02_create_tables.sql and press F5.
  2. Capture the end of the script and the column list in the Results grid.

  *Must show:* "Commands completed successfully" in Messages, and the column list.

- [x] **Figure 6.3: Object Explorer: the tables of LibraryDB with the Books keys, constraints and indexes** (done: `Figure 6.3.png`)  
  1. Right-click LibraryDB > Refresh, expand Tables.
  2. Expand dbo.Books > Columns, Keys, Constraints and Indexes.
  3. Capture the tree.

  *Must show:* PK_Books, FK_Books_Categories, the CK_ constraints and the IX_ indexes.

- [x] **Figure 6.4: The database diagram drawn by SSMS from the foreign keys** (done: `Figure 6.4.png`)  
  1. Expand LibraryDB, right-click Database Diagrams > New Database Diagram (click Yes if asked to add support).
  2. Add all five tables, arrange them, capture the diagram.
  3. If your SSMS has no Database Diagrams node, capture Figure 4.3 instead and say so in the text.

  *Must show:* The five tables with the relationship lines.

- [x] **Figure 6.5: Constraints in action: SQL Server refuses four bad rows** (done: `Figure 6.5.png`)  
  1. Open database/06_ddl_alter_drop_examples.sql.
  2. Select only block 11 (the four TRY...CATCH blocks) and press F5.
  3. Capture the four result grids.

  *Must show:* Errors 515 (NOT NULL), 2627 (UNIQUE) and 547 (CHECK and FOREIGN KEY).

- [x] **Figure 6.6: CREATE TABLE and ALTER TABLE ... ADD: the Publishers table** (done: `Figure 6.6.png`)  
  1. In 06_ddl_alter_drop_examples.sql run blocks 0, 1 and 2 (select them, F5).
  2. Refresh Tables, expand dbo.Publishers > Columns.
  3. Capture the code and the tree.

  *Must show:* The new Country column in Object Explorer.

- [x] **Figure 6.7: ALTER COLUMN, new constraints and a new foreign key on Books** (done: `Figure 6.7.png`)  
  1. Run blocks 3, 4, 5 and 6.
  2. Capture the code and the join result of block 6.

  *Must show:* Two books linked to "Sarasavi Publishers" with Country = Sri Lanka (the DEFAULT).

- [x] **Figure 6.8: CREATE INDEX and sp_help: the structure of Publishers** (done: `Figure 6.8.png`)  
  1. Run block 7.
  2. Capture the sp_help results (columns, identity, indexes, constraints).

  *Must show:* IX_Publishers_Country and the constraints listed by sp_help.

- [x] **Figure 6.9: DROP TABLE is refused while a foreign key still points at the table** (done: `Figure 6.9.png`)  
  1. Run block 8 (sp_rename).
  2. In a new query run: DROP TABLE dbo.Publishers;
  3. Capture the red error in Messages.

  *Must show:* Msg 3726: it is referenced by a FOREIGN KEY constraint.

- [x] **Figure 6.10: Dropping the foreign key, the column and the table** (done: `Figure 6.10.png`)  
  1. Run blocks 9 and 10.
  2. Capture the code and the check result.

  *Must show:* Both check values are NULL: Publishers and the PublisherId column are gone.

### 7. DML and queries

- [x] **Figure 7.1: Running 04_seed_data.sql: INSERT of the sample rows** (done: `Figure 7.1.png`)  
  1. Open database/04_seed_data.sql and press F5.
  2. Capture the script and the row counts.

  *Must show:* Categories 5, Books 12, Members 5, Loans 5.

- [x] **Figure 7.2: SELECT with column aliases, WHERE, AND, OR and LIKE** (done: `Figure 7.2.png`)  
  1. Open database/07_query_examples.sql.
  2. Select blocks 2, 3 and 4 and press F5.
  3. Capture the code and the result grids.

  *Must show:* The filtered rows for each query.

- [x] **Figure 7.3: IN, BETWEEN and IS NULL** (done: `Figure 7.3.png`)  
  1. Run block 5.
  2. Capture the code and the three result grids.

  *Must show:* Books in categories 1 and 4, books from 1900-1999, members with no phone.

- [x] **Figure 7.4: ORDER BY with TOP, and paging with OFFSET ... FETCH** (done: `Figure 7.4.png`)  
  1. Run blocks 6 and 7.
  2. Capture the code and both results.

  *Must show:* The three dearest books, then rows 6-10 in title order.

- [x] **Figure 7.5: INNER JOIN of two tables and a three-table join** (done: `Figure 7.5.png`)  
  1. Run blocks 8 and 9.
  2. Capture the code and both results.

  *Must show:* Each book with its category; each loan with member and book.

- [x] **Figure 7.6: LEFT JOIN: members who have never borrowed a book** (done: `Figure 7.6.png`)  
  1. Run block 10.
  2. Capture the code and the result.

  *Must show:* The member(s) with no loans.

- [x] **Figure 7.7: GROUP BY with COUNT, SUM, AVG, MIN, MAX, and HAVING** (done: `Figure 7.7.png`)  
  1. Run blocks 11 and 12.
  2. Capture the code and both results.

  *Must show:* One row per category, then only categories with 3 or more books.

- [x] **Figure 7.8: A subquery, a CTE with a window function, and CASE** (done: `Figure 7.8.png`)  
  1. Run blocks 13, 14 and 15.
  2. Capture the code and the results.

  *Must show:* Books above the average price; the dearest book per category; price bands.

- [x] **Figure 7.9: INSERT, UPDATE with OUTPUT, and DELETE** (done: `Figure 7.9.png`)  
  1. Run blocks 17, 18 and 19 together.
  2. Capture the code and the results.

  *Must show:* The new MemberId, the old and new phone numbers, and "1 row affected" for the DELETE.

- [x] **Figure 7.10: A transaction undone with ROLLBACK** (done: `Figure 7.10.png`)  
  1. Run block 20.
  2. Capture the code and both results.

  *Must show:* Prices doubled inside the transaction, then back to normal after ROLLBACK.

- [x] **Figure 7.11: All or nothing: an error inside the transaction undoes both updates** (done: `Figure 7.11.png`)  
  1. Run block 21.
  2. Capture the code, the error row and the final SELECT.

  *Must show:* Error 547 (CK_Books_Copies), and book 2 still has its old TotalCopies.

### 9. Extra operations

- [x] **Figure 9.1: Without an index: SQL Server reads every page of PerfTest** (done: `Figure 9.1.png`)  
  1. Open database/08_index_performance_demo.sql, press Ctrl+M (Include Actual Execution Plan).
  2. Run blocks 1 and 2.
  3. Capture the Messages tab with "logical reads".

  *Must show:* A large number of logical reads (about 2,900).

- [x] **Figure 9.2: Execution plan without an index: Clustered Index Scan** (done: `Figure 9.2.png`)  
  1. Click the Execution plan tab of block 2.
  2. Capture the plan.

  *Must show:* The Clustered Index Scan operator.

- [x] **Figure 9.3: With the index: only a few logical reads** (done: `Figure 9.3.png`)  
  1. Run block 3.
  2. Capture the Messages tab.

  *Must show:* Logical reads 2 or 3.

- [x] **Figure 9.4: Execution plan with the index: Index Seek** (done: `Figure 9.4.png`)  
  1. Click the Execution plan tab of block 3.
  2. Capture the plan.

  *Must show:* The Index Seek operator on IX_PerfTest_Code.

- [x] **Figure 9.5: Running 03_views_procedures_triggers.sql and the Programmability folders** (done: `Figure 9.5.png`)  
  1. Open database/03_views_procedures_triggers.sql and press F5.
  2. Refresh LibraryDB, expand Views, Programmability > Stored Procedures and Functions, and dbo.Books > Triggers.
  3. Capture the results grid and the tree.

  *Must show:* The 2 views, 2 procedures, 1 function and 1 trigger.

- [x] **Figure 9.6: Querying the views vw_CategorySummary and vw_LoanDetails** (done: `Figure 9.6.png`)  
  1. In 07_query_examples.sql run block 16.
  2. Capture the code and both results.

  *Must show:* Totals per category, and each loan with its Status and DaysOverdue.

- [x] **Figure 9.7: The stored procedures usp_IssueBook and usp_ReturnBook** (done: `Figure 9.7.png`)  
  1. Run block 22.
  2. Capture the code and the three results.

  *Must show:* The new LoanId, AvailableCopies one lower, then back after the return.

- [x] **Figure 9.8: A stored procedure refusing bad input with THROW** (done: `Figure 9.8.png`)  
  1. Run block 23.
  2. Capture the code and the result.

  *Must show:* Error 50404 "Member not found."

- [x] **Figure 9.9: The trigger trg_Books_Audit recorded every change to Books** (done: `Figure 9.9.png`)  
  1. Run block 24.
  2. Capture the code and the BookAudit rows.

  *Must show:* UPDATE rows with old and new values and ChangedBy.

- [x] **Figure 9.10: Running 05_security_app_login.sql: user, role, GRANT, DENY and a refused CREATE TABLE** (done: `Figure 9.10.png`)  
  1. Open database/05_security_app_login.sql (put your own password in it first) and press F5.
  2. Capture the three result grids.

  *Must show:* The GRANT and DENY rows, ActingAs = library_app, and error 262.

- [x] **Figure 9.11: Login properties: library_app is a member of app_role in LibraryDB** (done: `Figure 9.11.png`)  
  1. Security > Logins > right-click library_app > Properties > User Mapping.
  2. Click LibraryDB in the top list.
  3. Capture the page.

  *Must show:* LibraryDB ticked and app_role ticked in the role list.

### 10. Connecting the application

- [x] **Figure 10.1: The project folders and files in VS Code: (a) the back end and the SQL scripts, (b) the front end** (done: `Figure 10.1a.png`, `Figure 10.1b.png`)  
  1. Open the project folder in VS Code (File > Open Folder).
  2. (a) Expand backend, backend/src, backend/src/routes and database, and capture the Explorer panel.
  3. (b) Collapse them, expand frontend, frontend/src and frontend/src/pages, and capture it again.

  *Must show:* The folder tree, with your project name at the top.

- [x] **Figure 10.2: The tools installed: Node.js, npm and VS Code** (done: `Figure 10.2.png`)  
  1. Open a terminal in VS Code (Ctrl+`).
  2. Run: node -v, then npm -v, then code --version
  3. Capture the terminal.

  *Must show:* The three version numbers.

- [x] **Figure 10.3: Installing the mssql driver, Express and dotenv with npm** (done: `Figure 10.3.png`)  
  1. In the terminal: cd backend, then npm install
  2. (In a new project the command is: npm install express mssql dotenv)
  3. Capture the output and package.json with its dependencies.

  *Must show:* "added ... packages" and mssql in the dependencies.

- [x] **Figure 10.4: backend/.env.example: the connection settings the API reads (your real .env has the same keys and your password)** (done: `Figure 10.4.png`)  
  1. Open backend/.env.example in VS Code. Never capture the real .env: it holds your password.
  2. Capture the file.

  *Must show:* DB_SERVER, DB_PORT, DB_NAME, DB_USER and the password placeholder.

- [x] **Figure 10.5: db.js: the code that opens the connection pool (its settings come from config.js)** (done: `Figure 10.5.png`)  
  1. Open backend/src/db.js in VS Code.
  2. Capture the code.

  *Must show:* new sql.ConnectionPool(dbConfig).connect()

- [x] **Figure 10.6: npm run test:db proves the connection works** (done: `Figure 10.6.png`)  
  1. In the backend terminal run: npm run test:db
  2. Capture the output.

  *Must show:* "Connected to SQL Server!", the version line and login library_app.

- [x] **Figure 10.7: Starting the API with npm run dev** (done: `Figure 10.7.png`)  
  1. In the backend terminal run: npm run dev
  2. Capture the output.

  *Must show:* "Library API running on http://localhost:5000" and "Connected to SQL Server".

- [x] **Figure 10.8: GET /api/health answered by the API with data from SQL Server** (done: `Figure 10.8.png`)  
  1. In the browser open http://localhost:5000/api/health
  2. Capture the page.

  *Must show:* databaseName LibraryDB, loginName library_app, the version and edition.

- [x] **Figure 10.9: CREATE: adding a book in the app (POST /api/books)** (done: `Figure 10.9.png`)  
  1. Start the front end: in a second terminal run cd frontend, npm install, npm run dev.
  2. Open http://localhost:5173, fill in the Add a book form and click Add book.
  3. Capture the green message and the new row.

  *Must show:* "Added ..." and the new book in the table.

- [x] **Figure 10.10: READ: searching and filtering books (GET /api/books?search=...)** (done: `Figure 10.10.png`)  
  1. Type a word in the search box and pick a category.
  2. Capture the filtered list.

  *Must show:* The search text, the category filter and the matching rows.

- [x] **Figure 10.11: UPDATE: editing a book (PUT /api/books/:id)** (done: `Figure 10.11.png`)  
  1. Click Edit on a book, change the price, click Save changes.
  2. Capture the message and the changed row.

  *Must show:* "Updated ..." and the new price.

- [x] **Figure 10.12: DELETE: removing a book (DELETE /api/books/:id)** (done: `Figure 10.12.png`)  
  1. Click Delete on the book you added, confirm.
  2. Capture the message.

  *Must show:* "Deleted ..." and the book gone from the list.

- [x] **Figure 10.13: Input validation and clear error messages** (done: `Figure 10.13a.png`, `Figure 10.13b.png`)  
  1. Click Add book with the form empty.
  2. Then, on Categories, click Delete on a category that has books.
  3. Capture both messages (two screenshots side by side is fine).

  *Must show:* The red field messages, and "This category still has books...".

- [x] **Figure 10.14: api.js: the front end calls the back end with fetch** (done: `Figure 10.14.png`)  
  1. Open frontend/src/api.js in VS Code.
  2. Capture the request() function.

  *Must show:* fetch(`/api${path}`, ...) and the JSON handling.

- [x] **Figure 10.15: Loans: lending a book runs the stored procedure usp_IssueBook** (done: `Figure 10.15.png`)  
  1. On the Loans page choose a book and a member, click Lend book.
  2. Capture the message and the loan list.

  *Must show:* "Lent ... Due back on ..." and the new row with status On loan.

- [x] **Figure 10.16: Report: totals by category from the view vw_CategorySummary** (done: `Figure 10.16.png`)  
  1. Open the Report page.
  2. Capture it.

  *Must show:* The table with the Total row.

- [x] **Figure 10.17: A common error and its fix** (done: `Figure 10.17.png`)  
  1. Cause one of the errors in the README table on purpose (for example stop the SQL Server service, then run npm run test:db).
  2. Capture the error, fix it, capture the working run.

  *Must show:* The error message and the hint the test prints.

**66 of 66 screenshots are done; 0 still to take.** Save each one in the `screenshot` folder as `Figure 6.1.png` (two pictures for one figure: `Figure 10.13a.png`, `Figure 10.13b.png`).


## Making the repository for the lecturer

The normal `.gitignore` keeps out only secrets and generated files. For the repository the lecturer sees,
use `lecturer-repo.gitignore` instead: it also leaves out our drafts, raw screenshots and these notes.

```powershell
cd D:\WORK\library-sqlserver-app
copy lecturer-repo.gitignore .gitignore
git init
git add .
git status
git commit -m "Library Manager: Express, React and SQL Server"
```

Check the `git status` list before you commit: no `screenshot`, `.docx`, `.pptx`, `DEMO_VIDEO_SCRIPT.md`,
`SCREENSHOT_GUIDE.md` or `.env` should appear. Then create an empty repository on GitHub and run the two
"push an existing repository" commands GitHub shows you.
