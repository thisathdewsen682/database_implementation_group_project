/* =====================================================================
   02_create_tables.sql
   DDL: creates the tables, constraints and indexes of LibraryDB.
   (DDL = Data Definition Language: the statements that build structure.)

   Relationships
     Categories 1 ---- * Books      (a category has many books)
     Books      1 ---- * Loans      (a book can be lent many times)
     Members    1 ---- * Loans      (a member can borrow many books)
     Books      1 ---- * BookAudit  (filled by a trigger, see script 03)

   Words used below
   - Table: data stored in rows (one item each) and columns (one detail each).
   - Data type: what a column can hold, e.g. INT = whole number,
     NVARCHAR(50) = text of up to 50 characters, DATE = a calendar date.
   - NULL: "no value". NOT NULL means the column must always have a value.
   - Constraint: a rule SQL Server checks on every INSERT and UPDATE.
     If a row breaks the rule, SQL Server refuses it with an error.
   - Primary key (PK): the column that identifies each row; it must be unique.
   - Foreign key (FK): a column that must match a primary key in another
     table. This is how tables are linked ("related").
   ===================================================================== */

-- What it does: switches on two standard settings for this connection
-- (the same safety step as in script 01).
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- What it does: makes LibraryDB the current database, so the tables below
-- are created inside it (and not in master).
USE LibraryDB;
GO

/* ---------- Categories ---------------------------------------------- */
-- What it does: creates the Categories table. One row = one category,
--   for example "Fiction". Every book will point to one category.
-- "dbo" is the default schema: a folder that groups tables in a database.
CREATE TABLE dbo.Categories (
    CategoryId   INT IDENTITY(1,1) NOT NULL,   -- 1, 2, 3 ... numbered by SQL Server
    Name         NVARCHAR(50)      NOT NULL,   -- N = Unicode, so Sinhala/Tamil text works
    Description  NVARCHAR(200)     NULL,       -- optional: NULL means it may be left empty

    -- PRIMARY KEY: CategoryId is unique for every row, and other tables use it to point here.
    CONSTRAINT PK_Categories      PRIMARY KEY (CategoryId),
    -- UNIQUE: two categories can never have the same name.
    CONSTRAINT UQ_Categories_Name UNIQUE (Name)
);
GO

/* ---------- Books (the main entity of the app) ---------------------- */
-- What it does: creates the Books table, the main table of the app.
--   One row = one book title, with how many copies the library owns.
-- How it works: CONSTRAINT DF_... DEFAULT (value) fills in that value when
--   an INSERT leaves the column out. Each rule has its own name (PK_, UQ_,
--   FK_, CK_, DF_ ...) so an error message tells you exactly which rule failed.
CREATE TABLE dbo.Books (
    BookId           INT IDENTITY(1,1) NOT NULL,                                 -- the book's ID, numbered automatically
    Title            NVARCHAR(200)     NOT NULL,                                 -- the title (required)
    Author           NVARCHAR(100)     NOT NULL,                                 -- the author (required)
    ISBN             VARCHAR(13)       NOT NULL,                                 -- book number; VARCHAR = plain letters/digits only
    CategoryId       INT               NOT NULL,                                 -- which category; must exist in Categories (see FK below)
    PublishedYear    SMALLINT          NULL,                                     -- SMALLINT = small whole number; NULL = year may be unknown
    Price            DECIMAL(10,2)     NOT NULL CONSTRAINT DF_Books_Price           DEFAULT (0),  -- money: up to 10 digits, 2 after the point; 0 if not given
    TotalCopies      INT               NOT NULL CONSTRAINT DF_Books_TotalCopies     DEFAULT (1),  -- how many copies the library owns
    AvailableCopies  INT               NOT NULL CONSTRAINT DF_Books_AvailableCopies DEFAULT (1),  -- how many are on the shelf now
    CreatedAt        DATETIME2(0)      NOT NULL CONSTRAINT DF_Books_CreatedAt       DEFAULT (SYSDATETIME()),  -- date and time added; SYSDATETIME() = now
    UpdatedAt        DATETIME2(0)      NULL,                                     -- date and time of the last change (set by the API)

    -- PRIMARY KEY: every book has a unique BookId.
    CONSTRAINT PK_Books            PRIMARY KEY (BookId),
    -- UNIQUE: two books can never have the same ISBN.
    CONSTRAINT UQ_Books_ISBN       UNIQUE (ISBN),
    -- FOREIGN KEY: Books.CategoryId must be a CategoryId that exists in Categories.
    -- It also stops anyone deleting a category that still has books.
    CONSTRAINT FK_Books_Categories FOREIGN KEY (CategoryId)
                                   REFERENCES dbo.Categories (CategoryId),
    -- ISBN-10 or ISBN-13, digits only (ISBN-10 may end in X)
    -- CHECK: LEN() counts the characters; NOT LIKE '%[^0-9X]%' means
    -- "contains no character other than 0-9 or X".
    CONSTRAINT CK_Books_ISBN       CHECK (LEN(ISBN) IN (10, 13) AND ISBN NOT LIKE '%[^0-9X]%'),
    -- CHECK: the year must be a sensible number (printing started around 1450).
    CONSTRAINT CK_Books_Year       CHECK (PublishedYear BETWEEN 1450 AND 2100),
    -- CHECK: a price can never be negative.
    CONSTRAINT CK_Books_Price      CHECK (Price >= 0),
    -- you can never lend more copies than the library owns
    -- CHECK: AvailableCopies must stay between 0 and TotalCopies.
    CONSTRAINT CK_Books_Copies     CHECK (TotalCopies >= 0
                                          AND AvailableCopies BETWEEN 0 AND TotalCopies)
);
GO

