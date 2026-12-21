/* =====================================================================
   07_query_examples.sql
   Practice script for the guide's DML and queries section.
   Run one numbered block at a time in SSMS (select it, press F5) and
   take a screenshot of the code and the Results grid.
   The script puts the data back as it was at the end.

   For beginners: a SELECT query reads data and never changes it.
     SELECT   which columns to show
     FROM     which table to read
     WHERE    which rows to keep
     ORDER BY how to sort the result
   Text values go in 'single quotes'. N'...' means Unicode text.
   ===================================================================== */

-- What it does: switches on two standard settings for this connection.
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- What it does: makes LibraryDB the current database.
USE LibraryDB;
GO

/* ---------- READ: SELECT ------------------------------------------- */

-- 1. Every column of every book
-- What it does: shows the whole Books table.
-- How it works: * means "all columns". With no WHERE, every row is returned.
-- You will see: 12 rows, one per book, with all 11 columns.
SELECT * FROM dbo.Books;

-- 2. Chosen columns, with column aliases
-- What it does: shows only three columns, with friendlier headings.
-- How it works: AS gives a column a new name in the result (an alias).
--   Square brackets [ ] allow spaces and symbols in that name.
-- You will see: 12 rows with the headings "Book title", Author, "Price (LKR)".
SELECT Title AS [Book title], Author, Price AS [Price (LKR)] FROM dbo.Books;

-- 3. Filter with WHERE, AND, OR and comparison operators
-- What it does: shows the books that cost 5,000 or more AND are either from
--   2015 or later OR in category 2 (Programming).
-- How it works: >= means "greater than or equal to". AND needs both sides to
--   be true; OR needs at least one. The brackets ( ) decide what goes together.
-- You will see: only the expensive books that also match the year or category.
SELECT Title, Price, PublishedYear
FROM   dbo.Books
WHERE  Price >= 5000 AND (PublishedYear >= 2015 OR CategoryId = 2);

-- 4. Pattern search with LIKE (% = any text, _ = one character)
-- What it does: finds books with "data" anywhere in the title.
-- How it works: '%data%' means "any text, then data, then any text".
--   This database ignores capitals, so it also finds "Database".
-- You will see: the two titles that contain "Database".
SELECT Title, Author FROM dbo.Books WHERE Title LIKE N'%data%';

-- 5. IN, BETWEEN and IS NULL
-- What it does: three small queries.
--   IN (1, 4):            books in category 1 OR category 4
--   BETWEEN 1900 AND 1999: books published from 1900 to 1999 (both included)
--   IS NULL:              members who have no phone number
-- Note: NULL means "no value", so you test it with IS NULL, never with = NULL.
-- You will see: three result grids.
SELECT Title, CategoryId FROM dbo.Books   WHERE CategoryId IN (1, 4);
SELECT Title, PublishedYear FROM dbo.Books WHERE PublishedYear BETWEEN 1900 AND 1999;
SELECT FullName, Email FROM dbo.Members  WHERE Phone IS NULL;

-- 6. Sorting with ORDER BY, and TOP
-- What it does: shows the 3 most expensive books.
-- How it works: ORDER BY Price DESC sorts from highest to lowest price
--   (DESC = descending; ASC, the default, = lowest first). TOP (3) keeps the
--   first 3 rows of that sorted list.
-- You will see: 3 rows, the dearest first.
SELECT TOP (3) Title, Price FROM dbo.Books ORDER BY Price DESC;

-- 7. Paging with OFFSET ... FETCH (page 2, 5 rows per page)
-- What it does: shows "page 2" of the book list, 5 books per page.
-- How it works: the books are sorted by title, OFFSET 5 ROWS skips the first
--   5 (page 1), and FETCH NEXT 5 ROWS ONLY returns the next 5. OFFSET needs ORDER BY.
-- You will see: books 6 to 10 in alphabetical order.
SELECT BookId, Title
FROM   dbo.Books
ORDER BY Title
OFFSET 5 ROWS FETCH NEXT 5 ROWS ONLY;

