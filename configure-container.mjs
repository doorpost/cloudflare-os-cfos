import { readFileSync, writeFileSync } from 'node:fs'

const { commit } = JSON.parse(readFileSync(new URL('./upstream.json', import.meta.url), 'utf8'))

function patch(file, replacements) {
  let source = readFileSync(file, 'utf8')
  for (const [original, replacement] of replacements) {
    if (source.split(original).length !== 2) throw new Error(`Upstream layout changed in ${file}: ${original}`)
    source = source.replace(original, replacement)
  }
  writeFileSync(file, source)
}

patch('scripts/run-dev-server.ts', [
  ['loadDevVars();', `loadDevVars();
for (const name of ['CF_ACCESS_AUD', 'CF_ACCESS_ISS', 'PUBLIC_BASE_URL']) {
  if (!process.env[name]) throw new Error('Missing required CFOS configuration: ' + name);
}`],
  ['config.vars.ADMINS = ["admin"];', 'config.vars.ADMINS = (process.env.CFOS_ADMINS || "").split(",").map(value => value.trim()).filter(Boolean);'],
  ['config.vars.WORKSHOP_ENVIRONMENT = "development";', 'delete config.vars.WORKSHOP_ENVIRONMENT;'],
  ['const gatekeepers = findGatekeepers(PACKAGES_DIR);', `const builtInGatekeepers = new Set(["gatekeeper-context", "gatekeeper-scheduler", "gatekeeper-websearch"]);
const gatekeepers = findGatekeepers(PACKAGES_DIR).filter(gatekeeper => builtInGatekeepers.has(gatekeeper.name));
const gatekeeperFilters = gatekeepers.flatMap(gatekeeper => ["--filter", "@gadgets/" + gatekeeper.name]);`],
  ['"run", "-r", "--cache", "build:configurator", "--dev"', '"run", ...gatekeeperFilters, "--cache", "build:configurator", "--dev"'],
  ['"run", "-r", "--cache", "build:app:dev"', '"run", ...gatekeeperFilters, "--cache", "build:app:dev"'],
  ['"DISABLE_PASSWORD_AUTH", "AUTH_GATEKEEPERS", "ENABLE_CLOUDFLARE_LIMITS", "PUBLIC_BASE_URL",', '"DISABLE_PASSWORD_AUTH", "AUTH_GATEKEEPERS", "ENABLE_CLOUDFLARE_LIMITS", "PUBLIC_BASE_URL", "CF_ACCESS_AUD", "CF_ACCESS_ISS",'],
  ['const args = configs.flatMap(c => ["-c", c]);', `const args = configs.flatMap(c => ["-c", c]);
args.push("--ip", "0.0.0.0", "--inspector-port", "0", "--persist-to", "/var/lib/cfos");`],
  ['if (existsSync(join(gk.dir, "src", "configurator"))) {', 'if (!serveFrontendAssets && existsSync(join(gk.dir, "src", "configurator"))) {'],
  ['if (existsSync(join(gk.dir, "build-app.ts"))) {', 'if (!serveFrontendAssets && existsSync(join(gk.dir, "build-app.ts"))) {'],
])

patch('packages/workshop-backend/src/server.ts', [
  ['req.headers.get("Origin") !== url.origin', 'req.headers.get("Origin") !== (env.PUBLIC_BASE_URL ? new URL(env.PUBLIC_BASE_URL).origin : url.origin)'],
])

patch('packages/workshop-backend/src/deployment-config.ts', [
  ['return env.CF_VERSION_METADATA?.id || undefined;', `return ${JSON.stringify(commit)};`],
])
