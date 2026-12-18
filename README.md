Linux Admin Scripts & Infrastructure Examples

Набор базовых скриптов и конфигураций для автоматизации повседневных задач системного администратора Linux (Debian / Ubuntu / Astra Linux / AlmaLinux / РЕД ОС).

Состав репозитория

1. health_check.sh — Bash-скрипт комплексной диагностики состояния сервера:
	• Проверка аптайма и средней нагрузки (Load Average).
	• Контроль использования оперативной памяти (RAM) и дискового пространства.
	• Проверка статуса критически важных служб systemd (например, ssh, cron, nginx).
	• Вывод предупреждений при превышении пороговых значений.
2. log_cleaner.py — Python-скрипт для обслуживания директорий с логами:
	• Поиск устаревших файлов логов по заданному возрасту (в днях).
	• Поддержка режима безопасного предпросмотра (--dry-run) перед удалением.
	• Удаление старых файлов (.log, .gz) с подсчетом освобожденного дискового пространства.
3. docker-compose.yml — Compose-конфигурация (совместимая с Podman и Docker) для быстрого развертывания веб-сервера Nginx с пробросом портов, проверкой работоспособности (healthcheck) и ограничением ресурсов.

Быстрый старт


1. Клонирование и запуск диагностики

bash
git clone https://github.com/edvejak/linux-admin-scripts.git
cd linux-admin-scripts
chmod +x health_check.sh
./health_check.sh

2. Проверка очистки логов (безопасный режим)

bash
python3 log_cleaner.py /var/log --days 14 --dry-run

3. Запуск контейнера Nginx (через Podman или Docker)

bash
# С использованием Podman (rootless):
podman compose up -d

# Или с использованием Docker:
docker compose up -d
