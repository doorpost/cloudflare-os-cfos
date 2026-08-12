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
# Build WITHOUT VITE_BACKEND_HOST so the browser bundle uses window.location.host (same-origin).
RUN pnpm install --frozen-lockfile --fetch-timeout 600000 --fetch-retries 5 \
 && pnpm --filter @gadgets/typed-storage build \
 && pnpm --filter @gadgets/workshop-frontend exec vite build
COPY docker-entrypoint.sh /docker-entrypoint.sh
RUN chmod +x /docker-entrypoint.sh
EXPOSE 8787
# Runtime-only bind address for wrangler
ENV HOST=0.0.0.0 PORT=8787
CMD ["/docker-entrypoint.sh"]
