// /api/loans : lend and return books through the stored procedures,
// which run each change as one transaction.
import { Router } from 'express';
import { getPool, sql } from '../db.js';
import { HttpError } from '../errors.js';
import { createValidator, parseId } from '../validation.js';

const router = Router();
const STATUSES = ['On loan', 'Overdue', 'Returned'];

const SELECT_LOANS = `
  SELECT  LoanId                           AS id,
          BookId                           AS bookId,
          Title                            AS title,
          MemberId                         AS memberId,
          MemberName                       AS memberName,
          CONVERT(char(10), LoanDate, 23)     AS loanDate,
          CONVERT(char(10), DueDate, 23)      AS dueDate,
          CONVERT(char(10), ReturnedDate, 23) AS returnedDate,
          DaysOverdue                      AS daysOverdue,
          Status                           AS status
  FROM    dbo.vw_LoanDetails`;

async function findLoan(pool, id) {
  const result = await pool.request()
    .input('LoanId', sql.Int, id)
    .query(`${SELECT_LOANS} WHERE LoanId = @LoanId;`);
  return result.recordset[0];
}

// GET /api/loans?status=Overdue
router.get('/', async (req, res) => {
  const status = req.query.status || null;
  if (status && !STATUSES.includes(status)) {
    throw new HttpError(400, `Status must be one of: ${STATUSES.join(', ')}.`);
  }
  const pool = await getPool();
  const result = await pool.request()
    .input('Status', sql.VarChar(10), status)
    .query(`${SELECT_LOANS}
      WHERE @Status IS NULL OR Status = @Status
      ORDER BY CASE Status WHEN 'Overdue' THEN 0 WHEN 'On loan' THEN 1 ELSE 2 END,
               DueDate DESC;`);
  res.json(result.recordset);
});

// Lend a book: POST /api/loans  { "bookId": 2, "memberId": 5, "days": 14 }
router.post('/', async (req, res) => {
  const loan = createValidator(req.body)
    .integer('bookId', { label: 'Book', required: true, min: 1 })
    .integer('memberId', { label: 'Member', required: true, min: 1 })
    .integer('days', { label: 'Loan period', min: 1, max: 60 })
    .done();
  const pool = await getPool();
  const result = await pool.request()
    .input('BookId', sql.Int, loan.bookId)
    .input('MemberId', sql.Int, loan.memberId)
    .input('Days', sql.Int, loan.days ?? 14)
    .execute('dbo.usp_IssueBook');   // EXEC dbo.usp_IssueBook @BookId, @MemberId, @Days
  res.status(201).json(await findLoan(pool, result.recordset[0].LoanId));
});

// Return a book: POST /api/loans/9/return
router.post('/:id/return', async (req, res) => {
  const id = parseId(req.params.id, 'loan id');
  const pool = await getPool();
  await pool.request().input('LoanId', sql.Int, id).execute('dbo.usp_ReturnBook');
  res.json(await findLoan(pool, id));
});

export default router;