/* ---------- JOINS -------------------------------------------------- */
-- A JOIN combines rows from two tables that belong together, using the
-- matching key columns (here the foreign key and the primary key).

-- 8. INNER JOIN: each book with its category name
-- What it does: shows each book next to the NAME of its category.
-- How it works: Books stores only CategoryId. The JOIN finds the category row
--   whose CategoryId is the same (ON c.CategoryId = b.CategoryId) and takes
--   its Name. "AS b" and "AS c" are short nicknames for the two tables.
-- You will see: 12 rows: each title with words such as "Fiction".
SELECT b.Title, c.Name AS Category
FROM   dbo.Books      AS b
INNER JOIN dbo.Categories AS c ON c.CategoryId = b.CategoryId;

-- 9. Three tables: who borrowed what
-- What it does: shows every loan with the member's name and the book's title.
-- How it works: Loans holds only the two IDs; the two JOINs fetch the book
--   title and the member name. ORDER BY ... DESC puts the newest loan first.
-- You will see: 5 rows: member, book, loan date, due date, returned date.
SELECT m.FullName, b.Title, l.LoanDate, l.DueDate, l.ReturnedDate
FROM   dbo.Loans   AS l
JOIN   dbo.Books   AS b ON b.BookId   = l.BookId
JOIN   dbo.Members AS m ON m.MemberId = l.MemberId
ORDER BY l.LoanDate DESC;

-- 10. LEFT JOIN: members who have never borrowed a book
-- What it does: finds members with no loans at all.
-- How it works: a LEFT JOIN keeps EVERY member, even with no matching loan.
--   For those members the loan columns are NULL, so WHERE l.LoanId IS NULL
--   keeps exactly the members who never borrowed.
-- You will see: the member(s) with no loans (Dilan Wickramasinghe).
SELECT m.FullName
FROM   dbo.Members AS m
LEFT JOIN dbo.Loans AS l ON l.MemberId = m.MemberId
WHERE  l.LoanId IS NULL;

/* ---------- GROUPING AND AGGREGATES -------------------------------- */
-- Aggregate functions work on many rows and return one value:
--   COUNT = how many, SUM = total, AVG = average, MIN = smallest, MAX = largest.

-- 11. GROUP BY with COUNT, SUM, AVG, MIN and MAX
-- What it does: one summary row per category: how many books, total copies,
--   average price, oldest and newest publishing year.
-- How it works: GROUP BY c.Name puts all books of the same category in one
--   group; each aggregate is then worked out per group.
--   ORDER BY Books DESC sorts by the alias Books, largest first.
-- You will see: 5 rows, one per category.
SELECT  c.Name                AS Category,
        COUNT(*)              AS Books,
        SUM(b.TotalCopies)    AS Copies,
        AVG(b.Price)          AS AveragePrice,
        MIN(b.PublishedYear)  AS Oldest,
        MAX(b.PublishedYear)  AS Newest
FROM    dbo.Books AS b
JOIN    dbo.Categories AS c ON c.CategoryId = b.CategoryId
GROUP BY c.Name
ORDER BY Books DESC;

-- 12. HAVING filters groups (WHERE filters rows before grouping)
-- What it does: shows only the categories that have 3 or more books.
-- How it works: WHERE cannot use COUNT(*), because counting happens after the
--   rows are grouped. HAVING is the filter that runs on the groups.
-- You will see: the categories with at least 3 books.
SELECT  CategoryId, COUNT(*) AS Books
FROM    dbo.Books
GROUP BY CategoryId
HAVING  COUNT(*) >= 3;

-- 13. Subquery: books that cost more than the average
-- What it does: shows the books whose price is above the average price.
-- How it works: the query in brackets (a subquery) runs first and gives one
--   number, the average price; the outer query compares every book with it.
-- You will see: the books priced above the average of all 12.
SELECT Title, Price
FROM   dbo.Books
WHERE  Price > (SELECT AVG(Price) FROM dbo.Books);

