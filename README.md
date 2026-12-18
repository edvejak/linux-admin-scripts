**Linux Admin Scripts & Infrastructure Examples**

Набор базовых скриптов и конфигураций для автоматизации повседневных задач системного администратора Linux (Debian / Ubuntu / Astra Linux / AlmaLinux / РЕД ОС).

**Состав репозитория**

1. **`health_check.sh`** — Bash-скрипт комплексной диагностики состояния сервера:
   * Проверка аптайма и средней нагрузки (Load Average).
   * Контроль использования оперативной памяти (RAM) и дискового пространства.
   * Проверка статуса критически важных служб `systemd` (например, `ssh`, `cron`, `nginx`).
   * Вывод предупреждений при превышении пороговых значений.

2. **`log_cleaner.py`** — Python-скрипт для аудита и очистки нестандартных директорий (временные файлы, дампы, логи пользовательских приложений, где не настроен штатный `logrotate`):
   * Поиск устаревших файлов по заданному возрасту (в днях).
   * Поддержка режима безопасного предпросмотра (`--dry-run`) для оценки освобождаемого места без удаления.
   * Удаление старых файлов (`.log`, `.gz`) с подсчетом итогового объема.

3. **`docker-compose.yml`** — Compose-конфигурация (совместимая с **Podman** и **Docker**) для быстрого развертывания веб-сервера Nginx с пробросом портов, проверкой работоспособности (`healthcheck`) и ограничением ресурсов.

4. **`backup_dir.sh`** — Bash-скрипт резервного копирования указанной директории с автоматической ротацией (удалением архивов `.tar.gz` старше заданного количества дней).

5. **`nginx.container`** — декларативный unit-файл **Podman Quadlet** для интеграции rootless-контейнера Nginx напрямую в `systemd` (автозапуск после перезагрузки сервера без фонового демона, с учетом меток SELinux `:Z`).

6. **`nginx-proxy.conf`** — шаблон конфигурации Nginx в режиме Reverse Proxy (обратного прокси) перед локальным бэкендом с передачей реальных IP-адресов клиентов (`X-Real-IP`, `X-Forwarded-For`) и скрытием версии сервера (`server_tokens off`).

7. **`nginx-custom.logrotate`** — пример конфигурации штатной утилиты `logrotate` для ежедневной ротации, сжатия и безопасного переоткрытия логов Nginx без перезапуска веб-сервера (`USR1`).

8. **`ssl_and_http_check.py`** — Python-скрипт проверки HTTP-доступности веб-ресурсов, времени отклика и остатка срока действия SSL-сертификатов.

9. **`ssh_audit.sh`**  — Bash-скрипт аудита безопасности SSH (sshd_config), сводки по попыткам взлома (Failed password, перебор Invalid user), проверки статуса fail2ban и контроля последних успешных входов.

10. **`disk_troubleshoot.sh`** — Bash-скрипт глубокой диагностики дискового пространства: проверка `inodes`, поиск самых тяжелых директорий и удаленных файлов, удерживаемых процессами (`lsof +L1`).

**Быстрый старт**

1. Клонирование и запуск диагностики:

       git clone https://github.com/edvejak/linux-admin-scripts.git
       cd linux-admin-scripts
       chmod +x health_check.sh
       ./health_check.sh

3. Проверка очистки логов (безопасный режим):

       python3
       log_cleaner.py /var/log --days 14 --dry-run

5. Запуск контейнера Nginx с использованием Podman (rootless):

    podman compose up -d

6. Запуск контейнера Nginx с использованием Docker:

    docker compose up -d

6. Резервное копирование директории (на примере `/etc/nginx`):

    sudo ./backup_dir.sh /etc/nginx /var/backups/custom

7. Подключение контейнера через Podman Quadlet (`systemd`):

       mkdir -p ~/.config/containers/systemd
       cp nginx.container ~/.config/containers/systemd/
       systemctl --user daemon-reload
       systemctl --user start nginx.service

8. Проверка доступности сайтов и SSL-сертификатов:

    python3 ssl_and_http_check.py selectel.ru github.com

9. Аудит безопасности SSH и поиск «пожирателей» диска:**

       chmod +x ssh_audit.sh disk_troubleshoot.sh
       sudo ./ssh_audit.sh
       sudo ./disk_troubleshoot.sh /var


