// /api/books : full CRUD on the main entity, plus search and filter.
import { Router } from 'express';
import { getPool, sql } from '../db.js';
import { HttpError } from '../errors.js';
import { createValidator, likePattern, parseId } from '../validation.js';

const router = Router();

// Column aliases turn SQL Server names (BookId) into JSON names (id).
const SELECT_BOOKS = `
  SELECT  b.BookId          AS id,
          b.Title           AS title,
          b.Author          AS author,
          b.ISBN            AS isbn,
          b.CategoryId      AS categoryId,
          c.Name            AS categoryName,
          b.PublishedYear   AS publishedYear,
          b.Price           AS price,
          b.TotalCopies     AS totalCopies,
          b.AvailableCopies AS availableCopies,
          b.CreatedAt       AS createdAt,
          b.UpdatedAt       AS updatedAt
  FROM    dbo.Books      AS b
  JOIN    dbo.Categories AS c ON c.CategoryId = b.CategoryId`;

// Checks the request body and returns clean values (or throws a 400).
function readBook(body) {
  return createValidator(body)
    .text('title', { label: 'Title', required: true, max: 200 })
    .text('author', { label: 'Author', required: true, max: 100 })
    .isbn('isbn', { label: 'ISBN', required: true })
    .integer('categoryId', { label: 'Category', required: true, min: 1 })
    .integer('publishedYear', { label: 'Published year', min: 1450, max: new Date().getFullYear() })
    .money('price', { label: 'Price', required: true })
    .integer('totalCopies', { label: 'Total copies', required: true, min: 0, max: 1000 })
    .done();
}

// Every value goes in as a typed parameter (@Title ...), never pasted into
// the SQL text, so SQL injection is impossible.
function addBookInputs(request, book) {
  return request
    .input('Title', sql.NVarChar(200), book.title)
    .input('Author', sql.NVarChar(100), book.author)
    .input('ISBN', sql.VarChar(13), book.isbn)
    .input('CategoryId', sql.Int, book.categoryId)
    .input('PublishedYear', sql.SmallInt, book.publishedYear)
    .input('Price', sql.Decimal(10, 2), book.price)
    .input('TotalCopies', sql.Int, book.totalCopies);
}

async function findBook(pool, id) {
  const result = await pool.request()
    .input('BookId', sql.Int, id)
    .query(`${SELECT_BOOKS} WHERE b.BookId = @BookId;`);
  return result.recordset[0];
}

// READ all, with optional search, category filter and "available only"
// GET /api/books?search=data&categoryId=1&available=true
router.get('/', async (req, res) => {
  const categoryId = req.query.categoryId ? parseId(req.query.categoryId, 'category id') : null;
  const pool = await getPool();
  const result = await pool.request()
    .input('Search', sql.NVarChar(400), likePattern(req.query.search))
    .input('CategoryId', sql.Int, categoryId)
    .input('AvailableOnly', sql.Bit, req.query.available === 'true')
    .query(`${SELECT_BOOKS}
      WHERE (@Search IS NULL OR b.Title LIKE @Search OR b.Author LIKE @Search OR b.ISBN LIKE @Search)
        AND (@CategoryId IS NULL OR b.CategoryId = @CategoryId)
        AND (@AvailableOnly = 0 OR b.AvailableCopies > 0)
      ORDER BY b.Title;`);
  res.json(result.recordset);
});

// READ one: GET /api/books/7
router.get('/:id', async (req, res) => {
  const book = await findBook(await getPool(), parseId(req.params.id, 'book id'));
  if (!book) throw new HttpError(404, 'Book not found.');
  res.json(book);
});

// CREATE: POST /api/books
router.post('/', async (req, res) => {
  const book = readBook(req.body);
  const pool = await getPool();
  const result = await addBookInputs(pool.request(), book).query(`
    INSERT INTO dbo.Books (Title, Author, ISBN, CategoryId, PublishedYear, Price, TotalCopies, AvailableCopies)
    VALUES (@Title, @Author, @ISBN, @CategoryId, @PublishedYear, @Price, @TotalCopies, @TotalCopies);

    -- SCOPE_IDENTITY() = the id made by THIS insert (not by the audit trigger)
    SELECT CAST(SCOPE_IDENTITY() AS INT) AS id;`);
  res.status(201).json(await findBook(pool, result.recordset[0].id));
});

// UPDATE: PUT /api/books/7
router.put('/:id', async (req, res) => {
  const id = parseId(req.params.id, 'book id');
  const book = readBook(req.body);
  const pool = await getPool();
  const result = await addBookInputs(pool.request(), book)
    .input('BookId', sql.Int, id)
    .query(`
      UPDATE dbo.Books
      SET    Title = @Title, Author = @Author, ISBN = @ISBN, CategoryId = @CategoryId,
             PublishedYear = @PublishedYear, Price = @Price,
             -- copies on loan stay on loan: new available = new total - (old total - old available)
             AvailableCopies = @TotalCopies - (TotalCopies - AvailableCopies),
             TotalCopies = @TotalCopies,
             UpdatedAt = SYSDATETIME()
      WHERE  BookId = @BookId;`);
  if (result.rowsAffected[0] === 0) throw new HttpError(404, 'Book not found.');
  res.json(await findBook(pool, id));
});

// DELETE: DELETE /api/books/7
router.delete('/:id', async (req, res) => {
  const pool = await getPool();
  const result = await pool.request()
    .input('BookId', sql.Int, parseId(req.params.id, 'book id'))
    .query('DELETE FROM dbo.Books WHERE BookId = @BookId;');
  if (result.rowsAffected[0] === 0) throw new HttpError(404, 'Book not found.');
  res.status(204).end();
});

export default router;
