# Library Manager: Express + React + Microsoft SQL Server

A small full-stack web application for **IT304061 Database Implementation, Group Assignment 2**.
A library keeps its **books**, **categories**, **members** and **loans** in **Microsoft SQL Server 2025**.
A **Node.js / Express** REST API talks to the database with the `mssql` driver, and a **React** front end calls the API.

| Feature (from the brief) | Where it is |
| --- | --- |
| Full CRUD on the main entity | Books page: add, list, edit, delete (`/api/books`) |
| At least two related tables | `Categories 1─* Books`, `Books 1─* Loans`, `Members 1─* Loans` |
| Search or filter | Books: search title/author/ISBN + category filter + "available only"; Members: search |
| One summary or report | Report page: titles, copies, on loan and stock value **by category** (view `vw_CategorySummary`) |
| Input validation and clear errors | Checked in the API (`validation.js`) and again by database constraints, with friendly messages (`errors.js`) |
| No passwords in the code | Settings live in `backend/.env` (ignored by Git); `backend/.env.example` has no secrets |
| Extra SQL Server features | Stored procedures with transactions, a trigger, a function, views, indexes, logins/roles, backup/restore |

---

## Contents

1. [Project structure](#project-structure)
2. [What you need](#what-you-need)
3. [Run the project from scratch](#run-the-project-from-scratch)
4. [The REST API](#the-rest-api)
5. [Common errors and how to fix them](#common-errors-and-how-to-fix-them)
6. [The assignment documents in docs/](#the-assignment-documents-in-docs)
7. [Screenshot guide: how to take every figure](#screenshot-guide-how-to-take-every-figure)

---

## Project structure

```
library-sqlserver-app/
├── database/                          SQL scripts, run them in SSMS in this order
│   ├── 01_create_database.sql         CREATE DATABASE LibraryDB
│   ├── 02_create_tables.sql           tables, keys, constraints, indexes (DDL)
│   ├── 03_views_procedures_triggers.sql  function, 2 views, 2 procedures, trigger
│   ├── 04_seed_data.sql               sample rows (DML)
│   ├── 05_security_app_login.sql      login, user, role, GRANT/DENY for the API
│   ├── 06_ddl_alter_drop_examples.sql practice: ALTER, rename, DROP, constraints
│   ├── 07_query_examples.sql          practice: SELECT, JOIN, GROUP BY, transactions
│   ├── 08_index_performance_demo.sql  practice: index vs no index, execution plans
│   └── 09_backup_restore.sql          practice: BACKUP, VERIFYONLY, RESTORE
├── backend/                           Express REST API (Node.js)
│   ├── .env.example                   copy to .env and fill in
│   ├── package.json
│   └── src/
│       ├── server.js                  starts the HTTP server
│       ├── app.js                     routes + error handling
│       ├── config.js                  reads .env, builds the connection config
│       ├── db.js                      the shared connection pool
│       ├── test-connection.js         npm run test:db
│       ├── validation.js              input checks
│       ├── errors.js                  SQL errors -> HTTP status + message
│       └── routes/                    books, categories, members, loans, reports
├── frontend/                          React app (Vite)
│   ├── vite.config.js                 /api is proxied to the API on port 5000
│   └── src/
│       ├── api.js                     fetch() wrapper used by every page
│       ├── App.jsx                    header, tabs, footer
│       └── pages/                     Books, Categories, Members, Loans, Report
└── docs/                              guide (Word), poster (PowerPoint), video script
```

## What you need

| Tool | Version used | Get it from |
| --- | --- | --- |
| Microsoft SQL Server | 2025 (17.0), Express or Developer edition | microsoft.com, search "SQL Server downloads" |
| SQL Server Management Studio (SSMS) | 21 or later | microsoft.com, search "download SSMS" |
| Node.js | 20 LTS or later (includes npm) | nodejs.org |
| Visual Studio Code | any recent | code.visualstudio.com |
| Git (to put the code on GitHub) | any recent | git-scm.com |

## Run the project from scratch

### Step 1. Prepare SQL Server (one time)

1. **Allow SQL logins.** In SSMS, right-click the server > **Properties** > **Security** > choose
   **SQL Server and Windows Authentication mode** > OK. Then right-click the server > **Restart**.
2. **Turn on TCP/IP.** Open **SQL Server 2025 Configuration Manager** (or press `Win+R` and run `SQLServerManager17.msc`).
   Go to **SQL Server Network Configuration > Protocols for SQLEXPRESS** (or MSSQLSERVER) > right-click **TCP/IP** > **Enable**.
3. **Use port 1433.** Double-click **TCP/IP** > **IP Addresses** > scroll to **IPAll**: empty **TCP Dynamic Ports**,
   set **TCP Port** to `1433` > OK.
4. Restart the service: **SQL Server Services** > right-click **SQL Server (SQLEXPRESS)** > **Restart**.

> In SSMS, when you connect, tick **Trust server certificate**. SSMS encrypts connections by default and your
> computer's SQL Server uses a self-signed certificate.

### Step 2. Create the database

Open each script in SSMS (**File > Open > File**) and press **F5**, in this order:

| Order | Script | What it does |
| --- | --- | --- |
| 1 | `01_create_database.sql` | creates `LibraryDB` (drops the old one first) |
| 2 | `02_create_tables.sql` | creates the 5 tables, constraints and indexes |
| 3 | `03_views_procedures_triggers.sql` | creates the function, views, procedures and trigger |
| 4 | `04_seed_data.sql` | adds the sample data |
| 5 | `05_security_app_login.sql` | **first change `CHANGE_ME_Str0ng!` to your own password**, then run it |

Or run all five from PowerShell with `sqlcmd` (as a Windows administrator of SQL Server):

```powershell
cd database
foreach ($f in '01_create_database','02_create_tables','03_views_procedures_triggers','04_seed_data','05_security_app_login') { sqlcmd -S "localhost,1433" -E -C -I -b -i "$f.sql" }
```

(If `sqlcmd` is not found, install it with `winget install sqlcmd`, or use SSMS.)
Scripts 06 to 09 are practice scripts for the guide: run them block by block when you take the screenshots.

### Step 3. Configure and start the back end

```powershell
cd backend
copy .env.example .env      # then open .env and put your password in DB_PASSWORD
npm install
npm run test:db             # must print "Connected to SQL Server!"
npm run dev                 # API on http://localhost:5000
```

Open http://localhost:5000/api/health: it shows the database name, the login and the SQL Server version.

What the settings in `.env` mean:

| Setting | Example | Meaning |
| --- | --- | --- |
| `DB_SERVER` | `localhost` | the computer that runs SQL Server |
| `DB_PORT` | `1433` | the TCP port SQL Server listens on (step 1.3) |
| `DB_INSTANCE` | *(empty)* | a named instance such as `SQLEXPRESS`; only needed if you do not use a fixed port (then the SQL Server Browser service must run) |
| `DB_NAME` | `LibraryDB` | the database to use |
| `DB_USER` / `DB_PASSWORD` | `library_app` / *yours* | the SQL login made by script 05 |
| `DB_ENCRYPT` | `true` | encrypt the connection |
| `DB_TRUST_SERVER_CERTIFICATE` | `true` | accept the self-signed certificate of a local server (development only) |

The same settings as one connection string:
`Server=localhost,1433;Database=LibraryDB;User Id=library_app;Password=...;Encrypt=true;TrustServerCertificate=true`

### Step 4. Start the front end

In a **second** terminal:

```powershell
cd frontend
npm install
npm run dev                 # open http://localhost:5173
```

Vite sends every `/api/...` request on to `http://localhost:5000`, so the browser needs no CORS settings.
If your API runs on another port, start Vite with that address in `API_URL`, for example
`$env:API_URL='http://localhost:5055'; npm run dev`.

### Optional: one server for everything

```powershell
cd frontend
npm run build               # makes frontend/dist
cd ../backend
npm start                   # http://localhost:5000 now serves the pages and the API
```

### Put it on GitHub

```powershell
git init
git add .
git commit -m "Library Manager: Express, React and SQL Server"
```

Then create an empty repository on GitHub and follow its "push an existing repository" commands.
`.gitignore` keeps `node_modules/`, `.env` and backups out of the repository. Share the repository with your lecturer.

## The REST API

| Method | Path | What it does | SQL it runs |
| --- | --- | --- | --- |
| GET | `/api/health` | proves the connection | `SELECT DB_NAME(), SUSER_SNAME(), SERVERPROPERTY('ProductVersion') ...` |
| GET | `/api/books?search=&categoryId=&available=true` | list, search, filter books | `SELECT ... FROM dbo.Books JOIN dbo.Categories ... WHERE ... LIKE @Search ...` |
| GET | `/api/books/:id` | one book | `SELECT ... WHERE b.BookId = @BookId` |
| POST | `/api/books` | add a book | `INSERT INTO dbo.Books ...; SELECT SCOPE_IDENTITY()` |
| PUT | `/api/books/:id` | change a book | `UPDATE dbo.Books SET ... WHERE BookId = @BookId` |
| DELETE | `/api/books/:id` | remove a book | `DELETE FROM dbo.Books WHERE BookId = @BookId` |
| GET, POST, PUT, DELETE | `/api/categories[/:id]` | CRUD for categories | `SELECT ... LEFT JOIN ... GROUP BY`, `INSERT`, `UPDATE`, `DELETE` |
| GET, POST, PUT, DELETE | `/api/members[/:id]?search=` | CRUD and search for members | `SELECT ... WHERE FullName LIKE @Search ...`, `INSERT`, `UPDATE`, `DELETE` |
| GET | `/api/loans?status=On loan\|Overdue\|Returned` | list loans | `SELECT ... FROM dbo.vw_LoanDetails` |
| POST | `/api/loans` | lend a book `{ bookId, memberId, days }` | `EXEC dbo.usp_IssueBook` (a transaction) |
| POST | `/api/loans/:id/return` | return a book | `EXEC dbo.usp_ReturnBook` (a transaction) |
| GET | `/api/reports/summary` | the report | `SELECT ... FROM dbo.vw_CategorySummary` + totals |

Every value is sent as a typed parameter (`request.input('Title', sql.NVarChar(200), title)`), never pasted into the
SQL text, so SQL injection is not possible. Errors come back as JSON, for example
`409 {"error":"Another book already has this ISBN."}` or
`400 {"error":"Please correct the highlighted fields.","fields":{"title":"Title is required."}}`.

## Common errors and how to fix them

| Error you see | Why | Fix |
| --- | --- | --- |
| `Login failed for user 'library_app'` | SQL logins are not allowed, wrong password, or the login does not exist | Step 1.1 (mixed mode + restart); check `DB_PASSWORD`; run script 05 |
| `Failed to connect to localhost:1433 - Could not connect` | TCP/IP is off, or SQL Server is not on port 1433 | Step 1.2 to 1.4, then restart the SQL Server service |
| `Port for SQLEXPRESS not found in localhost` | `DB_INSTANCE` is set but SQL Server Browser is not running | Empty `DB_INSTANCE` and use `DB_PORT=1433`, or start the SQL Server Browser service |
| `self-signed certificate` or `certificate chain ... not trusted` | encryption is on and the local certificate is self-signed | `DB_TRUST_SERVER_CERTIFICATE=true`; in SSMS tick **Trust server certificate** |
| `Cannot open database "LibraryDB" requested by the login` | the database or the user in it is missing | run scripts 01 to 05 again |
| `The SELECT permission was denied on the object ...` | the user is not in `app_role` | run script 05 again |
| `Missing DB_PASSWORD in backend/.env` | there is no `.env` file | `copy .env.example .env` in `backend`, then fill it in |
| `EADDRINUSE: address already in use :::5000` | another program uses port 5000 | set `PORT=5001` in `.env` and start Vite with `API_URL=http://localhost:5001` |
| The app shows "The API did not answer" | the back end is not running | start it: `cd backend`, `npm run dev` |
| `Cannot drop database "LibraryDB" because it is currently in use` | a query window or the API is using it | script 01 closes other connections; or close the other query windows |
| `Operating system error 5 (Access is denied)` during BACKUP | SQL Server may not write to that folder | give only a file name, as script 09 does: it goes to the default backup folder |

## The assignment documents in docs/

| File | What it is | What you do with it |
| --- | --- | --- |
| `docs/A2_Guide_SQLServer.docx` | the full technology guide, sections 1 to 11, with a grey box wherever a screenshot goes | paste each screenshot into its box, fill the yellow parts, update the table of contents, **File > Save as > PDF** as `<GroupName>_A2_Guide.pdf` |
| `docs/A2_Poster_SQLServer.pptx` | the A2 portrait poster | add the logo, your app screenshot and the GitHub QR code, then **File > Export > PDF** as `<GroupName>_A2_Poster.pdf` |
| `docs/DEMO_VIDEO_SCRIPT.md` | a 4-minute plan for the demo video | record it, upload it unlisted, put the link on the guide's cover page |
| `docs/diagrams/` | the architecture and ER diagrams used in the guide and poster | reuse them, or redraw them in your own style |

---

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

- **Figure 1.1: The SQL Server version and edition used in this guide (SELECT @@VERSION in SSMS)**  
  1. Open SSMS and connect to your server.
  2. Click New Query, type: SELECT @@VERSION AS Version, SERVERPROPERTY('Edition') AS Edition;
  3. Press F5 and capture the query and the Results grid.

  *Must show:* The version number (17.0...), the edition, and your Windows user name in the SSMS status bar.

### 4. Architecture and key terms

- **Figure 4.1: How a request travels from a client to the SQL Server Database Engine**  
  A diagram, not a screenshot: it is already in the guide (`docs/diagrams/architecture.png`). Keep it or redraw it.

- **Figure 4.2: Object Explorer: the instance, the four system databases and LibraryDB**  
  1. In SSMS Object Explorer, expand your server, then Databases, then System Databases.
  2. Capture the tree.

  *Must show:* master, model, msdb, tempdb and LibraryDB under one instance.

- **Figure 4.3: LibraryDB is stored as a data file (.mdf) and a log file (.ldf)**  
  1. Right-click LibraryDB > Properties > Files page.
  2. Or run the last SELECT in database/01_create_database.sql.
  3. Capture the file list with the paths.

  *Must show:* LibraryDB.mdf (ROWS) and LibraryDB_log.ldf (LOG) with their folder.

- **Figure 4.4: Entity-relationship diagram of the LibraryDB database**  
  A diagram, not a screenshot: it is already in the guide (`docs/diagrams/er-diagram.png`). Keep it or redraw it.

### 5. Installation and setup

- **Figure 5.1: The SQL Server downloads page with the free Express and Developer editions**  
  1. In your browser open microsoft.com and search "SQL Server downloads".
  2. Capture the page showing the Express and Developer download buttons.

  *Must show:* The page address and both free editions.

- **Figure 5.2: The SQL Server installer: choosing the installation type**  
  1. Run the downloaded installer (for example SQL2025-SSEI-Expr.exe).
  2. Capture the first screen with Basic, Custom and Download Media.

  *Must show:* The three installation types.

- **Figure 5.3: Feature selection: Database Engine Services**  
  1. Choose Custom, accept the licence, continue to Feature Selection.
  2. Capture the page with Database Engine Services ticked.

  *Must show:* The selected features and the instance root folder.

- **Figure 5.4: Instance configuration: the named instance SQLEXPRESS**  
  1. Continue to Instance Configuration.
  2. Capture it with Named instance = SQLEXPRESS (or Default instance for Developer).

  *Must show:* The instance name and Instance ID.

- **Figure 5.5: Database Engine configuration: mixed-mode authentication and the administrator**  
  1. On Database Engine Configuration choose Mixed Mode, type a strong sa password.
  2. Click Add Current User.
  3. Capture the page (the password is shown as dots).

  *Must show:* Mixed Mode selected and YOUR Windows user in the administrators list.

- **Figure 5.6: Installation finished: every feature succeeded**  
  1. Wait for the installer to finish.
  2. Capture the Complete page.

  *Must show:* Status "Succeeded" for each feature.

- **Figure 5.7: Installing SQL Server Management Studio (SSMS)**  
  1. Download SSMS from Microsoft (search "download SSMS").
  2. Run it and capture the installer when the install has finished.

  *Must show:* The SSMS version being installed.

- **Figure 5.8: Windows Services: SQL Server (SQLEXPRESS) is running**  
  1. Press Win+R, type services.msc, press Enter.
  2. Sort by Name and scroll to the SQL Server services.
  3. Capture them.

  *Must show:* SQL Server (SQLEXPRESS) with Status Running and Startup Type Automatic.

- **Figure 5.9: SQL Server Configuration Manager: TCP/IP enabled for SQLEXPRESS**  
  1. Open "SQL Server 2025 Configuration Manager" from the Start menu.
  2. Go to SQL Server Network Configuration > Protocols for SQLEXPRESS.
  3. Right-click TCP/IP > Enable, then capture the list.

  *Must show:* TCP/IP with Status Enabled.

- **Figure 5.10: TCP/IP properties: SQL Server listens on port 1433**  
  1. Double-click TCP/IP > IP Addresses tab, scroll to IPAll.
  2. Empty "TCP Dynamic Ports", set "TCP Port" to 1433, click OK.
  3. Capture the IPAll part, then restart the SQL Server (SQLEXPRESS) service.

  *Must show:* IPAll: TCP Dynamic Ports empty and TCP Port 1433.

- **Figure 5.11: Connecting with SSMS using Windows Authentication**  
  1. Open SSMS. In Connect to Server type the server name: localhost\SQLEXPRESS (or localhost for a default instance).
  2. Authentication: Windows Authentication. Tick Trust server certificate.
  3. Capture the dialog before you click Connect.

  *Must show:* The server name, the authentication type and your Windows user name.

- **Figure 5.12: SSMS connected: Object Explorer shows the server and its version**  
  1. After connecting, capture the Object Explorer panel.

  *Must show:* The server node with "(SQL Server 17.0...)" and your user name.

- **Figure 5.13: Server properties: SQL Server and Windows Authentication mode**  
  1. Right-click the server > Properties > Security page.
  2. Select "SQL Server and Windows Authentication mode", click OK.
  3. Capture the page, then restart the service (right-click the server > Restart).

  *Must show:* The mixed-mode option selected.

- **Figure 5.14: Connecting from the command line with sqlcmd**  
  1. Open Command Prompt or PowerShell.
  2. Run: sqlcmd -S localhost\SQLEXPRESS -E -C -Q "SELECT @@VERSION"
  3. Capture the window.

  *Must show:* The command and the version text it prints.

- **Figure 5.15: Creating the SQL login library_app in SSMS**  
  1. In Object Explorer expand Security, right-click Logins > New Login.
  2. Login name library_app, choose SQL Server authentication, type the password, untick "User must change password".
  3. Capture the General page before clicking OK.

  *Must show:* The login name and SQL Server authentication selected (password hidden).

- **Figure 5.16: Logging in as library_app to prove the new login works**  
  1. In SSMS click Connect > Database Engine.
  2. Choose SQL Server Authentication, login library_app and its password.
  3. Capture Object Explorer showing the second connection.

  *Must show:* A connection labelled "(... - library_app)".

### 6. DDL: defining data

- **Figure 6.1: Running 01_create_database.sql creates LibraryDB and its two files**  
  1. File > Open > File, open database/01_create_database.sql.
  2. Press F5.
  3. Capture the script and the Results grid.

  *Must show:* CREATE DATABASE in the script and the .mdf/.ldf rows in the results.

- **Figure 6.2: Running 02_create_tables.sql: the five tables and their columns**  
  1. Open database/02_create_tables.sql and press F5.
  2. Capture the end of the script and the column list in the Results grid.

  *Must show:* "Commands completed successfully" in Messages, and the column list.

- **Figure 6.3: Object Explorer: the tables of LibraryDB with the Books keys, constraints and indexes**  
  1. Right-click LibraryDB > Refresh, expand Tables.
  2. Expand dbo.Books > Columns, Keys, Constraints and Indexes.
  3. Capture the tree.

  *Must show:* PK_Books, FK_Books_Categories, the CK_ constraints and the IX_ indexes.

- **Figure 6.4: The database diagram drawn by SSMS from the foreign keys**  
  1. Expand LibraryDB, right-click Database Diagrams > New Database Diagram (click Yes if asked to add support).
  2. Add all five tables, arrange them, capture the diagram.
  3. If your SSMS has no Database Diagrams node, capture Figure 4.4 instead and say so in the text.

  *Must show:* The five tables with the relationship lines.

- **Figure 6.5: Constraints in action: SQL Server refuses four bad rows**  
  1. Open database/06_ddl_alter_drop_examples.sql.
  2. Select only block 11 (the four TRY...CATCH blocks) and press F5.
  3. Capture the four result grids.

  *Must show:* Errors 515 (NOT NULL), 2627 (UNIQUE) and 547 (CHECK and FOREIGN KEY).

- **Figure 6.6: CREATE TABLE and ALTER TABLE ... ADD: the Publishers table**  
  1. In 06_ddl_alter_drop_examples.sql run blocks 0, 1 and 2 (select them, F5).
  2. Refresh Tables, expand dbo.Publishers > Columns.
  3. Capture the code and the tree.

  *Must show:* The new Country column in Object Explorer.

- **Figure 6.7: ALTER COLUMN, new constraints and a new foreign key on Books**  
  1. Run blocks 3, 4, 5 and 6.
  2. Capture the code and the join result of block 6.

  *Must show:* Two books linked to "Sarasavi Publishers" with Country = Sri Lanka (the DEFAULT).

- **Figure 6.8: CREATE INDEX and sp_help: the structure of Publishers**  
  1. Run block 7.
  2. Capture the sp_help results (columns, identity, indexes, constraints).

  *Must show:* IX_Publishers_Country and the constraints listed by sp_help.

- **Figure 6.9: DROP TABLE is refused while a foreign key still points at the table**  
  1. Run block 8 (sp_rename).
  2. In a new query run: DROP TABLE dbo.Publishers;
  3. Capture the red error in Messages.

  *Must show:* Msg 3726: it is referenced by a FOREIGN KEY constraint.

- **Figure 6.10: Dropping the foreign key, the column and the table**  
  1. Run blocks 9 and 10.
  2. Capture the code and the check result.

  *Must show:* Both check values are NULL: Publishers and the PublisherId column are gone.

### 7. DML and queries

- **Figure 7.1: Running 04_seed_data.sql: INSERT of the sample rows**  
  1. Open database/04_seed_data.sql and press F5.
  2. Capture the script and the row counts.

  *Must show:* Categories 5, Books 12, Members 5, Loans 5.

- **Figure 7.2: SELECT with column aliases, WHERE, AND, OR and LIKE**  
  1. Open database/07_query_examples.sql.
  2. Select blocks 2, 3 and 4 and press F5.
  3. Capture the code and the result grids.

  *Must show:* The filtered rows for each query.

- **Figure 7.3: IN, BETWEEN and IS NULL**  
  1. Run block 5.
  2. Capture the code and the three result grids.

  *Must show:* Books in categories 1 and 4, books from 1900-1999, members with no phone.

- **Figure 7.4: ORDER BY with TOP, and paging with OFFSET ... FETCH**  
  1. Run blocks 6 and 7.
  2. Capture the code and both results.

  *Must show:* The three dearest books, then rows 6-10 in title order.

- **Figure 7.5: INNER JOIN of two tables and a three-table join**  
  1. Run blocks 8 and 9.
  2. Capture the code and both results.

  *Must show:* Each book with its category; each loan with member and book.

- **Figure 7.6: LEFT JOIN: members who have never borrowed a book**  
  1. Run block 10.
  2. Capture the code and the result.

  *Must show:* The member(s) with no loans.

- **Figure 7.7: GROUP BY with COUNT, SUM, AVG, MIN, MAX, and HAVING**  
  1. Run blocks 11 and 12.
  2. Capture the code and both results.

  *Must show:* One row per category, then only categories with 3 or more books.

- **Figure 7.8: A subquery, a CTE with a window function, and CASE**  
  1. Run blocks 13, 14 and 15.
  2. Capture the code and the results.

  *Must show:* Books above the average price; the dearest book per category; price bands.

- **Figure 7.9: INSERT, UPDATE with OUTPUT, and DELETE**  
  1. Run blocks 17, 18 and 19 together.
  2. Capture the code and the results.

  *Must show:* The new MemberId, the old and new phone numbers, and "1 row affected" for the DELETE.

- **Figure 7.10: A transaction undone with ROLLBACK**  
  1. Run block 20.
  2. Capture the code and both results.

  *Must show:* Prices doubled inside the transaction, then back to normal after ROLLBACK.

- **Figure 7.11: All or nothing: an error inside the transaction undoes both updates**  
  1. Run block 21.
  2. Capture the code, the error row and the final SELECT.

  *Must show:* Error 547 (CK_Books_Copies), and book 2 still has its old TotalCopies.

### 9. Extra operations

- **Figure 9.1: Without an index: SQL Server reads every page of PerfTest**  
  1. Open database/08_index_performance_demo.sql, press Ctrl+M (Include Actual Execution Plan).
  2. Run blocks 1 and 2.
  3. Capture the Messages tab with "logical reads".

  *Must show:* A large number of logical reads (about 2,900).

- **Figure 9.2: Execution plan without an index: Clustered Index Scan**  
  1. Click the Execution plan tab of block 2.
  2. Capture the plan.

  *Must show:* The Clustered Index Scan operator.

- **Figure 9.3: With the index: only a few logical reads**  
  1. Run block 3.
  2. Capture the Messages tab.

  *Must show:* Logical reads 2 or 3.

- **Figure 9.4: Execution plan with the index: Index Seek**  
  1. Click the Execution plan tab of block 3.
  2. Capture the plan.

  *Must show:* The Index Seek operator on IX_PerfTest_Code.

- **Figure 9.5: Running 03_views_procedures_triggers.sql and the Programmability folders**  
  1. Open database/03_views_procedures_triggers.sql and press F5.
  2. Refresh LibraryDB, expand Views, Programmability > Stored Procedures and Functions, and dbo.Books > Triggers.
  3. Capture the results grid and the tree.

  *Must show:* The 2 views, 2 procedures, 1 function and 1 trigger.

- **Figure 9.6: Querying the views vw_CategorySummary and vw_LoanDetails**  
  1. In 07_query_examples.sql run block 16.
  2. Capture the code and both results.

  *Must show:* Totals per category, and each loan with its Status and DaysOverdue.

- **Figure 9.7: The stored procedures usp_IssueBook and usp_ReturnBook**  
  1. Run block 22.
  2. Capture the code and the three results.

  *Must show:* The new LoanId, AvailableCopies one lower, then back after the return.

- **Figure 9.8: A stored procedure refusing bad input with THROW**  
  1. Run block 23.
  2. Capture the code and the result.

  *Must show:* Error 50404 "Member not found."

- **Figure 9.9: The trigger trg_Books_Audit recorded every change to Books**  
  1. Run block 24.
  2. Capture the code and the BookAudit rows.

  *Must show:* UPDATE rows with old and new values and ChangedBy.

- **Figure 9.10: Running 05_security_app_login.sql: user, role, GRANT, DENY and a refused CREATE TABLE**  
  1. Open database/05_security_app_login.sql (put your own password in it first) and press F5.
  2. Capture the three result grids.

  *Must show:* The GRANT and DENY rows, ActingAs = library_app, and error 262.

- **Figure 9.11: Login properties: library_app is a member of app_role in LibraryDB**  
  1. Security > Logins > right-click library_app > Properties > User Mapping.
  2. Click LibraryDB in the top list.
  3. Capture the page.

  *Must show:* LibraryDB ticked and app_role ticked in the role list.

- **Figure 9.12: BACKUP DATABASE and RESTORE VERIFYONLY**  
  1. Open database/09_backup_restore.sql, run blocks 1, 2 and 3.
  2. Capture the Messages tab.

  *Must show:* "BACKUP DATABASE successfully processed" and "The backup set on file 1 is valid."

- **Figure 9.13: Restoring the backup as LibraryDB_Restored**  
  1. Run blocks 4, 5 and 6, refresh Databases.
  2. Capture the results and Object Explorer.

  *Must show:* LibraryDB_Restored in the tree and the same Books count in both databases.

- **Figure 9.14: Backup history kept by SQL Server in msdb**  
  1. Run block 7.
  2. Capture the result.

  *Must show:* Your backup with its date, size and file path.

### 10. Connecting the application

- **Figure 10.1: The project folders and files in VS Code**  
  1. Open the project folder in VS Code (File > Open Folder).
  2. Expand database, backend/src, backend/src/routes, frontend/src and frontend/src/pages.
  3. Capture the Explorer panel.

  *Must show:* The folder tree, with your project name at the top.

- **Figure 10.2: The tools installed: Node.js, npm and VS Code**  
  1. Open a terminal in VS Code (Ctrl+`).
  2. Run: node -v, then npm -v, then code --version
  3. Capture the terminal.

  *Must show:* The three version numbers.

- **Figure 10.3: Installing the mssql driver, Express and dotenv with npm**  
  1. In the terminal: cd backend, then npm install
  2. (In a new project the command is: npm install express mssql dotenv)
  3. Capture the output and package.json with its dependencies.

  *Must show:* "added ... packages" and mssql in the dependencies.

- **Figure 10.4: The .env file holds the connection settings (password hidden)**  
  1. Copy backend/.env.example to backend/.env and fill in your values.
  2. Open .env in VS Code and cover the password before capturing (for example change it to ******** in the picture).
  3. Capture the file.

  *Must show:* DB_SERVER, DB_PORT, DB_NAME and DB_USER. Never show the real password.

- **Figure 10.5: config.js and db.js: the code that opens the connection pool**  
  1. Open backend/src/db.js in VS Code (and config.js beside it with split view).
  2. Capture the code.

  *Must show:* new sql.ConnectionPool(dbConfig).connect()

- **Figure 10.6: npm run test:db proves the connection works**  
  1. In the backend terminal run: npm run test:db
  2. Capture the output.

  *Must show:* "Connected to SQL Server!", the version line and login library_app.

- **Figure 10.7: Starting the API with npm run dev**  
  1. In the backend terminal run: npm run dev
  2. Capture the output.

  *Must show:* "Library API running on http://localhost:5000" and "Connected to SQL Server".

- **Figure 10.8: GET /api/health answered by the API with data from SQL Server**  
  1. In the browser open http://localhost:5000/api/health
  2. Capture the page.

  *Must show:* databaseName LibraryDB, loginName library_app, the version and edition.

- **Figure 10.9: CREATE: adding a book in the app (POST /api/books)**  
  1. Start the front end: in a second terminal run cd frontend, npm install, npm run dev.
  2. Open http://localhost:5173, fill in the Add a book form and click Add book.
  3. Capture the green message and the new row.

  *Must show:* "Added ..." and the new book in the table.

- **Figure 10.10: The new book in SQL Server, seen in SSMS**  
  1. In SSMS run: SELECT TOP (3) * FROM dbo.Books ORDER BY BookId DESC;
  2. Capture the result.

  *Must show:* The same book you added in the app.

- **Figure 10.11: READ: searching and filtering books (GET /api/books?search=...)**  
  1. Type a word in the search box and pick a category.
  2. Capture the filtered list.

  *Must show:* The search text, the category filter and the matching rows.

- **Figure 10.12: UPDATE: editing a book (PUT /api/books/:id)**  
  1. Click Edit on a book, change the price, click Save changes.
  2. Capture the message and the changed row.

  *Must show:* "Updated ..." and the new price.

- **Figure 10.13: DELETE: removing a book (DELETE /api/books/:id)**  
  1. Click Delete on the book you added, confirm.
  2. Capture the message.

  *Must show:* "Deleted ..." and the book gone from the list.

- **Figure 10.14: Input validation and clear error messages**  
  1. Click Add book with the form empty.
  2. Then, on Categories, click Delete on a category that has books.
  3. Capture both messages (two screenshots side by side is fine).

  *Must show:* The red field messages, and "This category still has books...".

- **Figure 10.15: BookAudit in SSMS: the trigger logged the app's changes**  
  1. In SSMS run: SELECT * FROM dbo.BookAudit ORDER BY AuditId DESC;
  2. Capture the result.

  *Must show:* INSERT, UPDATE and DELETE rows with ChangedBy = library_app.

- **Figure 10.16: api.js: the front end calls the back end with fetch**  
  1. Open frontend/src/api.js in VS Code.
  2. Capture the request() function.

  *Must show:* fetch(`/api${path}`, ...) and the JSON handling.

- **Figure 10.17: Browser DevTools: the POST request and the JSON answer**  
  1. Press F12 > Network tab, then add a book.
  2. Click the "books" request, open Payload, then Response.
  3. Capture the Network panel.

  *Must show:* POST /api/books, status 201 and the JSON body.

- **Figure 10.18: Loans: lending a book runs the stored procedure usp_IssueBook**  
  1. On the Loans page choose a book and a member, click Lend book.
  2. Capture the message and the loan list.

  *Must show:* "Lent ... Due back on ..." and the new row with status On loan.

- **Figure 10.19: Report: totals by category from the view vw_CategorySummary**  
  1. Open the Report page.
  2. Capture it.

  *Must show:* The table with the Total row.

- **Figure 10.20: Running the whole project: the back end and the front end in two terminals**  
  1. In VS Code split the terminal (two panes).
  2. Run npm run dev in backend and npm run dev in frontend.
  3. Capture both panes.

  *Must show:* Port 5000 for the API and http://localhost:5173 for Vite.

- **Figure 10.21: A common error and its fix**  
  1. Cause one of the errors in the README table on purpose (for example stop the SQL Server service, then run npm run test:db).
  2. Capture the error, fix it, capture the working run.

  *Must show:* The error message and the hint the test prints.

That is 75 screenshots and 2 diagrams.

"# database_implementation_group_project" 
