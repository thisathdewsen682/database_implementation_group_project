// /api/members : CRUD for library members, with search.
import { Router } from 'express';
import { getPool, sql } from '../db.js';
import { HttpError } from '../errors.js';
import { EMAIL_PATTERN, PHONE_PATTERN, createValidator, likePattern, parseId } from '../validation.js';

const router = Router();

// CONVERT(char(10), date, 23) gives 'YYYY-MM-DD' text, easy to show in the browser.
const SELECT_MEMBERS = `
  SELECT  m.MemberId                     AS id,
          m.FullName                     AS fullName,
          m.Email                        AS email,
          m.Phone                        AS phone,
          CONVERT(char(10), m.JoinedOn, 23) AS joinedOn,
          (SELECT COUNT(*) FROM dbo.Loans AS l
           WHERE l.MemberId = m.MemberId AND l.ReturnedDate IS NULL) AS openLoans
  FROM    dbo.Members AS m`;

function readMember(body) {
  const cleaned = { ...body };
  if (typeof cleaned.phone === 'string') cleaned.phone = cleaned.phone.replace(/[\s-]/g, '');
  return createValidator(cleaned)
    .text('fullName', { label: 'Full name', required: true, max: 100 })
    .text('email', { label: 'E-mail', required: true, max: 100, pattern: EMAIL_PATTERN, patternMessage: 'is not a valid e-mail address.' })
    .text('phone', { label: 'Phone', max: 15, pattern: PHONE_PATTERN, patternMessage: 'must be 9 to 14 digits, optionally starting with +.' })
    .done();
}

async function findMember(pool, id) {
  const result = await pool.request()
    .input('MemberId', sql.Int, id)
    .query(`${SELECT_MEMBERS} WHERE m.MemberId = @MemberId;`);
  return result.recordset[0];
}

// GET /api/members?search=perera
router.get('/', async (req, res) => {
  const pool = await getPool();
  const result = await pool.request()
    .input('Search', sql.NVarChar(400), likePattern(req.query.search))
    .query(`${SELECT_MEMBERS}
      WHERE @Search IS NULL OR m.FullName LIKE @Search OR m.Email LIKE @Search
      ORDER BY m.FullName;`);
  res.json(result.recordset);
});

router.post('/', async (req, res) => {
  const member = readMember(req.body);
  const pool = await getPool();
  const result = await pool.request()
    .input('FullName', sql.NVarChar(100), member.fullName)
    .input('Email', sql.VarChar(100), member.email.toLowerCase())
    .input('Phone', sql.VarChar(15), member.phone)
    .query(`
      INSERT INTO dbo.Members (FullName, Email, Phone) VALUES (@FullName, @Email, @Phone);
      SELECT CAST(SCOPE_IDENTITY() AS INT) AS id;`);
  res.status(201).json(await findMember(pool, result.recordset[0].id));
});

router.put('/:id', async (req, res) => {
  const id = parseId(req.params.id, 'member id');
  const member = readMember(req.body);
  const pool = await getPool();
  const result = await pool.request()
    .input('MemberId', sql.Int, id)
    .input('FullName', sql.NVarChar(100), member.fullName)
    .input('Email', sql.VarChar(100), member.email.toLowerCase())
    .input('Phone', sql.VarChar(15), member.phone)
    .query(`
      UPDATE dbo.Members SET FullName = @FullName, Email = @Email, Phone = @Phone
      WHERE  MemberId = @MemberId;`);
  if (result.rowsAffected[0] === 0) throw new HttpError(404, 'Member not found.');
  res.json(await findMember(pool, id));
});

router.delete('/:id', async (req, res) => {
  const pool = await getPool();
  const result = await pool.request()
    .input('MemberId', sql.Int, parseId(req.params.id, 'member id'))
    .query('DELETE FROM dbo.Members WHERE MemberId = @MemberId;');
  if (result.rowsAffected[0] === 0) throw new HttpError(404, 'Member not found.');
  res.status(204).end();
});

export default router;
