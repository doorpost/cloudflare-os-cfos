FROM node:24-bookworm-slim

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl git libatomic1 wget \
    && rm -rf /var/lib/apt/lists/* \
    && corepack enable

WORKDIR /app
COPY upstream.json configure-container.mjs /opt/cfos/
RUN revision=$(node -p 'require("/opt/cfos/upstream.json").commit') \
    && checksum=$(node -p 'require("/opt/cfos/upstream.json").archiveSHA256') \
    && curl --fail --silent --show-error --location --retry 3 \
       "https://codeload.github.com/cloudflare/cloudflare-os/tar.gz/$revision" -o /tmp/cfos.tar.gz \
    && echo "$checksum  /tmp/cfos.tar.gz" | sha256sum --check \
    && tar xzf /tmp/cfos.tar.gz --strip-components=1 \
    && rm /tmp/cfos.tar.gz \
    && node /opt/cfos/configure-container.mjs

ENV WRANGLER_SEND_METRICS=false \
    VITE_CF_ACCESS_MODE=true \
    CI=true
RUN pnpm install --frozen-lockfile \
    && pnpm exec vp run --cache @gadgets/typed-storage#build \
    && pnpm exec vp run --cache @gadgets/gatekeeper-context#build:app \
    && pnpm exec vp run --cache @gadgets/gatekeeper-scheduler#build:app \
    && pnpm exec vp run --cache @gadgets/workshop-frontend#build:assets \
    && test -s packages/gatekeeper-context/src/generated/app.txt \
    && test -s packages/gatekeeper-scheduler/src/generated/app.txt \
    && test -s packages/workshop-frontend/dist/index.html

ENV PORT=8787
EXPOSE 8787
CMD ["sh", "-c", "exec node scripts/run-dev-server.ts --serve-frontend-assets --port \"$PORT\""]
