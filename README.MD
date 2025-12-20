# SPA веб-приложение
## Описание:
Созданы следующие модели:
1. Пользователь (приложение users):
* все поля от обычного пользователя, но авторизацию заменить на email;
* телефон;
* город;
* аватарка.
2. Платежи (приложение users):
* пользователь,
* дата оплаты,
* оплаченный курс или урок,
* сумма оплаты,
* способ оплаты: наличные или перевод на счет.
3. Курс (приложение lms):
* название,
* превью (картинка),
* описание,
* стоимость.
4. Урок (приложение lms):
* название,
* описание,
* превью (картинка),
* ссылка на видео,
* стоимость.
5. Подписка (приложение lms)
* пользователь,
* курс.

Урок и курс - это связанные между собой сущности.
Уроки складываются в курс, в одном курсе может быть много уроков.

При реализации CRUD для курса использованы Viewsets, а для урока - Generic-классы.

Для уроков предусмотрена дополнительная проверка на отсутствие в материалах ссылок на сторонние ресурсы, кроме youtube.com

Для модели курса добавлены поля вывода количества уроков и их имен.

Для вывода всех уроков и курсов реализована пагинация.

Добавлена возможность фильтрации списка платежей с возможностями:
* менять порядок сортировки по дате оплаты,
* фильтровать по курсу или уроку,
* фильтровать по способу оплаты.

Обязательным условием для выполнения любой операций, кроме входа и регистрации, является аутентификация.

Введены дополнительные ограничения прав пользователей.
1. Доступ ко списку курсов и уроков есть у всех пользователей. 
2. Обычные пользователи могут создать курс или урок,
но доступ к просмотру детальной информации, редактированию и удалению есть только у создателя материала.
3. У группы модераторов есть доступ к просмотру детальной информации о курсе и уроке, но нет прав для создания и удаления.

Административная панель Django доступна по адресу http://<server-ip>/admin/

API-документации доступна по адресам:
* http://<server-ip>/swagger/
* http://<server-ip>/redoc/

Подключена возможность оплаты курсов через https://stripe.com/docs/api.

Добавлена асинхронная рассылка писем пользователям-подписчикам об обновлении материалов курса.

Добавлена фоновая задача по блокировке пользователей при неактивности на сайте более 1 месяца.
## Установка:
### Создание копии репозитория (fork)
* Зайдите на репозиторий https://github.com/Khailen13/project_5.git
* Нажмите кнопку **"Fork"** в правом верхнем углу GitHub
* Создайте копию в своем аккаунте: `ваш-логин/project_5.git`

### Клонирование репозитория на локальный компьютер
Клонирование репозитория на локальный компьютер можете выполнить с использованием команды:
```
git clone -b feature/homework_35_2 https://github.com/ВАШ-ЛОГИН/project_5.git
```
### Настройка переменных окружения (локально)
В корне проекта создайте файл .env путем копирования файла .env.sample.
Укажите значения для всех переменных окружения:
* Django (SECRET_KEY, DEBUG)
* PostgresQL (POSTGRES_DB, POSTGRES_USER, POSTGRES_PASSWORD, POSTGRES_HOST, POSTGRES_PORT)
* Stripe (STRIPE_API_KEY)
* Celery (CELERY_BROKER_URL, CELERY_RESULT_BACKEND)
* ЯндексID (EMAIL_HOST_USER, EMAIL_HOST_PASSWORD)
* Docker Hub (DOCKER_HUB_USERNAME)
### Настройка GitHub Actions Secrets
Файл .env с переменными окружения на сервере создается по GitHub Actions Secrets.

Добавить "секреты" в своем репозитории можно вручную: Settings → Secrets and variables → Actions.

Для автоматического создания секретов c использованием GitHub CLI для переменных окружения .env
в проекте добавлен специальный модуль /scripts/sync_secrets.py.
Запустить модуль можно после установки GitHub CLI и авторизации:
````
# Авторизация после установки GitHub CLI
gh auth login

# Запустите скрипт синхронизации
python3 scripts/sync_secrets.py
```` 
**Кроме переменных окружения в GitHub Actions Secrets необходимо добавить**:
* DOCKER_HUB_ACCESS_TOKEN (токен Docker Hub - Personal access tokens)
* SERVER_IP (IP сервера)
* SSH_KEY (закрытая часть SSH-ключа для соединения с сервером, открытая часть - на сервере)
* SSH_USER (пользователь SSH-ключа - указывается на сервере)

### Настройка сервера
Развертывание приложения на удаленном сервере (первое и последующие) выполняется через GitHub Actions.
#### Предварительная настройка (выполнить ДО первого деплоя)
1. Установка Docker и Docker compose (плагин).
Инструкции по установке см. на официальном сайте docs.docker.com.
Например, инструкции для docker (ubuntu) и docker compose (linux) доступны на страницах https://docs.docker.com/engine/install/ubuntu/ и
https://docs.docker.com/compose/install/linux/, соответственно.

После установки проверьте:
```
docker --version
docker compose version
```
2. Добавление пользователя в группу 'docker':
```commandline
sudo usermod -aG docker $USER
newgrp docker
```
3. Настройка фаервола (UFW) и портов

Выполните следующие команды:
```commandline
sudo ufw allow 22/tcp
sudo ufw enable
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw status verbose
```
4. Настройка автоматического перезапуска контейнеров

Systemd сервис для Web и Nginx:
```commandline
USER_NAME=$(whoami)
PROJECT_DIR="/home/$USER_NAME/project"

sudo tee /etc/systemd/system/docker-frontend.service << EOF
[Unit]
Description=Docker Frontend (Web + Nginx)
Requires=docker.service
After=docker.service

[Service]
Type=simple
WorkingDirectory=$PROJECT_DIR
ExecStart=/usr/bin/docker compose up web nginx
ExecStop=/usr/bin/docker compose stop web nginx
Restart=always
RestartSec=10
User=$USER_NAME
Group=$USER_NAME

[Install]
WantedBy=multi-user.target
EOF

sudo systemctl daemon-reload
```
Cron задачи для Celery и Celery Beat:
```commandline
USER_NAME=$(whoami)
crontab -l | grep -v "docker compose up" | crontab -
(crontab -l 2>/dev/null; echo "*/5 * * * * cd /home/$USER_NAME/project && docker compose up -d celery celery_beat 2>&1 >/dev/null") | crontab -
crontab -l
```
#### ПОСЛЕ успешного первого деплоя
5. Включение Systemd сервиса
Выполните только после того, как docker compose up -d успешно запустил контейнеры:
````commandline
# Все контейнеры должны быть в статусе "Up"
docker compose ps
# Веб-приложение должно быть доступно
curl -I http://localhost:80
````
```commandline
sudo systemctl enable --now docker-frontend.service
sudo systemctl status docker-frontend.service
```
### Деплой
Для выполнения автоматического деплоя через GitHub Actions необходимо выполнить push актуальной ветки с локального репозитория на удаленный.
Информацию о процессе деплоя можно увидеть в Actions репозитория на GitHub.

## Использование:
После развертывания сервера в браузере будут доступны следующие страницы:
* http://<server-ip>/ или http://<server-ip>/swagger/ (API-документация Swagger)
* http://<server-ip>/ (API-документация ReDoc)
* http://<server-ip>/admin/ (админ-панель)

## Документация:
Для получения дополнительной информации обратитесь к [документации].

## Тестирование:
Отчет о тестировании находится в файле "index.html" в папке htmlcov.

## Лицензия:
Этот проект лицензирован по [лицензии MIT].
