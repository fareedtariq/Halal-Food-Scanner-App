export function readConfig(environment = process.env) {
  const required = [
    'MONGODB_URI',
    'FIREBASE_PROJECT_ID',
    'FIREBASE_SERVICE_ACCOUNT_PATH',
  ];
  const missing = required.filter((name) => !environment[name]?.trim());
  if (missing.length > 0) {
    throw new Error(`Missing required backend settings: ${missing.join(', ')}`);
  }

  const port = Number(environment.PORT || 3000);
  if (!Number.isInteger(port) || port < 1 || port > 65535) {
    throw new Error('PORT must be an integer between 1 and 65535.');
  }

  return {
    mongoUri: environment.MONGODB_URI.trim(),
    port,
    firebaseProjectId: environment.FIREBASE_PROJECT_ID.trim(),
    firebaseServiceAccountPath: environment.FIREBASE_SERVICE_ACCOUNT_PATH.trim(),
  };
}
