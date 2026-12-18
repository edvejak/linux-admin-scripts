#!/usr/bin/env bash
# Скрипт базового мониторинга состояния Linux-сервера и ключевых служб

set -euo pipefail

DISK_THRESHOLD=85
SERVICES=("ssh" "cron")

echo "=========================================="
echo " Отчет о состоянии сервера: $(hostname)"
echo " Дата: $(date '+%Y-%m-%d %H:%M:%S')"
echo "=========================================="

# 1. Аптайм и Load Average
echo -e "\n[1] Uptime и нагрузка (Load Average):"
uptime

# 2. Оперативная память
echo -e "\n[2] Использование оперативной памяти (MB):"
free -m | awk 'NR==1 || NR==2 {print}'

# 3. Дисковое пространство
echo -e "\n[3] Дисковое пространство:"
df -h -x tmpfs -x devtmpfs | awk 'NR==1 || /^\// {print}'

# Проверка превышения порога заполнения диска
while read -r usage mount; do
    percent=${usage%\%}
    if [ "$percent" -ge "$DISK_THRESHOLD" ]; then
        echo "ВНИМАНИЕ: Раздел $mount заполнен на ${percent}% (порог: ${DISK_THRESHOLD}%)"
    fi
done < <(df -h -x tmpfs -x devtmpfs | awk 'NR>1 && /^\// {print $5, $6}')

# 4. Проверка статуса служб systemd
echo -e "\n[4] Статус системных служб:"
if command -v systemctl >/dev/null 2>&1; then
    for service in "${SERVICES[@]}"; do
        if systemctl is-active --quiet "$service"; then
            echo "  [OK]   $service — запущена"
        else
            echo "  [FAIL] $service — остановлена или не найдена"
        fi
    done
else
    echo "  systemctl недоступен в данной среде"
fi

echo -e "\n=========================================="
