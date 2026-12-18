#!/usr/bin/env bash
# Скрипт создания резервной копии директории с автоматическим удалением архивов старше N дней

set -euo pipefail

SOURCE_DIR="${1:-/etc/nginx}"
BACKUP_DIR="${2:-/var/backups/custom}"
RETENTION_DAYS=7
TIMESTAMP=$(date '+%Y-%m-%d_%H-%M-%S')
ARCHIVE_NAME="$(basename "$SOURCE_DIR")_${TIMESTAMP}.tar.gz"

if [ ! -d "$SOURCE_DIR" ]; then
    echo "Ошибка: исходная директория $SOURCE_DIR не найдена." >&2
    exit 1
fi

mkdir -p "$BACKUP_DIR"

echo "[$(date '+%H:%M:%S')] Создание архива $BACKUP_DIR/$ARCHIVE_NAME..."
tar -czf "$BACKUP_DIR/$ARCHIVE_NAME" -C "$(dirname "$SOURCE_DIR")" "$(basename "$SOURCE_DIR")"

echo "[$(date '+%H:%M:%S')] Удаление бэкапов старше $RETENTION_DAYS дн..."
find "$BACKUP_DIR" -name "$(basename "$SOURCE_DIR")_*.tar.gz" -type f -mtime +"$RETENTION_DAYS" -delete

echo "[$(date '+%H:%M:%S')] Готово. Текущие копии:"
ls -lh "$BACKUP_DIR"
