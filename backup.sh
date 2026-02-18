#!/bin/bash

# Параметры
BASE="/srv/dev-disk-by-uuid-97a3bbe5-63a2-47c8-9733-e5052e86584b/next"
BACKUP_DIR="$BASE/backup"
KEEP=3   # количество последних бэкапов, которые оставляем

# Создать папку для нового бэкапа
DATE=$(date +%F_%H-%M)
DEST="$BACKUP_DIR/$DATE"
mkdir -p "$DEST"

echo "=== Backup started: $DATE ==="

# 1️⃣ База данных PostgreSQL
docker exec $(docker ps -qf "ancestor=postgres:16") \
  pg_dump -U nc nextcloud > "$DEST/db.sql"

# 2️⃣ Данные пользователей
rsync -Aax "$BASE/data/" "$DEST/data/"

# 3️⃣ Конфигурация Nextcloud
rsync -Aax "$BASE/app/html/config/" "$DEST/config/"

echo "=== Backup completed: $DATE ==="

# 4️⃣ Авто-очистка старых бэкапов
cd "$BACKUP_DIR" || exit
TOTAL=$(ls -1d */ | wc -l)
if [ "$TOTAL" -gt "$KEEP" ]; then
    # Сортируем по имени (датам) и удаляем старые
    ls -1dt */ | tail -n +$((KEEP+1)) | xargs -r rm -rf
    echo "Old backups cleaned, kept last $KEEP backups."
fi

