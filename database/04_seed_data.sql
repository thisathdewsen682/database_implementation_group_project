/* =====================================================================
   04_seed_data.sql
   DML: sample data so the app has something to show.
   (DML = Data Manipulation Language: INSERT, UPDATE, DELETE and SELECT.)
   The ISBNs, names, e-mails and phone numbers are sample values for a demo.
   Run after scripts 01-03.
   ===================================================================== */

-- What it does: switches on two standard settings for this connection.
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- What it does: makes LibraryDB the current database.
USE LibraryDB;
GO

-- What it does: stops SQL Server printing "(5 rows affected)" after every
-- statement, so the Messages tab stays short. SET NOCOUNT OFF turns it back on.
SET NOCOUNT ON;

-- What it does: adds 5 categories in one statement.
-- How it works: INSERT INTO table (columns) VALUES (row 1), (row 2) ...
--   We do not give CategoryId: IDENTITY numbers them 1 to 5 in this order.
--   N'...' marks Unicode text.
INSERT INTO dbo.Categories (Name, Description) VALUES
    (N'Databases',   N'Database design, SQL and administration'),
    (N'Programming', N'Software development and algorithms'),
    (N'Fiction',     N'Novels and short stories'),
    (N'Science',     N'Popular science'),
    (N'Self-help',   N'Habits, productivity and personal growth');

-- What it does: adds 12 books.
-- How it works: the 5th value in each row is the CategoryId, which must be
--   one of the categories above (1 = Databases ... 5 = Self-help), or the
--   foreign key refuses the row. AvailableCopies starts equal to TotalCopies;
--   the UPDATE further down corrects it for books that are out on loan.
INSERT INTO dbo.Books (Title, Author, ISBN, CategoryId, PublishedYear, Price, TotalCopies, AvailableCopies) VALUES
    (N'Database System Concepts',          N'Abraham Silberschatz', '9780078022159', 1, 2019, 9500.00, 4, 4),
    (N'Fundamentals of Database Systems',  N'Ramez Elmasri',        '9780133970777', 1, 2015, 8900.00, 3, 3),
    (N'SQL Server Internals Notes',        N'Library Staff',        '9789550000011', 1, 2024, 2500.00, 2, 2),
    (N'Clean Code',                        N'Robert C. Martin',     '9780132350884', 2, 2008, 7200.00, 3, 3),
    (N'The Pragmatic Programmer',          N'David Thomas',         '9780135957059', 2, 2019, 7800.00, 2, 2),
    (N'Introduction to Algorithms',        N'Thomas H. Cormen',     '9780262033848', 2, 2009, 12500.00, 2, 2),
    (N'Nineteen Eighty-Four',              N'George Orwell',        '9780451524935', 3, 1949, 1800.00, 5, 5),
    (N'Pride and Prejudice',               N'Jane Austen',          '9780141439518', 3, 1813, 1500.00, 3, 3),
    (N'The Great Gatsby',                  N'F. Scott Fitzgerald',  '9780743273565', 3, 1925, 1650.00, 2, 2),
    (N'A Brief History of Time',           N'Stephen Hawking',      '9780553380163', 4, 1988, 2900.00, 2, 2),
    (N'Sapiens',                           N'Yuval Noah Harari',    '9780062316097', 4, 2015, 3400.00, 3, 3),
    (N'Atomic Habits',                     N'James Clear',          '9780735211292', 5, 2018, 3200.00, 4, 4);

-- What it does: adds 5 members.
-- How it works: dates are written 'YYYY-MM-DD'. NULL in the phone column
--   means "no phone number" (Phone allows NULL).
INSERT INTO dbo.Members (FullName, Email, Phone, JoinedOn) VALUES
    (N'Nimal Perera',        'nimal.perera@example.com',   '0771234567', '2025-01-15'),
    (N'Kavindi Silva',       'kavindi.silva@example.com',  '0712345678', '2025-03-02'),
    (N'Tharindu Fernando',   'tharindu.f@example.com',     '0763456789', '2025-06-20'),
    (N'Ishara Jayasinghe',   'ishara.j@example.com',       '0754567890', '2026-02-11'),
    (N'Dilan Wickramasinghe','dilan.w@example.com',        NULL,         '2026-09-05');

