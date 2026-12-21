// Turns every error into a clear JSON message with the right HTTP status.

export class HttpError extends Error {
  constructor(status, message, fields) {
    super(message);
    this.status = status;
    this.fields = fields; // { fieldName: 'message' } for form errors
  }
}

// Friendly messages for the constraints in database/02_create_tables.sql
const DUPLICATE = {
  UQ_Books_ISBN: 'Another book already has this ISBN.',
  UQ_Categories_Name: 'A category with this name already exists.',
  UQ_Members_Email: 'Another member already uses this e-mail address.',
};
const DELETE_BLOCKED = {
  FK_Books_Categories: 'This category still has books. Move or delete those books first.',
  FK_Loans_Books: 'This book has loan records, so it cannot be deleted.',
  FK_Loans_Members: 'This member has loan records, so they cannot be deleted.',
};
const MISSING_PARENT = {
  FK_Books_Categories: 'The selected category does not exist.',
  FK_Loans_Books: 'The selected book does not exist.',
  FK_Loans_Members: 'The selected member does not exist.',
};
const CHECK_FAILED = {
  CK_Books_Copies: 'Total copies cannot be less than the number of copies on loan now.',
  CK_Books_ISBN: 'The ISBN must have 10 or 13 digits.',
  CK_Books_Year: 'The published year is not valid.',
  CK_Books_Price: 'The price cannot be negative.',
  CK_Members_Email: 'The e-mail address is not valid.',
};

// SQL Server puts the constraint name in quotes inside the message.
function constraintName(message) {
  return message.match(/constraint ["']([^"']+)["']/i)?.[1];
}

export function toHttpError(err) {
  if (err instanceof HttpError) return err;

  // Errors thrown by our stored procedures: 50400 -> 400, 50404 -> 404, 50409 -> 409
  if (err.number >= 50400 && err.number <= 50499) {
    return new HttpError(err.number - 50000, err.message);
  }

  // 2627 = UNIQUE or PRIMARY KEY constraint, 2601 = unique index
  if (err.number === 2627 || err.number === 2601) {
    return new HttpError(409, DUPLICATE[constraintName(err.message)] ?? 'This value already exists.');
  }

  // 547 = a FOREIGN KEY or CHECK constraint stopped the statement
  if (err.number === 547) {
    const name = constraintName(err.message);
    if (/REFERENCE constraint/i.test(err.message)) {
      return new HttpError(409, DELETE_BLOCKED[name] ?? 'Other records still use this item.');
    }
    if (/FOREIGN KEY constraint/i.test(err.message)) {
      return new HttpError(400, MISSING_PARENT[name] ?? 'A related record does not exist.');
    }
    return new HttpError(400, CHECK_FAILED[name] ?? 'A value breaks a database rule.');
  }

  // The driver could not reach or log in to SQL Server
  if (err.name === 'ConnectionError') {
    return new HttpError(503, 'The database is not reachable. Check that SQL Server is running and backend/.env is correct.');
  }

  return new HttpError(500, 'Something went wrong on the server.');
}

// Express calls this when a route throws (Express 5 also catches async errors).
export function errorHandler(err, req, res, next) {
  if (res.headersSent) return next(err);

  const httpError =
    err.type === 'entity.parse.failed'
      ? new HttpError(400, 'The request body is not valid JSON.')
      : toHttpError(err);

  if (httpError.status >= 500) console.error(err);

  res.status(httpError.status).json({
    error: httpError.message,
    ...(httpError.fields ? { fields: httpError.fields } : {}),
  });
}

export function notFound(req, res) {
  res.status(404).json({ error: `There is no ${req.method} ${req.originalUrl} route.` });
}
