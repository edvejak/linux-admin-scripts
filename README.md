# linux-admin-scripts
Bash and Python scripts for Linux server monitoring, log cleanup, and Docker Compose Nginx setup

# Linux Admin Scripts & Infrastructure Examples

Набор базовых скриптов и конфигураций для автоматизации повседневных задач системного администратора Linux (Ubuntu/Debian/AlmaLinux).

## Состав репозитория

1. **`health_check.sh`** — Bash-скрипт комплексной диагностики состояния сервера:
   - Проверка аптайма и средней нагрузки (Load Average).
   - Контроль использования оперативной памяти (RAM) и дискового пространства.
   - Проверка статуса критически важных служб `systemd` (например, `nginx`, `ssh`, `docker`).
   - Вывод предупреждений при превышении пороговых значений.

2. **`log_cleaner.py`** — Python-скрипт для обслуживания директорий с логами:
   - Поиск устаревших файлов логов по заданному возрасту (в днях).
   - Поддержка режима безопасного предпросмотра (`--dry-run`) перед удалением.
   - Архивация или удаление старых файлов с подсчетом освобожденного места.

3. **`docker-compose.yml`** — Конфигурация для быстрого развертывания веб-сервера Nginx в Docker с пробросом портов, кастомной конфигурацией и ограничением ресурсов.

## Быстрый старт

```bash
git clone https://github.com
cd linux-admin-scripts
chmod +x health_check.sh
./health_check.sh
```
