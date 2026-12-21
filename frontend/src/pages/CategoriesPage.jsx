// Categories: the "one" side of Categories 1 -- * Books.
import { useCallback, useEffect, useState } from 'react';
import { api, ApiError } from '../api.js';
import { Empty, Field, Notice } from '../components.jsx';

const EMPTY = { name: '', description: '' };

export default function CategoriesPage() {
  const [categories, setCategories] = useState([]);
  const [form, setForm] = useState(EMPTY);
  const [editingId, setEditingId] = useState(null);
  const [errors, setErrors] = useState({});
  const [notice, setNotice] = useState(null);

  const load = useCallback(async () => {
    try {
      setCategories(await api.get('/categories'));
    } catch (err) {
      setNotice({ type: 'error', text: err.message });
    }
  }, []);

  useEffect(() => {
    load();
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
      const saved = editingId ? await api.put(`/categories/${editingId}`, form) : await api.post('/categories', form);
      setNotice({ type: 'success', text: `${editingId ? 'Updated' : 'Added'} category "${saved.name}".` });
      reset();
      load();
    } catch (err) {
      if (err instanceof ApiError) setErrors(err.fields);
      setNotice({ type: 'error', text: err.message });
    }
  }

  async function remove(category) {
    if (!window.confirm(`Delete the category "${category.name}"?`)) return;
    try {
      await api.remove(`/categories/${category.id}`);
      setNotice({ type: 'success', text: `Deleted category "${category.name}".` });
      load();
    } catch (err) {
      setNotice({ type: 'error', text: err.message }); // e.g. "This category still has books..."
    }
  }

  return (
    <section>
      <div className="page-head">
        <h2>Categories</h2>
        <p>A category that still has books cannot be deleted: the foreign key stops it.</p>
      </div>

      <Notice notice={notice} onClose={() => setNotice(null)} />

      <form className="card form-grid" onSubmit={save} noValidate>
        <h3 className="form-title">{editingId ? `Edit category #${editingId}` : 'Add a category'}</h3>
        <Field label="Name" error={errors.name}>
          <input name="name" value={form.name} onChange={change} maxLength={50} />
        </Field>
        <Field label="Description" error={errors.description} wide>
          <input name="description" value={form.description} onChange={change} maxLength={200} />
        </Field>
        <div className="form-actions">
          <button type="submit" className="btn btn-primary">
            {editingId ? 'Save changes' : 'Add category'}
          </button>
          {editingId && (
            <button type="button" className="btn" onClick={reset}>
              Cancel
            </button>
          )}
        </div>
      </form>

      {categories.length === 0 ? (
        <Empty>No categories yet.</Empty>
      ) : (
        <div className="table-wrap">
          <table>
            <thead>
              <tr>
                <th>Name</th>
                <th>Description</th>
                <th className="num">Books</th>
                <th aria-label="Actions" />
              </tr>
            </thead>
            <tbody>
              {categories.map((category) => (
                <tr key={category.id} className={editingId === category.id ? 'row-editing' : undefined}>
                  <td className="strong">{category.name}</td>
                  <td>{category.description || '–'}</td>
                  <td className="num">{category.bookCount}</td>
                  <td className="actions">
                    <button
                      type="button"
                      className="btn btn-small"
                      onClick={() => {
                        setEditingId(category.id);
                        setErrors({});
                        setForm({ name: category.name, description: category.description ?? '' });
                      }}
                    >
                      Edit
                    </button>
                    <button type="button" className="btn btn-small btn-danger" onClick={() => remove(category)}>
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
