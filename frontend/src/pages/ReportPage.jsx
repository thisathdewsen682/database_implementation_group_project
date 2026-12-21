// Report: totals by category, read from the view dbo.vw_CategorySummary.
import { useEffect, useState } from 'react';
import { api } from '../api.js';
import { Empty, Notice, formatMoney } from '../components.jsx';

export default function ReportPage() {
  const [report, setReport] = useState(null);
  const [notice, setNotice] = useState(null);

  useEffect(() => {
    api
      .get('/reports/summary')
      .then(setReport)
      .catch((err) => setNotice({ type: 'error', text: err.message }));
  }, []);

  if (!report) {
    return (
      <section>
        <div className="page-head">
          <h2>Report</h2>
        </div>
        <Notice notice={notice} onClose={() => setNotice(null)} />
        {!notice && <Empty>Loading the report…</Empty>}
      </section>
    );
  }

  const { totals, byCategory } = report;
  const sum = (key) => byCategory.reduce((total, row) => total + Number(row[key]), 0);

  return (
    <section>
      <div className="page-head">
        <h2>Report: stock by category</h2>
        <p>
          {totals.books} titles and {totals.copies} copies. {totals.onLoan} copies are on loan now,{' '}
          <strong className={totals.overdue > 0 ? 'text-warn' : undefined}>{totals.overdue} overdue</strong>, for{' '}
          {totals.members} members.
        </p>
      </div>

      <div className="table-wrap">
        <table>
          <thead>
            <tr>
              <th>Category</th>
              <th className="num">Titles</th>
              <th className="num">Copies</th>
              <th className="num">On the shelf</th>
              <th className="num">On loan</th>
              <th className="num">Stock value (LKR)</th>
            </tr>
          </thead>
          <tbody>
            {byCategory.map((row) => (
              <tr key={row.categoryId}>
                <td className="strong">{row.categoryName}</td>
                <td className="num">{row.bookCount}</td>
                <td className="num">{row.totalCopies}</td>
                <td className="num">{row.availableCopies}</td>
                <td className="num">{row.copiesOnLoan}</td>
                <td className="num">{formatMoney(row.stockValue)}</td>
              </tr>
            ))}
          </tbody>
          <tfoot>
            <tr>
              <td>Total</td>
              <td className="num">{sum('bookCount')}</td>
              <td className="num">{sum('totalCopies')}</td>
              <td className="num">{sum('availableCopies')}</td>
              <td className="num">{sum('copiesOnLoan')}</td>
              <td className="num">{formatMoney(sum('stockValue'))}</td>
            </tr>
          </tfoot>
        </table>
      </div>
      <p className="source">Source: SELECT * FROM dbo.vw_CategorySummary (GROUP BY with COUNT and SUM).</p>
    </section>
  );
}
