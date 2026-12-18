#!/usr/bin/env bash
# Аудит базовой безопасности SSH-сервера и анализ неудачных попыток входа

set -euo pipefail

SSHD_CONFIG="/etc/ssh/sshd_config"

echo "=========================================="
echo " Аудит безопасности SSH: $(hostname)"
echo "=========================================="

# 1. Проверка ключевых параметров конфигурации sshd
echo -e "\n[1] Проверка параметров $SSHD_CONFIG:"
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

# 2. Топ IP-адресов с неудачными попытками входа (auth.log / secure / journalctl)
echo -e "\n[2] Топ-5 IP с неудачными попытками входа (Failed password):"
if [ -r /var/log/auth.log ]; then
    grep "Failed password" /var/log/auth.log 2>/dev/null \
        | grep -oE '([0-9]{1,3}\.){3}[0-9]{1,3}' \

        | sort | uniq -c | sort -nr | head -n 5 || echo "  Неудачных попыток не найдено"
elif [ -r /var/log/secure ]; then
    grep "Failed password" /var/log/secure 2>/dev/null \
        | grep -oE '([0-9]{1,3}\.){3}[0-9]{1,3}' \

        | sort | uniq -c | sort -nr | head -n 5 || echo "  Неудачных попыток не найдено"
elif command -v journalctl >/dev/null 2>&1; then
    journalctl -u ssh -u sshd --no-pager 2>/dev/null \
        | grep "Failed password" \
        | grep -oE '([0-9]{1,3}\.){3}[0-9]{1,3}' \

        | sort | uniq -c | sort -nr | head -n 5 || echo "  Неудачных попыток не найдено"
else
    echo "  Логи аутентификации недоступны (требуются права sudo)"
fi

echo -e "\n=========================================="
