// Every call from the browser to the Express API goes through here.
// fetch('/api/books') -> Vite passes it to http://localhost:5000/api/books

export class ApiError extends Error {
  constructor(message, status, fields) {
    super(message);
    this.status = status;
    this.fields = fields || {}; // per-field messages from the API's validation
  }
}

async function request(method, path, body) {
  let response;
  try {
    response = await fetch(`/api${path}`, {
      method,
      headers: body ? { 'Content-Type': 'application/json' } : undefined,
      body: body ? JSON.stringify(body) : undefined,
    });
  } catch {
    throw new ApiError('Cannot reach the API. Is the back end running?', 0);
  }

  if (response.status === 204) return null; // deleted, nothing to read

  const data = await response.json().catch(() => null);
  if (!response.ok) {
    const message =
      data?.error ??
      (response.status >= 500 ? 'The API did not answer. Is the back end running?' : `Request failed (${response.status}).`);
    throw new ApiError(message, response.status, data?.fields);
  }
  return data;
}

export const api = {
  get: (path) => request('GET', path),
  post: (path, body) => request('POST', path, body ?? {}),
  put: (path, body) => request('PUT', path, body),
  remove: (path) => request('DELETE', path),
};

// Builds "?search=x&categoryId=2" and leaves out empty values.
export function query(params) {
  const search = new URLSearchParams();
  for (const [key, value] of Object.entries(params)) {
    if (value !== '' && value !== null && value !== undefined && value !== false) search.set(key, value);
  }
  const text = search.toString();
  return text ? `?${text}` : '';
}
