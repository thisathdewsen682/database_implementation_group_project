// One shared connection pool for the whole app.
// Opening a connection to SQL Server is slow (network + login), so we open a
// few once and reuse them for every request instead of connecting each time.
import sql from 'mssql';
import { dbConfig } from './config.js';

let poolPromise;

export function getPool() {
  if (!poolPromise) {
    poolPromise = new sql.ConnectionPool(dbConfig).connect().catch((err) => {
      poolPromise = undefined; // let the next request try again
      throw err;
    });
  }
  return poolPromise;
}

export async function closePool() {
  if (poolPromise) {
    const pool = await poolPromise;
    poolPromise = undefined;
    await pool.close();
  }
}

// Re-export the driver so routes can use its data types: sql.Int, sql.NVarChar ...
export { sql };
