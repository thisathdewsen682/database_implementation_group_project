// /api/reports/summary : the summary report (totals + one row per category).
import { Router } from 'express';
import { getPool } from '../db.js';

const router = Router();

router.get('/summary', async (req, res) => {
  const pool = await getPool();
  // One request, two SELECTs: mssql returns them as recordsets[0] and [1].
  const result = await pool.request().query(`
    SELECT  CategoryId      AS categoryId,
            CategoryName    AS categoryName,
            BookCount       AS bookCount,
            TotalCopies     AS totalCopies,
            AvailableCopies AS availableCopies,
            CopiesOnLoan    AS copiesOnLoan,
            StockValue      AS stockValue
    FROM    dbo.vw_CategorySummary
    ORDER BY BookCount DESC, CategoryName;

    SELECT  (SELECT COUNT(*)                     FROM dbo.Books)   AS books,
            (SELECT COALESCE(SUM(TotalCopies), 0) FROM dbo.Books)  AS copies,
            (SELECT COUNT(*) FROM dbo.Loans WHERE ReturnedDate IS NULL)       AS onLoan,
            (SELECT COUNT(*) FROM dbo.vw_LoanDetails WHERE Status = 'Overdue') AS overdue,
            (SELECT COUNT(*)                     FROM dbo.Members) AS members;`);

  res.json({ byCategory: result.recordsets[0], totals: result.recordsets[1][0] });
});

export default router;
