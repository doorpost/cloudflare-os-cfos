#!/bin/sh
set -e
export VITE_BACKEND_HOST="${VITE_BACKEND_HOST:-0.0.0.0:8787}"
# Inject --ip 0.0.0.0 into wrangler so Traefik can reach the process inside the container.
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
  console.log('patched run-dev-server.js to pass --ip 0.0.0.0');
}
JS
exec node scripts/run-local.mjs --serve-frontend-assets
