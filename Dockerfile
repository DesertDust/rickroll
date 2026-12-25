FROM docker.io/nginxinc/nginx-unprivileged:1.27.4-alpine
USER root
COPY --chown=101:101 nginx.conf /etc/nginx/nginx.conf
COPY --chown=101:101 index.html styles.css app.js /usr/share/nginx/html/
RUN chmod 0644 /etc/nginx/nginx.conf /usr/share/nginx/html/*
USER 101:101
EXPOSE 8080