/* ---------- Members ------------------------------------------------- */
-- What it does: creates the Members table: the people who borrow books.
CREATE TABLE dbo.Members (
    MemberId  INT IDENTITY(1,1) NOT NULL,   -- the member's ID, numbered automatically
    FullName  NVARCHAR(100)     NOT NULL,   -- the member's name (required)
    Email     VARCHAR(100)      NOT NULL,   -- e-mail address (required)
    Phone     VARCHAR(15)       NULL,       -- phone number (optional)
    -- DATE holds a date with no time. CAST(SYSDATETIME() AS DATE) = today's date.
    JoinedOn  DATE              NOT NULL CONSTRAINT DF_Members_JoinedOn DEFAULT (CAST(SYSDATETIME() AS DATE)),

    -- PRIMARY KEY: every member has a unique MemberId.
    CONSTRAINT PK_Members       PRIMARY KEY (MemberId),
    -- UNIQUE: two members cannot use the same e-mail address.
    CONSTRAINT UQ_Members_Email UNIQUE (Email),
    -- CHECK: a simple e-mail test. In LIKE, % = any text and _ = exactly one
    -- character, so the e-mail needs something, an @, something, a dot, something.
    CONSTRAINT CK_Members_Email CHECK (Email LIKE '%_@_%._%')
);
GO

/* ---------- Loans (links Books and Members) ------------------------- */
-- What it does: creates the Loans table. One row = one book lent to one member.
-- How it works: it has TWO foreign keys, one to Books and one to Members.
--   A table like this, linking two other tables, turns a many-to-many
--   relationship (many members borrow many books) into two one-to-many ones.
CREATE TABLE dbo.Loans (
    LoanId        INT IDENTITY(1,1) NOT NULL,   -- the loan's ID, numbered automatically
    BookId        INT               NOT NULL,   -- which book was lent
    MemberId      INT               NOT NULL,   -- who borrowed it
    LoanDate      DATE              NOT NULL CONSTRAINT DF_Loans_LoanDate DEFAULT (CAST(SYSDATETIME() AS DATE)),  -- lent on (today if not given)
    DueDate       DATE              NOT NULL,   -- must be returned by this date
    ReturnedDate  DATE              NULL,      -- NULL = the book is still out

    -- PRIMARY KEY: every loan has a unique LoanId.
    CONSTRAINT PK_Loans              PRIMARY KEY (LoanId),
    -- FOREIGN KEYS: the book and the member must both exist.
    CONSTRAINT FK_Loans_Books        FOREIGN KEY (BookId)   REFERENCES dbo.Books (BookId),
    CONSTRAINT FK_Loans_Members      FOREIGN KEY (MemberId) REFERENCES dbo.Members (MemberId),
    -- CHECK: the due date cannot be before the loan date.
    CONSTRAINT CK_Loans_DueDate      CHECK (DueDate >= LoanDate),
    -- CHECK: a book cannot be returned before it was lent.
    CONSTRAINT CK_Loans_ReturnedDate CHECK (ReturnedDate IS NULL OR ReturnedDate >= LoanDate)
);
GO

