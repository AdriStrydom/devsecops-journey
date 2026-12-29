FROM nginxinc/nginx-unprivileged:alpine
USER root/nRUN apk add --no-cache --upgrade brotli-libs
COPY site/index.html /usr/share/nginx/html/index.html
EXPOSE 8080
USER 101
HEALTHCHECK --interval=30s --timeout=3s CMD wget -q -O /dev/null http://127.0.0.1:8080/ || exit 1