-- 14. CTE (WITH) and a window function: the dearest book in each category
-- What it does: finds the most expensive book in each category.
-- How it works:
--   WITH Ranked AS (...) gives a temporary name, Ranked, to the result of the
--   query inside (a CTE, Common Table Expression).
--   RANK() OVER (PARTITION BY CategoryId ORDER BY Price DESC) numbers the books
--   1, 2, 3 ... inside each category, the dearest getting 1. Unlike GROUP BY,
--   this keeps every row.
--   The outer SELECT keeps only the books ranked 1.
-- You will see: one book per category (two if they tie on price).
WITH Ranked AS (
    SELECT  Title, CategoryId, Price,
            RANK() OVER (PARTITION BY CategoryId ORDER BY Price DESC) AS PriceRank
    FROM    dbo.Books
)
SELECT Title, CategoryId, Price FROM Ranked WHERE PriceRank = 1;

-- 15. CASE: label each book by price band
-- What it does: adds a computed column, PriceBand, with High, Medium or Low.
-- How it works: CASE checks each WHEN in order and uses the first one that is
--   true; ELSE is used when none is. It works like IF ... ELSE IF ... ELSE.
-- You will see: 12 rows: title, price and its band.
SELECT Title, Price,
       CASE WHEN Price >= 7000 THEN 'High'
            WHEN Price >= 3000 THEN 'Medium'
            ELSE 'Low'
       END AS PriceBand
FROM   dbo.Books;

-- 16. The views from script 03
-- What it does: reads the two views made in script 03, exactly like tables.
-- How it works: a view is a saved query. SQL Server runs the saved SELECT
--   each time you read the view, so it always shows the current data.
-- You will see: the summary per category, then every loan with its status.
SELECT * FROM dbo.vw_CategorySummary ORDER BY BookCount DESC;
SELECT * FROM dbo.vw_LoanDetails     ORDER BY LoanDate DESC;
GO

/* ---------- CHANGE DATA: INSERT, UPDATE, DELETE -------------------- */

-- 17. INSERT one row, and read back the new IDENTITY value
-- What it does: adds a practice member, then shows the ID SQL Server gave it.
-- How it works: we do not give MemberId; IDENTITY creates it. SCOPE_IDENTITY()
--   returns the ID made by our own INSERT just now.
-- You will see: "1 row affected", then NewMemberId (for example 6).
INSERT INTO dbo.Members (FullName, Email, Phone)
VALUES (N'Practice Member', 'practice.member@example.com', '0700000000');
SELECT SCOPE_IDENTITY() AS NewMemberId;

-- 18. UPDATE with OUTPUT: see the value before and after the change
-- What it does: changes the practice member's phone number and shows the
--   old and new values at the same time.
-- How it works: SET says the new value; WHERE picks the row to change.
--   OUTPUT returns the changed row: deleted.Phone is the value before,
--   inserted.Phone is the value after.
-- You will see: OldPhone 0700000000, NewPhone 0701111111.
UPDATE dbo.Members
SET    Phone = '0701111111'
OUTPUT deleted.Phone AS OldPhone, inserted.Phone AS NewPhone
WHERE  Email = 'practice.member@example.com';

-- 19. DELETE (always with a WHERE!)
-- What it does: removes the practice member again.
-- How it works: WHERE picks the row. A DELETE without WHERE would delete
--   EVERY member, so always check the WHERE before you run a DELETE.
-- You will see: "1 row affected".
DELETE FROM dbo.Members WHERE Email = 'practice.member@example.com';
GO

/* ---------- TRANSACTIONS ------------------------------------------- */
-- A transaction groups changes so that they are all saved (COMMIT) or all
-- undone (ROLLBACK). Until COMMIT, nothing is saved for good.

