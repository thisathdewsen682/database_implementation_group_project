// Connection test: npm run test:db
// Opens a connection with the settings in backend/.env, runs one query and
// prints the answer. Use it before starting the API.
import { dbConfig } from './config.js';
import { closePool, getPool } from './db.js';

const where = dbConfig.options.instanceName
  ? `${dbConfig.server}\\${dbConfig.options.instanceName}`
  : `${dbConfig.server}:${dbConfig.port}`;

console.log(`Connecting to ${where}, database ${dbConfig.database}, as ${dbConfig.user} ...`);

try {
  const pool = await getPool();
  const result = await pool.request().query(`
    SELECT @@VERSION                         AS version,
           DB_NAME()                         AS databaseName,
           SUSER_SNAME()                     AS loginName,
           (SELECT COUNT(*) FROM dbo.Books)  AS books,
           (SELECT COUNT(*) FROM dbo.Members) AS members;`);
  const row = result.recordset[0];
  console.log('Connected to SQL Server!');
  console.log(row.version.split('\n')[0]);
  console.table([{ database: row.databaseName, login: row.loginName, books: row.books, members: row.members }]);
} catch (err) {
  console.error(`Connection failed: ${err.message}`);
  const hints = {
    ELOGIN: 'Check DB_USER and DB_PASSWORD, and that SQL Server allows "SQL Server and Windows Authentication mode".',
    EINSTLOOKUP: 'The instance was not found. Start the "SQL Server Browser" service, or empty DB_INSTANCE and use DB_PORT.',
    ESOCKET: 'Cannot reach the server. Is the SQL Server service running, and is TCP/IP enabled in SQL Server Configuration Manager?',
    ETIMEOUT: 'The server did not answer in time. Check DB_SERVER, the port, TCP/IP and the firewall.',
  };
  if (hints[err.code]) console.error(`Hint: ${hints[err.code]}`);
  if (/certificate/i.test(err.message)) {
    console.error('Hint: on your own computer set DB_TRUST_SERVER_CERTIFICATE=true in backend/.env.');
  }
  process.exitCode = 1;
} finally {
  await closePool();
}
