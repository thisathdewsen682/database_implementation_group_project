// /api/categories : CRUD for the "one" side of Categories 1 -- * Books.
import { Router } from 'express';
import { getPool, sql } from '../db.js';
import { HttpError } from '../errors.js';
import { createValidator, parseId } from '../validation.js';

const router = Router();

function readCategory(body) {
  return createValidator(body)
    .text('name', { label: 'Name', required: true, max: 50 })
    .text('description', { label: 'Description', max: 200 })
    .done();
}

async function findCategory(pool, id) {
  const result = await pool.request()
    .input('CategoryId', sql.Int, id)
    .query(`
      SELECT c.CategoryId AS id, c.Name AS name, c.Description AS description,
             (SELECT COUNT(*) FROM dbo.Books AS b WHERE b.CategoryId = c.CategoryId) AS bookCount
      FROM   dbo.Categories AS c
      WHERE  c.CategoryId = @CategoryId;`);
  return result.recordset[0];
}

// GET /api/categories : every category with how many books it has
router.get('/', async (req, res) => {
  const pool = await getPool();
  const result = await pool.request().query(`
    SELECT   c.CategoryId AS id, c.Name AS name, c.Description AS description,
             COUNT(b.BookId) AS bookCount
    FROM     dbo.Categories AS c
    LEFT JOIN dbo.Books     AS b ON b.CategoryId = c.CategoryId
    GROUP BY c.CategoryId, c.Name, c.Description
    ORDER BY c.Name;`);
  res.json(result.recordset);
});

router.post('/', async (req, res) => {
  const category = readCategory(req.body);
  const pool = await getPool();
  const result = await pool.request()
    .input('Name', sql.NVarChar(50), category.name)
    .input('Description', sql.NVarChar(200), category.description)
    .query(`
      INSERT INTO dbo.Categories (Name, Description) VALUES (@Name, @Description);
      SELECT CAST(SCOPE_IDENTITY() AS INT) AS id;`);
  res.status(201).json(await findCategory(pool, result.recordset[0].id));
});

router.put('/:id', async (req, res) => {
  const id = parseId(req.params.id, 'category id');
  const category = readCategory(req.body);
  const pool = await getPool();
  const result = await pool.request()
    .input('CategoryId', sql.Int, id)
    .input('Name', sql.NVarChar(50), category.name)
    .input('Description', sql.NVarChar(200), category.description)
    .query(`
      UPDATE dbo.Categories SET Name = @Name, Description = @Description
      WHERE  CategoryId = @CategoryId;`);
  if (result.rowsAffected[0] === 0) throw new HttpError(404, 'Category not found.');
  res.json(await findCategory(pool, id));
});

// A category that still has books cannot be deleted: FK_Books_Categories
// stops it, and errors.js turns SQL error 547 into a 409 message.
router.delete('/:id', async (req, res) => {
  const pool = await getPool();
  const result = await pool.request()
    .input('CategoryId', sql.Int, parseId(req.params.id, 'category id'))
    .query('DELETE FROM dbo.Categories WHERE CategoryId = @CategoryId;');
  if (result.rowsAffected[0] === 0) throw new HttpError(404, 'Category not found.');
  res.status(204).end();
});

export default router;