-- 20. ROLLBACK undoes everything since BEGIN TRANSACTION
-- What it does: doubles the prices of the Fiction books, shows them, then
--   undoes the change.
-- How it works: BEGIN TRANSACTION starts the group. The SELECT inside sees the
--   new prices. ROLLBACK TRANSACTION throws the change away.
-- You will see: two grids: doubled prices, then the original prices again.
BEGIN TRANSACTION;
    UPDATE dbo.Books SET Price = Price * 2 WHERE CategoryId = 3;
    SELECT Title, Price FROM dbo.Books WHERE CategoryId = 3;   -- doubled, inside the transaction
ROLLBACK TRANSACTION;
SELECT Title, Price FROM dbo.Books WHERE CategoryId = 3;       -- back to the old prices
GO

-- 21. All or nothing: the 2nd UPDATE breaks CK_Books_Copies,
--     so the 1st UPDATE is undone as well (atomicity).
-- What it does: shows that a transaction is "all or nothing".
-- How it works: the first UPDATE is fine on its own. The second tries to set
--   AvailableCopies to -1, which the CHECK constraint CK_Books_Copies refuses.
--   The error sends us to BEGIN CATCH, where ROLLBACK undoes the first UPDATE too.
--   @@TRANCOUNT > 0 means a transaction is still open.
-- You will see: error 547 with its message, then books 2 and 3 unchanged.
BEGIN TRY
    BEGIN TRANSACTION;
        UPDATE dbo.Books SET TotalCopies = TotalCopies + 1 WHERE BookId = 2;  -- fine on its own
        UPDATE dbo.Books SET AvailableCopies = -1          WHERE BookId = 3;  -- breaks the CHECK
    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
END CATCH;
SELECT BookId, TotalCopies, AvailableCopies FROM dbo.Books WHERE BookId IN (2, 3);
GO

/* ---------- STORED PROCEDURES AND THE TRIGGER ---------------------- */

-- 22. Lend book 2 to member 5 for 7 days, then return it
-- What it does: runs the two procedures from script 03, the same ones the app uses.
-- How it works:
--   EXEC runs a stored procedure; @BookId = 2 and so on are its inputs.
--   The SELECT after each EXEC shows that AvailableCopies went down by 1,
--   then back up.
--   DECLARE @LoanId ... = (SELECT MAX(LoanId) ...) stores the newest loan's id
--   for this book and member in a variable, to pass it to usp_ReturnBook.
-- You will see: the new LoanId, then AvailableCopies 2, then back to 3.
EXEC dbo.usp_IssueBook @BookId = 2, @MemberId = 5, @Days = 7;     -- returns the new LoanId
SELECT Title, TotalCopies, AvailableCopies FROM dbo.Books WHERE BookId = 2;

DECLARE @LoanId INT = (SELECT MAX(LoanId) FROM dbo.Loans WHERE BookId = 2 AND MemberId = 5);
EXEC dbo.usp_ReturnBook @LoanId = @LoanId;
SELECT Title, TotalCopies, AvailableCopies FROM dbo.Books WHERE BookId = 2;
GO

-- 23. A procedure refusing bad input with THROW
-- What it does: asks to lend a book to member 999, who does not exist.
-- How it works: the procedure checks the member first and stops with
--   THROW 50404; TRY...CATCH shows that error as a result row.
-- You will see: ErrorNumber 50404, ErrorMessage "Member not found."
BEGIN TRY
    EXEC dbo.usp_IssueBook @BookId = 2, @MemberId = 999;          -- no such member
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS ErrorNumber, ERROR_MESSAGE() AS ErrorMessage;
END CATCH;
GO

-- 24. The trigger wrote every change to Books into BookAudit
-- What it does: shows the 10 newest rows of the history table.
-- How it works: nobody wrote these rows by hand: the trigger trg_Books_Audit
--   added one for each change to Books (block 22 changed book 2 twice).
--   Changes that were rolled back (blocks 20 and 21) are not there, because
--   the trigger's rows were undone with them.
-- You will see: UPDATE rows with the old and new values and who made them.
SELECT TOP (10) * FROM dbo.BookAudit ORDER BY AuditId DESC;
GO
