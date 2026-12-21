// Reads the settings from backend/.env and builds the mssql connection config.
import dotenv from 'dotenv';
import { fileURLToPath } from 'node:url';

// Load backend/.env, wherever the app is started from.
dotenv.config({ path: fileURLToPath(new URL('../.env', import.meta.url)), quiet: true });

function required(name) {
  const value = process.env[name];
  if (!value) {
    throw new Error(`Missing ${name} in backend/.env (copy .env.example to .env and fill it in).`);
  }
  return value;
}

const instanceName = process.env.DB_INSTANCE?.trim();

export const port = Number(process.env.PORT) || 5000;

export const dbConfig = {
  server: required('DB_SERVER'),
  database: required('DB_NAME'),
  user: required('DB_USER'),
  password: required('DB_PASSWORD'),
  // A named instance (e.g. SQLEXPRESS) is found through SQL Server Browser,
  // so the port is only given when there is no instance name.
  ...(instanceName ? {} : { port: Number(process.env.DB_PORT) || 1433 }),
  options: {
    ...(instanceName ? { instanceName } : {}),
    encrypt: process.env.DB_ENCRYPT !== 'false',
    trustServerCertificate: process.env.DB_TRUST_SERVER_CERTIFICATE === 'true',
  },
  // The pool keeps up to 10 connections open and reuses them.
  pool: { max: 10, min: 0, idleTimeoutMillis: 30000 },
};