/* ---------- BookAudit (history of changes, written by a trigger) ---- */
-- What it does: creates the BookAudit table. Nobody types into it: the trigger
--   in script 03 adds a row here every time a book is added, changed or deleted.
-- How it works: SUSER_SNAME() gives the login name of whoever made the change.
--   There is no foreign key to Books on purpose, so the history of a deleted
--   book is kept.
CREATE TABLE dbo.BookAudit (
    AuditId    INT IDENTITY(1,1) NOT NULL,       -- the history row's ID
    BookId     INT               NOT NULL,       -- which book changed
    Action     VARCHAR(10)       NOT NULL,       -- INSERT, UPDATE or DELETE
    OldTitle   NVARCHAR(200)     NULL,           -- title before the change
    NewTitle   NVARCHAR(200)     NULL,           -- title after the change
    OldAvailable INT             NULL,           -- copies on the shelf before
    NewAvailable INT             NULL,           -- copies on the shelf after
    ChangedBy  NVARCHAR(128)     NOT NULL CONSTRAINT DF_BookAudit_ChangedBy DEFAULT (SUSER_SNAME()),  -- who made the change
    ChangedAt  DATETIME2(0)      NOT NULL CONSTRAINT DF_BookAudit_ChangedAt DEFAULT (SYSDATETIME()),  -- when

    -- PRIMARY KEY: every history row has a unique AuditId.
    CONSTRAINT PK_BookAudit        PRIMARY KEY (AuditId),
    -- CHECK: Action may only be one of these three words.
    CONSTRAINT CK_BookAudit_Action CHECK (Action IN ('INSERT', 'UPDATE', 'DELETE'))
);
GO

/* ---------- Indexes --------------------------------------------------
   The primary keys above already created CLUSTERED indexes, and each
   UNIQUE constraint created a unique NONCLUSTERED index.
   SQL Server does NOT index foreign keys automatically, so we add those,
   plus an index for searching books by title.
   -------------------------------------------------------------------- */
-- What an index is: like the index at the back of a book. It is a sorted
--   list of one column's values, each pointing to its row, so SQL Server can
--   jump straight to matching rows instead of reading the whole table.
-- Cost: an index takes disk space, and every INSERT, UPDATE and DELETE must
--   update it too, so we only index columns that are searched or joined often.

-- What it does: speeds up "find all books in category X" and joins on CategoryId.
CREATE NONCLUSTERED INDEX IX_Books_CategoryId ON dbo.Books (CategoryId);
-- What it does: speeds up searches by title. INCLUDE (Author) also copies the
-- author into the index, so a title search can answer from the index alone.
CREATE NONCLUSTERED INDEX IX_Books_Title      ON dbo.Books (Title) INCLUDE (Author);
-- What it does: speeds up "all loans of this book" and joins on BookId.
CREATE NONCLUSTERED INDEX IX_Loans_BookId     ON dbo.Loans (BookId);
-- What it does: speeds up "all loans of this member" and joins on MemberId.
CREATE NONCLUSTERED INDEX IX_Loans_MemberId   ON dbo.Loans (MemberId);
GO

-- Check: list every table with its columns.
-- What it does: shows what was just built, read from SQL Server's own catalog.
-- How it works: sys.tables lists the tables and sys.columns lists their columns;
--   JOIN ... ON c.object_id = t.object_id matches each column to its table.
--   TYPE_NAME() turns a type number into its name (int, nvarchar ...).
--   ORDER BY sorts by table name, then by column position.
-- You will see: one row per column (34 rows), e.g. "Books | 2 | Title | nvarchar".
--   MaxBytes is the size in bytes (nvarchar uses 2 bytes per character),
--   and AllowsNull is 1 for optional columns.
SELECT t.name AS TableName, c.column_id AS Position, c.name AS ColumnName,
       TYPE_NAME(c.user_type_id) AS DataType, c.max_length AS MaxBytes, c.is_nullable AS AllowsNull
FROM   sys.tables  AS t
JOIN   sys.columns AS c ON c.object_id = t.object_id
ORDER BY t.name, c.column_id;
GO
