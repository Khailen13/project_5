1. Остановить и удалить все контейнеры:
```commandline
docker-compose down --rmi all --volumes
```
2. Очистить системный кэш:
```
docker system prune --all --force --volumes
```
3. Собрать образы с нуля:
```
docker-compose build --no-cache
```
mkdir -p project_5/staticfiles
chmod -R 755 project_5/staticfiles


4. Запустить контейнеры:
```
docker-compose up -d
```
5. Проверить статус контейнеров:
```commandline
docker-compose ps
```
6. Войдите в контейнер как root:
```commandline
docker-compose exec -u root web bash
```
7. Измените владельца директории:
```commandline
chown -R appuser:appuser /app/staticfiles
chmod -R 755 /app/staticfiles
```
