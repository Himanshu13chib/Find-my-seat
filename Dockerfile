# Dockerfile for MIET Seating System (Fly.io)
FROM node:20-alpine

WORKDIR /app

# Install SQLite3
RUN apk add --no-cache sqlite

# Copy package files from backend
COPY backend/package*.json ./
RUN npm ci --omit=dev && npm cache clean --force

# Copy application code
COPY backend/ ./

# Frontend needs to be at ../frontend relative to backend
COPY frontend/ ../frontend/

# Create non-root user
RUN addgroup --system --gid 1001 nodejs && \
    adduser --system --uid 1001 miet && \
    chown -R miet:nodejs /app

USER miet

EXPOSE 8080

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD node -e "require('http').get('http://localhost:8080/', (r) => {process.exit(r.statusCode === 200 ? 0 : 1)})"

CMD ["node", "server.js"]
