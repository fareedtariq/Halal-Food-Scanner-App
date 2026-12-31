import { readFile } from 'node:fs/promises';
import { resolve } from 'node:path';
import dotenv from 'dotenv';
import mongoose from 'mongoose';
import { cert, initializeApp } from 'firebase-admin/app';
import { createApp } from './app.js';
import { readConfig } from './config.js';

dotenv.config();

async function start() {
  const config = readConfig();
  const serviceAccountPath = resolve(
    process.cwd(),
    config.firebaseServiceAccountPath,
  );
  const serviceAccount = JSON.parse(await readFile(serviceAccountPath, 'utf8'));
  if (serviceAccount.project_id !== config.firebaseProjectId) {
    throw new Error('Firebase project ID does not match the service account.');
  }

  initializeApp({
    credential: cert(serviceAccount),
    projectId: config.firebaseProjectId,
  });
  await mongoose.connect(config.mongoUri, { dbName: 'halalscans' });

  const app = createApp({
    isDatabaseReady: () => mongoose.connection.readyState === 1,
  });
  const server = app.listen(config.port, '0.0.0.0', () => {
    console.info(`HalalScans API listening on port ${config.port}.`);
  });

  const shutdown = async () => {
    server.close();
    await mongoose.disconnect();
    process.exit(0);
  };
  process.once('SIGINT', shutdown);
  process.once('SIGTERM', shutdown);
}

start().catch((error) => {
  console.error(`Backend startup failed: ${error.message}`);
  process.exitCode = 1;
});
