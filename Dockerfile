# cloudflare-os containerized for Coolify (self-hosted via workerd + wrangler dev)
# Serves the Gadgets Workshop + Agent UI on port 8787.
FROM node:22-bookworm-slim AS base
ENV PNPM_HOME=/pnpm PATH=/pnpm:$PATH
RUN corepack enable && corepack prepare pnpm@11.21.0 --activate
RUN apt-get update && apt-get install -y --no-install-recommends \
    git ca-certificates libstdc++6 libatomic1 \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /app

# Dependencies (frozen lockfile for reproducible installs)
COPY package.json pnpm-workspace.yaml pnpm-lock.yaml ./
RUN pnpm install --frozen-lockfile --fetch-timeout 600000 --fetch-retries 5

# Source + build artifacts needed to run
COPY . .
RUN pnpm --filter @gadgets/typed-storage build \
 && pnpm --filter @gadgets/workshop-frontend exec vite build

EXPOSE 8787
ENV HOST=0.0.0.0 PORT=8787
CMD ["node", "scripts/run-local.mjs", "--serve-frontend-assets"]
