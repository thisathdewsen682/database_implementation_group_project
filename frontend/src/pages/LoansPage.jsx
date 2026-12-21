// Loans: lend and return books. Both buttons call stored procedures that
// run as one transaction (see database/03_views_procedures_triggers.sql).
import { useCallback, useEffect, useState } from 'react';
import { api, ApiError, query } from '../api.js';
import { Empty, Field, Notice, plural } from '../components.jsx';

const STATUS_TABS = ['All', 'On loan', 'Overdue', 'Returned'];

export default function LoansPage() {
  const [loans, setLoans] = useState([]);
  const [status, setStatus] = useState('All');
  const [books, setBooks] = useState([]);
  const [members, setMembers] = useState([]);
  const [form, setForm] = useState({ bookId: '', memberId: '', days: '14' });
  const [errors, setErrors] = useState({});
  const [notice, setNotice] = useState(null);

  const loadLoans = useCallback(async () => {
    try {
      setLoans(await api.get(`/loans${query({ status: status === 'All' ? '' : status })}`));
    } catch (err) {
      setNotice({ type: 'error', text: err.message });
    }
  }, [status]);

  // Only books with a copy on the shelf can be lent.
  const loadChoices = useCallback(async () => {
    try {
      const [availableBooks, allMembers] = await Promise.all([api.get('/books?available=true'), api.get('/members')]);
      setBooks(availableBooks);
      setMembers(allMembers);
    } catch (err) {
      setNotice({ type: 'error', text: err.message });
    }
  }, []);

  useEffect(() => {
    loadLoans();
  }, [loadLoans]);

  useEffect(() => {
    loadChoices();
  }, [loadChoices]);

  const change = (event) => setForm({ ...form, [event.target.name]: event.target.value });

  // POST /api/loans -> EXEC dbo.usp_IssueBook
  async function lend(event) {
    event.preventDefault();
    setErrors({});
    try {
      const loan = await api.post('/loans', form);
      setNotice({ type: 'success', text: `Lent "${loan.title}" to ${loan.memberName}. Due back on ${loan.dueDate}.` });
      setForm({ bookId: '', memberId: '', days: '14' });
      loadLoans();
      loadChoices();
    } catch (err) {
      if (err instanceof ApiError) setErrors(err.fields);
      setNotice({ type: 'error', text: err.message });
    }
  }

  // POST /api/loans/:id/return -> EXEC dbo.usp_ReturnBook
  async function giveBack(loan) {
    try {
      await api.post(`/loans/${loan.id}/return`);
      setNotice({ type: 'success', text: `${loan.memberName} returned "${loan.title}".` });
      loadLoans();
      loadChoices();
    } catch (err) {
      setNotice({ type: 'error', text: err.message });
    }
  }

  return (
    <section>
      <div className="page-head">
        <h2>Loans</h2>
        <p>Lending a book adds a loan and takes one copy off the shelf, in a single transaction.</p>
      </div>

      <Notice notice={notice} onClose={() => setNotice(null)} />

      <form className="card form-grid" onSubmit={lend} noValidate>
        <h3 className="form-title">Lend a book</h3>
        <Field label="Book" error={errors.bookId} wide>
          <select name="bookId" value={form.bookId} onChange={change}>
            <option value="">Choose a book ({books.length} available)</option>
            {books.map((b) => (
              <option key={b.id} value={b.id}>
                {b.title}: {b.availableCopies} of {b.totalCopies} on the shelf
              </option>
            ))}
          </select>
        </Field>
        <Field label="Member" error={errors.memberId}>
          <select name="memberId" value={form.memberId} onChange={change}>
            <option value="">Choose a member</option>
            {members.map((m) => (
              <option key={m.id} value={m.id}>
                {m.fullName}
              </option>
            ))}
          </select>
        </Field>
        <Field label="Loan period (days)" error={errors.days}>
          <input name="days" type="number" value={form.days} onChange={change} />
        </Field>
        <div className="form-actions">
          <button type="submit" className="btn btn-primary">
            Lend book
          </button>
        </div>
      </form>

      <div className="toolbar">
        <div className="tabs" role="tablist" aria-label="Filter loans by status">
          {STATUS_TABS.map((tab) => (
            <button
              key={tab}
              type="button"
              role="tab"
              aria-selected={status === tab}
              className={`tab${status === tab ? ' tab-active' : ''}`}
              onClick={() => setStatus(tab)}
            >
              {tab}
            </button>
          ))}
        </div>
        <span className="count">{plural(loans.length, 'loan')}</span>
      </div>

      {loans.length === 0 ? (
        <Empty>No loans to show.</Empty>
      ) : (
        <div className="table-wrap">
          <table>
            <thead>
              <tr>
                <th>Book</th>
                <th>Member</th>
                <th>Lent on</th>
                <th>Due</th>
                <th>Returned</th>
                <th>Status</th>
                <th aria-label="Actions" />
              </tr>
            </thead>
            <tbody>
              {loans.map((loan) => (
                <tr key={loan.id}>
                  <td className="strong">{loan.title}</td>
                  <td>{loan.memberName}</td>
                  <td className="mono">{loan.loanDate}</td>
                  <td className="mono">{loan.dueDate}</td>
                  <td className="mono">{loan.returnedDate ?? '–'}</td>
                  <td>
                    <span className={`pill pill-${loan.status.replace(' ', '-').toLowerCase()}`}>
                      {loan.status}
                      {loan.status === 'Overdue' && ` · ${loan.daysOverdue} days`}
                    </span>
                  </td>
                  <td className="actions">
                    {!loan.returnedDate && (
                      <button type="button" className="btn btn-small" onClick={() => giveBack(loan)}>
                        Mark returned
                      </button>
                    )}
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}
    </section>
  );
}
