# Build better-sqlite3 on a supported Node version with native build tools.
FROM node:22-bookworm-slim AS build

WORKDIR /app

RUN apt-get update \
    && apt-get install -y --no-install-recommends python3 make g++ \
    && rm -rf /var/lib/apt/lists/*

COPY backend/package*.json ./
RUN npm ci --omit=dev && npm cache clean --force

# Runtime image
FROM node:22-bookworm-slim

WORKDIR /app

ENV NODE_ENV=production \
    PORT=8080 \
    HOST=0.0.0.0 \
    DB_PATH=/data/miet_seating.db

# SQLite CLI is optional for the app, but useful for Fly console diagnostics.
RUN apt-get update \
    && apt-get install -y --no-install-recommends sqlite3 \
    && rm -rf /var/lib/apt/lists/* \
    && groupadd --system --gid 1001 nodejs \
    && useradd --system --uid 1001 --gid nodejs --home-dir /app miet \
    && mkdir -p /data /frontend \
    && chown -R miet:nodejs /app /data /frontend

COPY --from=build --chown=miet:nodejs /app/node_modules ./node_modules
COPY --chown=miet:nodejs backend/ ./
COPY --chown=miet:nodejs frontend/ /frontend/

USER miet

EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD node -e "require('http').get('http://127.0.0.1:8080/', (r) => { process.exit(r.statusCode === 200 ? 0 : 1); }).on('error', () => process.exit(1))"

CMD ["node", "server.js"]
