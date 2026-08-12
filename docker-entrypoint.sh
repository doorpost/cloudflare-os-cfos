#!/bin/sh
set -e
# wrangler bind: allow Traefik to reach the dev server inside the container network.
export HOST="${HOST:-0.0.0.0}"
export PORT="${PORT:-8787}"

# Inject --ip 0.0.0.0 so wrangler listens on all container interfaces.
node - <<'JS'
const fs = require('fs');
const p = '/app/run-dev-server.js';
let s = fs.readFileSync(p, 'utf8');
if (!s.includes('--ip')) {
  s = s.replace(
    'const args = configs.flatMap(c => ["-c", c]);',
    'const args = configs.flatMap(c => ["-c", c]);\nargs.push("--ip", process.env.HOST || "0.0.0.0");'
  );
  fs.writeFileSync(p, s);
  console.log('patched run-dev-server.js to pass --ip', process.env.HOST || '0.0.0.0');
}
JS

# Do NOT set VITE_BACKEND_HOST: the frontend was built WITHOUT it, so
# getBackendHost() falls back to window.location.host (same-origin, e.g. cfos.dev.beer).
exec node scripts/run-local.mjs --serve-frontend-assets
