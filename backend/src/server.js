// Starts the HTTP server. Run with: npm start  (or npm run dev to restart on save)
import { app } from './app.js';
import { port } from './config.js';
import { closePool, getPool } from './db.js';

const server = app.listen(port, () => {
  console.log(`Library API running on http://localhost:${port}`);
});

// Connect once at start-up so a wrong .env shows up straight away.
getPool()
  .then(() => console.log('Connected to SQL Server'))
  .catch((err) => console.error(`Could not connect to SQL Server: ${err.message}`));

async function shutdown() {
  server.close();
  await closePool();
  process.exit(0);
}
process.on('SIGINT', shutdown);   // Ctrl+C
process.on('SIGTERM', shutdown);
