// The Express application: JSON body parsing, the routes and error handling.
import express from 'express';
import fs from 'node:fs';
import { fileURLToPath } from 'node:url';
import { getPool } from './db.js';
import { errorHandler, notFound } from './errors.js';
import booksRouter from './routes/books.js';
import categoriesRouter from './routes/categories.js';
import loansRouter from './routes/loans.js';
import membersRouter from './routes/members.js';
import reportsRouter from './routes/reports.js';

export const app = express();

app.use(express.json({ limit: '100kb' }));

// Print one line per request, e.g. "POST /api/books -> 201 (12 ms)"
app.use((req, res, next) => {
  const started = Date.now();
  res.on('finish', () => {
    console.log(`${req.method} ${req.originalUrl} -> ${res.statusCode} (${Date.now() - started} ms)`);
  });
  next();
});

// GET /api/health : proves the API can reach SQL Server
app.get('/api/health', async (req, res) => {
  const pool = await getPool();
  const result = await pool.request().query(`
    SELECT DB_NAME()                                       AS databaseName,
           SUSER_SNAME()                                   AS loginName,
           CAST(SERVERPROPERTY('ProductVersion') AS VARCHAR(20)) AS version,
           CAST(SERVERPROPERTY('Edition') AS NVARCHAR(128))      AS edition;`);
  res.json({ status: 'ok', database: result.recordset[0] });
});

app.use('/api/books', booksRouter);
app.use('/api/categories', categoriesRouter);
app.use('/api/members', membersRouter);
app.use('/api/loans', loansRouter);
app.use('/api/reports', reportsRouter);
app.use('/api', notFound);

// After "npm run build" in frontend/, the API also serves the web pages.
const frontendDist = fileURLToPath(new URL('../../frontend/dist', import.meta.url));
if (fs.existsSync(frontendDist)) {
  app.use(express.static(frontendDist));
}

app.use(errorHandler);
