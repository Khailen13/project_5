# Базовый образ
FROM python:3.13-slim

# Создание системного пользователя с явным указанием UID/GID
RUN groupadd -r appuser -g 999 && \
    useradd -r -u 999 -g appuser appuser

# Настройка рабочей директории
WORKDIR /app

# Создание директории для SSL-сертификатов (без копирования файлов)
RUN mkdir -p /etc/nginx/ssl && \
    chmod 755 /etc/nginx/ssl

# Создание всех необходимых директорий с правильными правами
RUN mkdir -p \
    /app/static \
    /app/staticfiles \
    /app/media \
    /app/logs \
    && chown -R 999:999 /app \
    && chmod -R 775 /app

# Установка системных зависимостей
RUN apt-get update && \
    apt-get install -y \
    gcc \
    libpq-dev \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Создание директории для кэша
RUN mkdir -p /home/appuser/.cache && \
    chown -R 999:999 /home/appuser/.cache && \
    chmod -R 755 /home/appuser/.cache

# Обработка SSL-сертификатов через переменные окружения
ARG SSL_CERT_PATH=/etc/nginx/ssl/cert.pem
ARG SSL_KEY_PATH=/etc/nginx/ssl/privkey.pem

# Копирование requirements.txt и установка зависимостей
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Явное создание и настройка прав для staticfiles
RUN mkdir -p /app/staticfiles && \
    chown -R 999:999 /app/staticfiles && \
    chmod -R 775 /app/staticfiles

# Копирование кода с правильным владельцем
COPY --chown=999:999 . .

# Переключение на пользователя appuser
USER appuser

# Экспозиция порта
EXPOSE 8000

# Команда для запуска
CMD ["gunicorn", "config.wsgi:application", "-b", "0.0.0.0:8000"]
