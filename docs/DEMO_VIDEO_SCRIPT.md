# Demo video plan (about 4 minutes 30 seconds)

The brief asks for a 3 to 5 minute video "showing the application working with data changing in the database".
So every time you change data in the app, switch to SSMS and show the change in the table.
Each member presents one part, so the lecturer sees that everyone took part.

## Before you record

- Run scripts `01` to `05` again so the data is clean (this deletes all test data). Start the back end (`npm run dev` in `backend`) and the front end (`npm run dev` in `frontend`).
- Open three windows: the browser on http://localhost:5173, SSMS connected to `LibraryDB`, and VS Code with the project.
- In SSMS open a query window with the checks below, so you only have to select one line and press F5.
- Zoom the browser and SSMS to 125-150 % so the text is readable in the video (in SSMS: Ctrl + mouse wheel in the editor).
- Turn on **Do not disturb** (click the clock in the taskbar) so no notification pops up.
- Never show the real password: open `backend/.env.example`, never `backend/.env`.

```sql
USE LibraryDB;
SELECT TOP (3) BookId, Title, Price, TotalCopies, AvailableCopies, UpdatedAt FROM dbo.Books ORDER BY BookId DESC;  -- after add / edit / delete
SELECT TOP (5) * FROM dbo.BookAudit ORDER BY AuditId DESC;                                                        -- the trigger's history
SELECT TOP (3) * FROM dbo.vw_LoanDetails ORDER BY LoanId DESC;                                                    -- after lending
SELECT BookId, Title, AvailableCopies FROM dbo.Books WHERE BookId = 2;                                            -- copies before/after lending
```

**How to record:** **Microsoft Clipchamp** (already installed) records the screen and your microphone together: **Record & create > Screen and camera** (or just Screen). The Windows 11 **Snipping Tool** also records the screen (Win+Shift+R; turn the microphone on in its toolbar).
Members can record their own parts separately; join the clips in Clipchamp, trim the pauses, and **Export** in 1080p.
Upload to **YouTube as Unlisted** (or Google Drive / OneDrive with "anyone with the link can view") and paste the link on the guide's cover page.

## The script

| Time | Who | On screen | What to say (in your own words) |
| --- | --- | --- | --- |
| 0:00-0:20 | Member 1 | the poster or the app's Books page | "We are Group 7. Our technology is Microsoft SQL Server 2025, a relational database. We built Library Manager: React in the browser, an Express API in Node.js, and SQL Server underneath." |
| 0:20-0:50 | Member 1 | SSMS: Object Explorer > LibraryDB > Tables, then the ER diagram (`docs/diagrams/er-diagram.png`) | "LibraryDB has five tables. One category has many books, and Loans links books and members. Every table has a primary key, the foreign keys link them, and CHECK and UNIQUE constraints protect the data." |
| 0:50-1:10 | Member 2 | VS Code: `backend/.env.example` (never the real `.env`), terminal with `npm run test:db` | "The API reads its connection settings from .env, which is not in GitHub; .env.example shows the same settings without the password. The test connects as library_app and reads the version and the number of books." |
| 1:10-1:45 | Member 2 | app: add a book; SSMS: run the first check | "I add a book. The API sends a parameterised INSERT. In SSMS the new row is there, with the id SQL Server created." |
| 1:45-2:10 | Member 2 | app: type in search, pick a category, tick Available only | "Search uses LIKE on title, author and ISBN, and the filters add WHERE conditions." |
| 2:10-2:40 | Member 3 | app: Edit the price, Save; SSMS: first and second checks | "I change the price. The UPDATE changed the row and set UpdatedAt, and the trigger wrote the old and new values into BookAudit." |
| 2:40-3:00 | Member 3 | app: Delete the new book; SSMS: first and second checks | "Delete removes the row; the audit table keeps a DELETE record." |
| 3:00-3:30 | Member 3 | app: Add book with an empty form; Categories: Delete "Databases" | "The API checks every field and shows clear messages. The database also refuses changes that break a rule: this category still has books, so the foreign key stops the delete." |
| 3:30-4:05 | Member 1 | Loans: lend book 2 to a member; SSMS: third and fourth checks; then Mark returned | "Lending runs the stored procedure usp_IssueBook. In one transaction it adds the loan and takes one copy off the shelf, so AvailableCopies went down by one. Returning it adds the copy back." |
| 4:05-4:30 | Member 1 | Report page | "The report reads the view vw_CategorySummary: books, copies, copies on loan and stock value by category. Thank you." |

Keep it under 5 minutes. If you go over, shorten the search part and the validation part first.
