const fs = require('node:fs');

// A6: read secrets from Docker runtime secret files (/run/secrets/<name>).
// Fallback to the old .env variable only for local development (npm run dev).
function readSecret(name, envFallback) {
  const filePath = `/run/secrets/${name}`;
  if (fs.existsSync(filePath)) {
    return fs.readFileSync(filePath, 'utf8').trim();
  }
  if (envFallback && process.env[envFallback]) {
    return process.env[envFallback];
  }
  throw new Error(`Required secret missing: ${name}`);
}

module.exports = { readSecret };