-- Loans with dates relative to today, so one loan is always overdue.
-- What it does: creates a variable called @Today and stores today's date in it.
-- How it works: DECLARE makes the variable; CAST(SYSDATETIME() AS DATE) is
--   today's date with no time part.
DECLARE @Today DATE = CAST(SYSDATETIME() AS DATE);

-- What it does: adds 5 loans: 1 returned, 1 overdue and 3 still on loan.
-- How it works: DATEADD(DAY, -40, @Today) means "40 days before today", and
--   a positive number means days after today. The columns are BookId,
--   MemberId, LoanDate, DueDate and ReturnedDate (NULL = not returned yet).
INSERT INTO dbo.Loans (BookId, MemberId, LoanDate, DueDate, ReturnedDate) VALUES
    (1, 1, DATEADD(DAY, -40, @Today), DATEADD(DAY, -26, @Today), DATEADD(DAY, -28, @Today)), -- returned on time
    (4, 2, DATEADD(DAY, -30, @Today), DATEADD(DAY, -16, @Today), NULL),                      -- overdue
    (7, 3, DATEADD(DAY,  -5, @Today), DATEADD(DAY,   9, @Today), NULL),                      -- on loan
    (1, 4, DATEADD(DAY,  -3, @Today), DATEADD(DAY,  11, @Today), NULL),                      -- on loan
    (12, 1, DATEADD(DAY, -2, @Today), DATEADD(DAY,  12, @Today), NULL);                      -- on loan

-- UPDATE with a JOIN: set AvailableCopies = TotalCopies - copies still out.
-- What it does: corrects every book's AvailableCopies after adding the loans.
-- How it works:
--   The inner SELECT counts, for each book, the loans with no returned date
--   (copies still out), and is given the nickname x.
--   LEFT JOIN joins every book to its count; books with no open loans get
--   NULL, which COALESCE(x.OnLoan, 0) turns into 0.
--   UPDATE b ... FROM ... is how T-SQL changes rows using a join.
-- Result: e.g. book 1 has 4 copies and 1 open loan, so AvailableCopies = 3.
UPDATE  b
SET     AvailableCopies = b.TotalCopies - COALESCE(x.OnLoan, 0)
FROM    dbo.Books AS b
LEFT JOIN (SELECT BookId, COUNT(*) AS OnLoan
           FROM   dbo.Loans
           WHERE  ReturnedDate IS NULL
           GROUP BY BookId) AS x ON x.BookId = b.BookId;

-- The seed rows are not real changes, so clear the audit history.
-- What it does: empties the BookAudit table (the trigger wrote rows there
--   when the books were added and updated above).
-- How it works: TRUNCATE TABLE removes every row at once, quickly, and
--   restarts the IDENTITY numbering at 1. (DELETE would remove rows one by one.)
TRUNCATE TABLE dbo.BookAudit;

-- What it does: turns the "(n rows affected)" messages back on.
SET NOCOUNT OFF;
GO

-- Check the row counts.
-- What it does: counts the rows in four tables and shows them as one list.
-- How it works: each SELECT gives one row (a table name and its COUNT(*)),
--   and UNION ALL stacks the four results into one result.
--   [Rows] is in square brackets because ROWS is also an SQL keyword
--   (as in OFFSET 5 ROWS); the brackets make it a plain column name.
-- You will see: Categories 5, Books 12, Members 5, Loans 5.
SELECT 'Categories' AS TableName, COUNT(*) AS [Rows] FROM dbo.Categories
UNION ALL SELECT 'Books',   COUNT(*) FROM dbo.Books
UNION ALL SELECT 'Members', COUNT(*) FROM dbo.Members
UNION ALL SELECT 'Loans',   COUNT(*) FROM dbo.Loans;
GO
