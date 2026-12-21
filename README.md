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

![The five tables of LibraryDB and how they are linked](docs/diagrams/er-diagram.png)

---

## Contents

1. [Project structure](#project-structure)
2. [What you need](#what-you-need)
3. [Run the project from scratch](#run-the-project-from-scratch)
4. [The REST API](#the-rest-api)
5. [Common errors and how to fix them](#common-errors-and-how-to-fix-them)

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
└── docs/diagrams/                     architecture and ER diagrams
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

Open each script in SSMS (**File > Open > File**) and press **F5**, in this order.
Every statement in the scripts has a plain-English comment above it (**What it does**, **How it works**, **You will see**), so read them as you go:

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
| The SQL Server service will not start: **error 10048** | another program already uses port 1433 (`netsh interface portproxy show all` and `Get-NetTCPConnection -LocalPort 1433` show which) | give SQL Server a free port in step 1.3 (we used `14330`) and set the same `DB_PORT` in `.env` |
| `Login failed ... configured for Integrated authentication only` (in the SQL Server error log) | SQL logins are switched off | Step 1.1: SQL Server and Windows Authentication mode, then restart the service |
| `Port for SQLEXPRESS not found in localhost` | `DB_INSTANCE` is set but SQL Server Browser is not running | Empty `DB_INSTANCE` and use `DB_PORT=1433`, or start the SQL Server Browser service |
| `self-signed certificate` or `certificate chain ... not trusted` | encryption is on and the local certificate is self-signed | `DB_TRUST_SERVER_CERTIFICATE=true`; in SSMS tick **Trust server certificate** |
| `Cannot open database "LibraryDB" requested by the login` | the database or the user in it is missing | run scripts 01 to 05 again |
| `The SELECT permission was denied on the object ...` | the user is not in `app_role` | run script 05 again |
| `Missing DB_PASSWORD in backend/.env` | there is no `.env` file | `copy .env.example .env` in `backend`, then fill it in |
| `EADDRINUSE: address already in use :::5000` | another program uses port 5000 | set `PORT=5001` in `.env` and start Vite with `API_URL=http://localhost:5001` |
| The app shows "The API did not answer" | the back end is not running | start it: `cd backend`, `npm run dev` |
| `Cannot drop database "LibraryDB" because it is currently in use` | a query window or the API is using it | script 01 closes other connections; or close the other query windows |
| `Operating system error 5 (Access is denied)` during BACKUP | SQL Server may not write to that folder | give only a file name, as script 09 does: it goes to the default backup folder |
