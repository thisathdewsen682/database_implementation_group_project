// Small building blocks shared by the pages.

export function Notice({ notice, onClose }) {
  if (!notice) return null;
  return (
    <div className={`notice notice-${notice.type}`} role={notice.type === 'error' ? 'alert' : 'status'}>
      <span>{notice.text}</span>
      <button type="button" className="notice-close" onClick={onClose} aria-label="Close message">
        ×
      </button>
    </div>
  );
}

// A labelled input that shows the API's message for this field under it.
export function Field({ label, error, children, wide = false }) {
  return (
    <label className={`field${wide ? ' field-wide' : ''}${error ? ' field-has-error' : ''}`}>
      <span className="field-label">{label}</span>
      {children}
      {error && <span className="field-error">{error}</span>}
    </label>
  );
}

export function Empty({ children }) {
  return <p className="empty">{children}</p>;
}

// plural(1, 'book') -> "1 book", plural(3, 'book') -> "3 books"
export const plural = (count, word) => `${count} ${word}${count === 1 ? '' : 's'}`;

export const formatMoney = (value) =>
  Number(value).toLocaleString('en-LK', { minimumFractionDigits: 2, maximumFractionDigits: 2 });
