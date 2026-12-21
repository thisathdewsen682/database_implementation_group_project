/* =====================================================================
   03_views_procedures_triggers.sql
   Programmability: one function, two views, two stored procedures
   and one trigger.
   CREATE OR ALTER (SQL Server 2016 SP1 and later) creates the object,
   or replaces it if it already exists, so this script can be run again.

   Words used below
   - Function: a small saved program that RETURNS a value; you use it
     inside a query, like a built-in function such as LEN() or GETDATE().
   - View: a saved SELECT query. You read it like a table.
   - Stored procedure: a saved program with inputs (parameters). You run
     it with EXEC. It can change data and use transactions.
   - Trigger: code that runs by itself after an INSERT, UPDATE or DELETE.
   - Variable: a named box that holds one value, written @Name.
   - Transaction: a group of changes that all succeed or all fail together.
   ===================================================================== */

-- What it does: switches on two standard settings for this connection.
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- What it does: makes LibraryDB the current database.
USE LibraryDB;
GO

/* ---------- Scalar function: how many days late is a loan? ---------- */
-- What it does: creates a function that answers "how many days late is this loan?".
-- How it works: it takes two dates (the due date and the returned date) and
--   RETURNS one whole number (INT). If the book is not back yet, it compares
--   the due date with today. It returns 0 when the loan is not late.
-- Example: dbo.fn_DaysOverdue('2026-12-05', NULL) run on 2026-12-21 gives 16.
CREATE OR ALTER FUNCTION dbo.fn_DaysOverdue (@DueDate DATE, @ReturnedDate DATE)
RETURNS INT
AS
BEGIN
    -- A book that is still out is compared with today.
    -- COALESCE(a, b) gives a, or b when a is NULL: the returned date, or today.
    DECLARE @EndDate DATE = COALESCE(@ReturnedDate, CAST(SYSDATETIME() AS DATE));

    -- CASE works like IF: when the end date is after the due date, count the
    -- days between them with DATEDIFF(DAY, ...); otherwise the answer is 0.
    RETURN CASE WHEN @EndDate > @DueDate
                THEN DATEDIFF(DAY, @DueDate, @EndDate)
                ELSE 0
           END;
END;
GO

/* ---------- View: one summary row per category (used by the report) - */
-- What it does: creates a view (a saved query) with one summary row per
--   category: how many titles, copies, copies on loan, and the stock value.
--   The app's Report page simply reads this view.
-- How it works:
--   LEFT JOIN keeps every category, even one with no books yet.
--   GROUP BY puts the rows of each category together, and COUNT() and SUM()
--   add them up per group. COALESCE(..., 0) shows 0 instead of NULL for an
--   empty category.
CREATE OR ALTER VIEW dbo.vw_CategorySummary
AS
SELECT  c.CategoryId,
        c.Name                                      AS CategoryName,
        COUNT(b.BookId)                             AS BookCount,
        COALESCE(SUM(b.TotalCopies), 0)             AS TotalCopies,
        COALESCE(SUM(b.AvailableCopies), 0)         AS AvailableCopies,
        COALESCE(SUM(b.TotalCopies - b.AvailableCopies), 0) AS CopiesOnLoan,
        COALESCE(SUM(b.Price * b.TotalCopies), 0)   AS StockValue
FROM        dbo.Categories AS c
LEFT JOIN   dbo.Books      AS b ON b.CategoryId = c.CategoryId   -- LEFT: keep empty categories
GROUP BY    c.CategoryId, c.Name;
GO

/* ---------- View: loans with the book title and member name --------- */
-- What it does: creates a view that shows each loan with the book's title,
--   the member's name, how many days it is late, and a Status word.
--   The app's Loans page reads this view.
-- How it works:
--   JOIN (an INNER JOIN) matches each loan to its book and its member.
--   "AS l", "AS b", "AS m" are short nicknames (aliases) for the tables.
--   CASE picks the status: Returned if it has a returned date, Overdue if
--   the due date has passed, otherwise On loan.
CREATE OR ALTER VIEW dbo.vw_LoanDetails
AS
SELECT  l.LoanId,
        l.BookId,
        b.Title,
        l.MemberId,
        m.FullName                                  AS MemberName,
        l.LoanDate,
        l.DueDate,
        l.ReturnedDate,
        dbo.fn_DaysOverdue(l.DueDate, l.ReturnedDate) AS DaysOverdue,
        CASE WHEN l.ReturnedDate IS NOT NULL                 THEN 'Returned'
             WHEN l.DueDate < CAST(SYSDATETIME() AS DATE)    THEN 'Overdue'
             ELSE 'On loan'
        END                                         AS Status
