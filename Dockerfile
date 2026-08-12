# cloudflare-os for Coolify (workerd/wrangler self-host)
FROM node:22-bookworm-slim
ENV PNPM_HOME=/pnpm \
    PATH=/pnpm:$PATH
RUN corepack enable && corepack prepare pnpm@11.21.0 --activate \
 && apt-get update && apt-get install -y --no-install-recommends git ca-certificates libstdc++6 libatomic1 \
 && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY package.json pnpm-workspace.yaml pnpm-lock.yaml ./
COPY . .
# IMPORTANT: do NOT set VITE_BACKEND_HOST at build time.
# Vite bakes VITE_* into the browser bundle; 0.0.0.0 would break WebSocket RPC.
RUN pnpm install --frozen-lockfile --fetch-timeout 600000 --fetch-retries 5 \
 && pnpm --filter @gadgets/typed-storage build \
 && pnpm --filter @gadgets/workshop-frontend exec vite build
COPY docker-entrypoint.sh /docker-entrypoint.sh
RUN chmod +x /docker-entrypoint.sh
EXPOSE 8787
# Runtime-only: wrangler listen address (not for the browser bundle)
ENV HOST=0.0.0.0 \
    PORT=8787
CMD ["/docker-entrypoint.sh"]
