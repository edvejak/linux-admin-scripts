#!/usr/bin/env bash
# Расширенный аудит безопасности SSH-сервера и сводка по попыткам нелегальной авторизации

set -euo pipefail

SSHD_CONFIG="/etc/ssh/sshd_config"

echo "=========================================="
echo " Аудит безопасности SSH: $(hostname)"
echo " Дата отчета: $(date '+%Y-%m-%d %H:%M:%S')"
echo "=========================================="

# 1. Проверка ключевых параметров конфигурации sshd
echo -e "\n[1] Ключевые параметры $SSHD_CONFIG:"
if [ -r "$SSHD_CONFIG" ]; then
    for param in PermitRootLogin PasswordAuthentication PubkeyAuthentication Port; do
        val=$(grep -iE "^[[:space:]]*${param}[[:space:]]+" "$SSHD_CONFIG" | tail -n 1 || true)
        if [ -n "$val" ]; then
            echo "  $val"
        else
            echo "  $param: значение по умолчанию (не задано явно)"
        fi
    done
else
    echo "  Нет прав на чтение $SSHD_CONFIG (запустите с sudo)"
fi

# Функция получения логов SSH из доступного источника
get_ssh_logs() {
    if [ -r /var/log/auth.log ]; then
        cat /var/log/auth.log
    elif [ -r /var/log/secure ]; then
        cat /var/log/secure
    elif command -v journalctl >/dev/null 2>&1; then
        journalctl -u ssh -u sshd --no-pager 2>/dev/null || true
    fi
}

LOGS=$(get_ssh_logs)

# 2. Общая сводка и топ атакующих IP (Failed password + Invalid user)
echo -e "\n[2] Топ-5 IP-адресов с попытками нелегального входа:"
if [ -n "$LOGS" ]; then
    FAILED_COUNT=$(echo "$LOGS" | grep -cE "Failed password|Invalid user" || true)
    echo "  Всего зафиксировано неудачных попыток: $FAILED_COUNT"
    echo "$LOGS" | grep -E "Failed password|Invalid user" \
        | grep -oE '([0-9]{1,3}\.){3}[0-9]{1,3}' \

        | sort | uniq -c | sort -nr | head -n 5 \
        | awk '{printf "  %6s попыток — IP: %s\n", $1, $2}' || echo "  Подозрительных IP не найдено"
else
    echo "  Логи аутентификации недоступны (требуются права sudo)"
fi

# 3. Топ перебираемых несуществующих имен пользователей (Invalid user)
echo -e "\n[3] Топ-5 атакуемых несуществующих логинов (Invalid user):"
if [ -n "$LOGS" ]; then
    echo "$LOGS" | grep "Invalid user" \
        | sed -E 's/.*Invalid user ([^ ]+) from.*/\1/' \

        | sort | uniq -c | sort -nr | head -n 5 \
        | awk '{printf "  %6s попыток — логин: %s\n", $1, $2}' || echo "  Попыток перебора логинов не найдено"
fi

# 4. Проверка активности системы защиты Fail2ban
echo -e "\n[4] Статус защиты Fail2ban (SSH):"
if command -v fail2ban-client >/dev/null 2>&1; then
    if systemctl is-active --quiet fail2ban; then
        fail2ban-client status sshd 2>/dev/null | grep -E "Currently banned|Total banned" || echo "  Fail2ban активен (джейл sshd не настроен)"
    else
        echo "  [ВНИМАНИЕ] Служба fail2ban установлена, но остановлена!"
    fi
else
    echo "  Fail2ban не установлен в системе"
fi

# 5. Последние успешные входы (контроль несанкционированного доступа)
echo -e "\n[5] Последние 5 успешных входов в систему (last):"
if command -v last >/dev/null 2>&1; then
    last -n 5 -a | head -n 5 | sed 's/^/  /'
fi

echo -e "\n=========================================="
