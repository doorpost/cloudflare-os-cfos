# Cloudflare OS on Coolify

This repository packages the Cloudflare OS AI workspace for `cfos.dev.beer`.
`upstream.json` pins the upstream commit and archive checksum. GitHub Actions
builds the container and checks its frontend, version endpoint and Access guard.

Coolify serves the container on port `8787` and checks `/api/version`. Set
`PUBLIC_BASE_URL`, `CF_ACCESS_ISS` and `CF_ACCESS_AUD` to the existing Cloudflare
Access origin, issuer and audience respectively. Set `CFOS_ADMINS` to the
comma-separated Access account emails that should administer the workspace.
Mount the instance's persistent volume at `/var/lib/cfos`.

The container runs Cloudflare OS locally on Wrangler and workerd. For an upgrade,
update the two pins in `upstream.json` and verify the container before deploying.
This installation runs the built-in Context, Scheduler and Web Search Gatekeepers.
