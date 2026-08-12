#!/bin/sh
set -e
# Runtime only. Do not export VITE_BACKEND_HOST here in a way that rebuilds the
# frontend; the already-built assets must use window.location.host.
export HOST="${HOST:-0.0.0.0}"
export PORT="${PORT:-8787}"
# VITE_BACKEND_HOST is only consumed by run-dev-server to pick wrangler --port.
# Using 127.0.0.1 here keeps the browser bundle untouched (already built).
export VITE_BACKEND_HOST="127.0.0.1:${PORT}"

# Inject --ip 0.0.0.0 so Traefik can reach wrangler inside the container network.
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

exec node scripts/run-local.mjs --serve-frontend-assets
