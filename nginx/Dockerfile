FROM nginx:latest

RUN mkdir -p /app/staticfiles

# Удали дефолтные конфиги
RUN rm -rf /etc/nginx/conf.d/*

# Копируй свой конфиг
COPY nginx.conf /etc/nginx/nginx.conf

# Даём права nginx пользователю (UID 101)
RUN chown -R 101:101 /app/staticfiles && \
    chmod -R 755 /app/staticfiles

EXPOSE 80