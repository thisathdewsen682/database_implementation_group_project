// Books: list + search/filter (READ), add (CREATE), edit (UPDATE), delete (DELETE).
import { useCallback, useEffect, useState } from 'react';
import { api, ApiError, query } from '../api.js';
import { Empty, Field, Notice, formatMoney, plural } from '../components.jsx';

const EMPTY_BOOK = { title: '', author: '', isbn: '', categoryId: '', publishedYear: '', price: '', totalCopies: '1' };

export default function BooksPage() {
  const [books, setBooks] = useState([]);
  const [categories, setCategories] = useState([]);
  const [filters, setFilters] = useState({ search: '', categoryId: '', available: false });
  const [form, setForm] = useState(EMPTY_BOOK);
  const [editingId, setEditingId] = useState(null);
  const [errors, setErrors] = useState({});
  const [notice, setNotice] = useState(null);
  const [loading, setLoading] = useState(true);

  // READ: GET /api/books?search=...&categoryId=...&available=true
  const loadBooks = useCallback(async () => {
    try {
      setBooks(await api.get(`/books${query(filters)}`));
    } catch (err) {
      setNotice({ type: 'error', text: err.message });
    } finally {
      setLoading(false);
    }
  }, [filters]);

  // Wait 300 ms after the last key press before searching.
  useEffect(() => {
    const timer = setTimeout(loadBooks, 300);
    return () => clearTimeout(timer);
  }, [loadBooks]);

  useEffect(() => {
    api.get('/categories').then(setCategories).catch((err) => setNotice({ type: 'error', text: err.message }));
  }, []);

  const change = (event) => setForm({ ...form, [event.target.name]: event.target.value });

  function startEdit(book) {
    setEditingId(book.id);
    setErrors({});
    setForm({
      title: book.title,
      author: book.author,
      isbn: book.isbn,
      categoryId: String(book.categoryId),
      publishedYear: book.publishedYear ?? '',
      price: String(book.price),
      totalCopies: String(book.totalCopies),
    });
    window.scrollTo({ top: 0, behavior: 'smooth' });
  }

  function resetForm() {
    setEditingId(null);
    setForm(EMPTY_BOOK);
    setErrors({});
  }

  // CREATE: POST /api/books    UPDATE: PUT /api/books/:id
  async function save(event) {
    event.preventDefault();
    setErrors({});
    try {
      const saved = editingId ? await api.put(`/books/${editingId}`, form) : await api.post('/books', form);
      setNotice({ type: 'success', text: `${editingId ? 'Updated' : 'Added'} "${saved.title}".` });
      resetForm();
      loadBooks();
    } catch (err) {
      if (err instanceof ApiError) setErrors(err.fields);
      setNotice({ type: 'error', text: err.message });
    }
  }

  // DELETE: DELETE /api/books/:id
  async function remove(book) {
    if (!window.confirm(`Delete "${book.title}"? This cannot be undone.`)) return;
    try {
      await api.remove(`/books/${book.id}`);
      setNotice({ type: 'success', text: `Deleted "${book.title}".` });
      if (editingId === book.id) resetForm();
      loadBooks();
    } catch (err) {
      setNotice({ type: 'error', text: err.message });
    }
  }

  return (
    <section>
      <div className="page-head">
        <h2>Books</h2>
        <p>Add, edit and remove books. Search by title, author or ISBN.</p>
      </div>

      <Notice notice={notice} onClose={() => setNotice(null)} />

      <form className="card form-grid" onSubmit={save} noValidate>
        <h3 className="form-title">{editingId ? `Edit book #${editingId}` : 'Add a book'}</h3>
        <Field label="Title" error={errors.title} wide>
          <input name="title" value={form.title} onChange={change} maxLength={200} />
        </Field>
        <Field label="Author" error={errors.author}>
          <input name="author" value={form.author} onChange={change} maxLength={100} />
        </Field>
        <Field label="ISBN" error={errors.isbn}>
          <input name="isbn" value={form.isbn} onChange={change} placeholder="978-..." />
        </Field>
        <Field label="Category" error={errors.categoryId}>
          <select name="categoryId" value={form.categoryId} onChange={change}>
            <option value="">Choose a category</option>
            {categories.map((c) => (
              <option key={c.id} value={c.id}>
                {c.name}
              </option>
            ))}
          </select>
        </Field>
        <Field label="Published year" error={errors.publishedYear}>
          <input name="publishedYear" type="number" value={form.publishedYear} onChange={change} />
        </Field>
        <Field label="Price (LKR)" error={errors.price}>
          <input name="price" type="number" step="0.01" value={form.price} onChange={change} />
        </Field>
        <Field label="Total copies" error={errors.totalCopies}>
          <input name="totalCopies" type="number" value={form.totalCopies} onChange={change} />
        </Field>
        <div className="form-actions">
          <button type="submit" className="btn btn-primary">
            {editingId ? 'Save changes' : 'Add book'}
          </button>
          {editingId && (
            <button type="button" className="btn" onClick={resetForm}>
              Cancel
            </button>
          )}
        </div>
      </form>

      <div className="toolbar">
        <input
          type="search"
          className="search"
          placeholder="Search title, author or ISBN"
          value={filters.search}
          onChange={(e) => setFilters({ ...filters, search: e.target.value })}
          aria-label="Search books"
        />
        <select
          value={filters.categoryId}
          onChange={(e) => setFilters({ ...filters, categoryId: e.target.value })}
          aria-label="Filter by category"
        >
          <option value="">All categories</option>
          {categories.map((c) => (
            <option key={c.id} value={c.id}>
              {c.name}
            </option>
          ))}
        </select>
        <label className="check">
          <input
            type="checkbox"
            checked={filters.available}
            onChange={(e) => setFilters({ ...filters, available: e.target.checked })}
          />
          Available only
        </label>
        <span className="count">{plural(books.length, 'book')}</span>
      </div>

      {loading ? (
        <Empty>Loading books…</Empty>
      ) : books.length === 0 ? (
        <Empty>No books match your search.</Empty>
      ) : (
        <div className="table-wrap">
          <table>
            <thead>
              <tr>
                <th>Title</th>
                <th>Author</th>
                <th>Category</th>
                <th>ISBN</th>
                <th className="num">Year</th>
                <th className="num">Price (LKR)</th>
                <th className="num">Available</th>
                <th aria-label="Actions" />
              </tr>
            </thead>
            <tbody>
              {books.map((book) => (
                <tr key={book.id} className={editingId === book.id ? 'row-editing' : undefined}>
                  <td className="strong">{book.title}</td>
                  <td>{book.author}</td>
                  <td>{book.categoryName}</td>
                  <td className="mono">{book.isbn}</td>
                  <td className="num">{book.publishedYear ?? '–'}</td>
                  <td className="num">{formatMoney(book.price)}</td>
                  <td className="num">
                    <span className={`pill ${book.availableCopies === 0 ? 'pill-out' : 'pill-ok'}`}>
                      {book.availableCopies} / {book.totalCopies}
                    </span>
                  </td>
                  <td className="actions">
                    <button type="button" className="btn btn-small" onClick={() => startEdit(book)}>
                      Edit
                    </button>
                    <button type="button" className="btn btn-small btn-danger" onClick={() => remove(book)}>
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