FROM    dbo.Loans   AS l
JOIN    dbo.Books   AS b ON b.BookId   = l.BookId
JOIN    dbo.Members AS m ON m.MemberId = l.MemberId;
GO

/* ---------- Stored procedure: lend a book (a transaction) -----------
   Two changes must happen together or not at all:
     1. add a row to Loans
     2. take one copy away from Books.AvailableCopies
   Error numbers 504xx are our own: the API turns 50400 into HTTP 400,
   50404 into 404 and 50409 into 409.
   -------------------------------------------------------------------- */
-- What it does: creates the procedure the app runs when a book is lent.
-- How to use it: EXEC dbo.usp_IssueBook @BookId = 2, @MemberId = 5, @Days = 14;
-- Inputs: which book, which member, and the loan period in days (14 if left out).
CREATE OR ALTER PROCEDURE dbo.usp_IssueBook
    @BookId   INT,
    @MemberId INT,
    @Days     INT = 14          -- default loan period
AS
BEGIN
    SET NOCOUNT ON;     -- do not send "1 row affected" messages
    SET XACT_ABORT ON;  -- any run-time error cancels the whole transaction

    -- Check the input first. THROW stops the procedure with our own error:
    -- THROW error-number, 'message', state. Our numbers must be 50000 or more.
    IF @Days IS NULL OR @Days NOT BETWEEN 1 AND 60
        THROW 50400, 'The loan period must be between 1 and 60 days.', 1;

    -- TRY ... CATCH: if anything inside BEGIN TRY fails, SQL Server jumps
    -- to BEGIN CATCH instead of stopping with an error.
    BEGIN TRY
        -- Start the transaction: from here, changes are kept "pending"
        -- until COMMIT saves them all, or ROLLBACK undoes them all.
        BEGIN TRANSACTION;

        -- EXISTS (SELECT 1 ...) is true if at least one row matches.
        -- So: if there is no member with this id, stop with "Member not found."
        IF NOT EXISTS (SELECT 1 FROM dbo.Members WHERE MemberId = @MemberId)
            THROW 50404, 'Member not found.', 1;

        -- UPDLOCK holds the book row until COMMIT, so two people
        -- cannot both take the last copy at the same moment.
        -- (ROWLOCK asks SQL Server to lock just this one row, not the table.)
        -- This SELECT copies the book's AvailableCopies into the @Available variable.
        DECLARE @Available INT;
        SELECT @Available = AvailableCopies
        FROM   dbo.Books WITH (UPDLOCK, ROWLOCK)
        WHERE  BookId = @BookId;

        -- If no row was found, @Available stays NULL: the book does not exist.
        IF @Available IS NULL
            THROW 50404, 'Book not found.', 1;
        -- No copy on the shelf: refuse.
        IF @Available = 0
            THROW 50409, 'No copies of this book are available.', 1;
        -- The same member cannot borrow the same book twice at the same time.
        IF EXISTS (SELECT 1 FROM dbo.Loans
                   WHERE BookId = @BookId AND MemberId = @MemberId AND ReturnedDate IS NULL)
            THROW 50409, 'This member already has this book on loan.', 1;

        -- Change 1 of 2: add the loan. LoanDate is today; DATEADD(DAY, @Days, today)
        -- gives the due date @Days days from now.
        INSERT INTO dbo.Loans (BookId, MemberId, LoanDate, DueDate)
        VALUES (@BookId, @MemberId,
                CAST(SYSDATETIME() AS DATE),
                DATEADD(DAY, @Days, CAST(SYSDATETIME() AS DATE)));

        DECLARE @LoanId INT = SCOPE_IDENTITY();   -- the LoanId just created

        -- Change 2 of 2: one copy fewer on the shelf.
        UPDATE dbo.Books
        SET    AvailableCopies = AvailableCopies - 1
        WHERE  BookId = @BookId;

        -- Both changes worked: save them permanently.
        COMMIT TRANSACTION;

        -- Send the new loan's id back to the caller (the API reads it).
        SELECT @LoanId AS LoanId;
    END TRY
    BEGIN CATCH
        -- @@TRANCOUNT is the number of open transactions; above 0 means ours is still open.
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;   -- undo both changes
        THROW;                                     -- send the error to the caller
    END CATCH
