// Members: CRUD with search by name or e-mail.
import { useCallback, useEffect, useState } from 'react';
import { api, ApiError, query } from '../api.js';
import { Empty, Field, Notice, plural } from '../components.jsx';

const EMPTY = { fullName: '', email: '', phone: '' };

export default function MembersPage() {
  const [members, setMembers] = useState([]);
  const [search, setSearch] = useState('');
  const [form, setForm] = useState(EMPTY);
  const [editingId, setEditingId] = useState(null);
  const [errors, setErrors] = useState({});
  const [notice, setNotice] = useState(null);

  const load = useCallback(async () => {
    try {
      setMembers(await api.get(`/members${query({ search })}`));
    } catch (err) {
      setNotice({ type: 'error', text: err.message });
    }
  }, [search]);

  useEffect(() => {
    const timer = setTimeout(load, 300);
    return () => clearTimeout(timer);
  }, [load]);

  const change = (event) => setForm({ ...form, [event.target.name]: event.target.value });

  function reset() {
    setEditingId(null);
    setForm(EMPTY);
    setErrors({});
  }

  async function save(event) {
    event.preventDefault();
    setErrors({});
    try {
      const saved = editingId ? await api.put(`/members/${editingId}`, form) : await api.post('/members', form);
      setNotice({ type: 'success', text: `${editingId ? 'Updated' : 'Added'} member "${saved.fullName}".` });
      reset();
      load();
    } catch (err) {
      if (err instanceof ApiError) setErrors(err.fields);
      setNotice({ type: 'error', text: err.message });
    }
  }

  async function remove(member) {
    if (!window.confirm(`Delete the member "${member.fullName}"?`)) return;
    try {
      await api.remove(`/members/${member.id}`);
      setNotice({ type: 'success', text: `Deleted member "${member.fullName}".` });
      load();
    } catch (err) {
      setNotice({ type: 'error', text: err.message });
    }
  }

  return (
    <section>
      <div className="page-head">
        <h2>Members</h2>
        <p>People who can borrow books. The e-mail address must be unique.</p>
      </div>

      <Notice notice={notice} onClose={() => setNotice(null)} />

      <form className="card form-grid" onSubmit={save} noValidate>
        <h3 className="form-title">{editingId ? `Edit member #${editingId}` : 'Add a member'}</h3>
        <Field label="Full name" error={errors.fullName}>
          <input name="fullName" value={form.fullName} onChange={change} maxLength={100} />
        </Field>
        <Field label="E-mail" error={errors.email}>
          <input name="email" type="email" value={form.email} onChange={change} maxLength={100} />
        </Field>
        <Field label="Phone" error={errors.phone}>
          <input name="phone" value={form.phone} onChange={change} placeholder="0771234567" />
        </Field>
        <div className="form-actions">
          <button type="submit" className="btn btn-primary">
            {editingId ? 'Save changes' : 'Add member'}
          </button>
          {editingId && (
            <button type="button" className="btn" onClick={reset}>
              Cancel
            </button>
          )}
        </div>
      </form>

      <div className="toolbar">
        <input
          type="search"
          className="search"
          placeholder="Search name or e-mail"
          value={search}
          onChange={(e) => setSearch(e.target.value)}
          aria-label="Search members"
        />
        <span className="count">{plural(members.length, 'member')}</span>
      </div>

      {members.length === 0 ? (
        <Empty>No members match your search.</Empty>
      ) : (
        <div className="table-wrap">
          <table>
            <thead>
              <tr>
                <th>Name</th>
                <th>E-mail</th>
                <th>Phone</th>
                <th>Joined</th>
                <th className="num">Books out</th>
                <th aria-label="Actions" />
              </tr>
            </thead>
            <tbody>
              {members.map((member) => (
                <tr key={member.id} className={editingId === member.id ? 'row-editing' : undefined}>
                  <td className="strong">{member.fullName}</td>
                  <td>{member.email}</td>
                  <td className="mono">{member.phone || '–'}</td>
                  <td className="mono">{member.joinedOn}</td>
                  <td className="num">{member.openLoans}</td>
                  <td className="actions">
                    <button
                      type="button"
                      className="btn btn-small"
                      onClick={() => {
                        setEditingId(member.id);
                        setErrors({});
                        setForm({ fullName: member.fullName, email: member.email, phone: member.phone ?? '' });
                      }}
                    >
                      Edit
                    </button>
                    <button type="button" className="btn btn-small btn-danger" onClick={() => remove(member)}>
                      Delete
                    </button>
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
