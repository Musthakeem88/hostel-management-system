FROM nginx:1.28-alpine

# nginx.conf serves the app and proxies /api to the "backend" service (see docker-compose.yml).
COPY nginx.conf /etc/nginx/conf.d/default.conf

# There is no build step: copy only the files the browser needs
# (so Dockerfile, nginx.conf and other tooling files are never served).
COPY index.html /usr/share/nginx/html/index.html
COPY css /usr/share/nginx/html/css
COPY js /usr/share/nginx/html/js

EXPOSE 80

HEALTHCHECK --interval=15s --timeout=5s --start-period=10s --retries=3 \
  CMD wget -qO- http://127.0.0.1/healthz > /dev/null || exit 1