END;
GO

/* ---------- Stored procedure: return a book (a transaction) --------- */
-- What it does: creates the procedure the app runs when a book comes back.
-- How to use it: EXEC dbo.usp_ReturnBook @LoanId = 6;
-- How it works: in one transaction it sets the loan's ReturnedDate to today
--   and puts one copy back on the shelf (AvailableCopies + 1).
CREATE OR ALTER PROCEDURE dbo.usp_ReturnBook
    @LoanId INT
AS
BEGIN
    SET NOCOUNT ON;     -- do not send "1 row affected" messages
    SET XACT_ABORT ON;  -- any run-time error cancels the whole transaction

    BEGIN TRY
        BEGIN TRANSACTION;

        -- Read the loan into two variables, and lock its row until COMMIT.
        DECLARE @BookId INT, @ReturnedDate DATE;
        SELECT @BookId = BookId, @ReturnedDate = ReturnedDate
        FROM   dbo.Loans WITH (UPDLOCK, ROWLOCK)
        WHERE  LoanId = @LoanId;

        -- No row found: there is no such loan.
        IF @BookId IS NULL
            THROW 50404, 'Loan not found.', 1;
        -- It already has a returned date: it cannot be returned twice.
        IF @ReturnedDate IS NOT NULL
            THROW 50409, 'This book has already been returned.', 1;

        -- Change 1 of 2: mark the loan as returned today.
        UPDATE dbo.Loans
        SET    ReturnedDate = CAST(SYSDATETIME() AS DATE)
        WHERE  LoanId = @LoanId;

        -- Change 2 of 2: one more copy on the shelf.
        UPDATE dbo.Books
        SET    AvailableCopies = AvailableCopies + 1
        WHERE  BookId = @BookId;

        -- Both changes worked: save them.
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;   -- undo both changes
        THROW;                                     -- send the error to the caller
    END CATCH
END;
GO

/* ---------- Trigger: write every change to Books into BookAudit -----
   Inside a trigger SQL Server gives two hidden tables:
     inserted = the rows after the change  (INSERT and UPDATE)
     deleted  = the rows before the change (UPDATE and DELETE)
   An UPDATE has rows in both, so the FULL OUTER JOIN tells them apart.
   -------------------------------------------------------------------- */
-- What it does: creates a trigger on Books. AFTER INSERT, UPDATE, DELETE
--   means it runs by itself straight after any of those changes to Books,
--   and writes one history row per changed book into BookAudit.
-- How it works: FULL OUTER JOIN keeps rows found in inserted, in deleted,
--   or in both. COALESCE picks the BookId from whichever side has it.
--   CASE then names the action: in both = UPDATE, only new = INSERT,
--   only old = DELETE. ChangedBy and ChangedAt are filled by their DEFAULTs.
CREATE OR ALTER TRIGGER dbo.trg_Books_Audit
ON dbo.Books
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;   -- keeps the API's "rows affected" count correct

    INSERT INTO dbo.BookAudit (BookId, Action, OldTitle, NewTitle, OldAvailable, NewAvailable)
    SELECT  COALESCE(i.BookId, d.BookId),
            CASE WHEN i.BookId IS NOT NULL AND d.BookId IS NOT NULL THEN 'UPDATE'
                 WHEN i.BookId IS NOT NULL                          THEN 'INSERT'
                 ELSE                                                    'DELETE'
            END,
            d.Title,           i.Title,
            d.AvailableCopies, i.AvailableCopies
    FROM        inserted AS i
    FULL OUTER JOIN deleted AS d ON d.BookId = i.BookId;
END;
GO

-- Check: list the objects this script created.
-- What it does: lists the function, views, procedures and trigger that now
--   exist in LibraryDB, with when they were created and last changed.
-- How it works: sys.objects lists every object in the database. The type
--   codes are FN = scalar function, V = view, P = stored procedure, TR = trigger.
-- You will see: 6 rows: fn_DaysOverdue, usp_IssueBook, usp_ReturnBook,
--   trg_Books_Audit, vw_CategorySummary and vw_LoanDetails.
SELECT name, type_desc, create_date, modify_date
FROM   sys.objects
WHERE  type IN ('FN', 'V', 'P', 'TR')
ORDER BY type_desc, name;
GO
