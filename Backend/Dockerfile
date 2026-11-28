FROM node:22-alpine
WORKDIR /app

# Install dependencies first so this layer is cached between builds.
# --omit=dev leaves out anything listed under devDependencies.
COPY package.json package-lock.json ./
RUN npm ci --omit=dev

COPY . .

# Runtime defaults (safe to publish). Override with `docker run -e NAME=value`.
# NODE_ENV=production makes the server refuse to start without a strong JWT_SECRET.
# Secrets are NOT set here: pass JWT_SECRET, DB_PASSWORD and ADMIN_PASSWORD at run time.
# The database connection (DB_HOST, DB_NAME, DB_USER, DB_PASSWORD) is also passed at run time.
ENV NODE_ENV=production \
    PORT=3000 \
    UPLOAD_DIR=/app/uploads

# Uploaded photos and documents are written here. Mount a volume on it to keep them.
# Created before USER node so the unprivileged user can write to it.
RUN mkdir -p /app/uploads && chown node:node /app/uploads
USER node

EXPOSE 3000

# Ready once the server is listening and can reach PostgreSQL (the migrations run before it listens).
HEALTHCHECK --interval=15s --timeout=5s --start-period=40s --retries=5 \
  CMD wget -qO- "http://127.0.0.1:${PORT}/api/health" > /dev/null || exit 1

# Run node directly (not `npm start`) so SIGTERM reaches the server and it shuts down cleanly.
CMD ["node", "src/server.js"]
