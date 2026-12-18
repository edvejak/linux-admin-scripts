#!/usr/bin/env python3
"""
Утилита для поиска и удаления устаревших файлов логов в указанной директории.
Пример запуска:
    python3 log_cleaner.py /var/log/myapp --days 14 --dry-run
"""

import argparse
import os
import time
from pathlib import Path


def format_size(size_bytes: int) -> str:
    for unit in ("B", "KB", "MB", "GB"):
        if size_bytes < 1024:
            return f"{size_bytes:.2f} {unit}"
        size_bytes /= 1024
    return f"{size_bytes:.2f} TB"


def clean_old_logs(target_dir: Path, days: int, dry_run: bool) -> None:
    if not target_dir.exists() or not target_dir.is_dir():
        print(f"Ошибка: директория '{target_dir}' не существует.")
        return

    cutoff_time = time.time() - (days * 86400)
    total_freed = 0
    files_count = 0

    mode_label = "[ТЕСТОВЫЙ РЕЖИМ / DRY-RUN]" if dry_run else "[УДАЛЕНИЕ]"
    print(f"{mode_label} Поиск файлов старше {days} дн. в {target_dir}...\n")

    for root, _, files in os.walk(target_dir):
        for filename in files:
            if not (filename.endswith(".log") or filename.endswith(".gz")):
                continue

            filepath = Path(root) / filename
            try:
                stat = filepath.stat()
                if stat.st_mtime < cutoff_time:
                    file_size = stat.st_size
                    if dry_run:
                        print(f"Будет удален: {filepath} ({format_size(file_size)})")
                    else:
                        filepath.unlink()
                        print(f"Удален: {filepath} ({format_size(file_size)})")
                    total_freed += file_size
                    files_count += 1
            except OSError as err:
                print(f"Не удалось обработать {filepath}: {err}")

    print(f"\nИтого файлов: {files_count}, объем: {format_size(total_freed)}")


def main() -> None:
    parser = argparse.ArgumentParser(description="Очистка устаревших лог-файлов")
    parser.add_argument("directory", type=Path, help="Путь к директории с логами")
    parser.add_argument("--days", type=int, default=30, help="Удалять файлы старше N дней (по умолчанию 30)")
    parser.add_argument("--dry-run", action="store_true", help="Показать список файлов без реального удаления")

    args = parser.parse_args()
    clean_old_logs(args.directory, args.days, args.dry_run)


if __name__ == "__main__":
    main()
