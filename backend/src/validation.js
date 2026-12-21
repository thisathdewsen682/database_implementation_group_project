// Input validation. The database checks the rules again (constraints),
// but checking here first lets us return a clear message for each field.
import { HttpError } from './errors.js';

const isBlank = (raw) => raw === undefined || raw === null || String(raw).trim() === '';

export function createValidator(body) {
  const input = body && typeof body === 'object' ? body : {};
  const value = {};
  const errors = {};

  const check = (field, label, required, convert) => {
    const raw = input[field];
    if (isBlank(raw)) {
      if (required) errors[field] = `${label} is required.`;
      value[field] = null;
      return;
    }
    const result = convert(raw);
    if (result.error) errors[field] = `${label} ${result.error}`;
    else value[field] = result.value;
  };

  return {
    text(field, { label, required = false, max = 255, pattern, patternMessage }) {
      check(field, label, required, (raw) => {
        if (typeof raw !== 'string') return { error: 'must be text.' };
        const text = raw.trim();
        if (text.length > max) return { error: `must be at most ${max} characters.` };
        if (pattern && !pattern.test(text)) return { error: patternMessage };
        return { value: text };
      });
      return this;
    },

    integer(field, { label, required = false, min, max }) {
      check(field, label, required, (raw) => {
        const n = Number(raw);
        if (!Number.isInteger(n)) return { error: 'must be a whole number.' };
        if (min !== undefined && n < min) return { error: `must be at least ${min}.` };
        if (max !== undefined && n > max) return { error: `must be at most ${max}.` };
        return { value: n };
      });
      return this;
    },

    money(field, { label, required = false, max = 99999999.99 }) {
      check(field, label, required, (raw) => {
        const n = Number(raw);
        if (!Number.isFinite(n)) return { error: 'must be a number.' };
        if (n < 0) return { error: 'cannot be negative.' };
        if (n > max) return { error: `must be at most ${max}.` };
        if (Math.abs(n * 100 - Math.round(n * 100)) > 1e-6) return { error: 'can have at most 2 decimal places.' };
        return { value: n };
      });
      return this;
    },

    isbn(field, { label, required = false }) {
      check(field, label, required, (raw) => {
        const isbn = String(raw).replace(/[\s-]/g, '').toUpperCase();
        if (!/^(\d{9}[\dX]|\d{13})$/.test(isbn)) return { error: 'must be 10 or 13 digits (hyphens are fine).' };
        return { value: isbn };
      });
      return this;
    },

    done() {
      if (Object.keys(errors).length > 0) {
        throw new HttpError(400, 'Please correct the highlighted fields.', errors);
      }
      return value;
    },
  };
}

export const EMAIL_PATTERN = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
export const PHONE_PATTERN = /^\+?\d{9,14}$/;

// Route parameters such as /api/books/7 arrive as text: make sure it is an id.
export function parseId(raw, label = 'id') {
  const id = Number(raw);
  if (!Number.isInteger(id) || id < 1) throw new HttpError(400, `The ${label} must be a positive whole number.`);
  return id;
}

// In LIKE patterns % _ and [ are wildcards; [x] makes them plain characters.
export function likePattern(search) {
  if (typeof search !== 'string' || search.trim() === '') return null;
  const text = search.trim().slice(0, 100);
  return `%${text.replace(/[[%_]/g, '[$&]')}%`;
}
