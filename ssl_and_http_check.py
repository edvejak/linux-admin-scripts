#!/usr/bin/env python3
"""
Проверка HTTP-доступности сайтов и остатка срока действия SSL-сертификатов.
Пример запуска:
    python3 ssl_and_http_check.py example.com selectel.ru github.com
"""

import socket
import ssl
import sys
import time
import urllib.request
import urllib.error
from datetime import datetime, timezone

WARN_DAYS = 14

def check_ssl_expiry(hostname: str, port: int = 443) -> int:
    context = ssl.create_default_context()
    with socket.create_connection((hostname, port), timeout=5) as sock:
        with context.wrap_socket(sock, server_hostname=hostname) as ssock:
            cert = ssock.getpeercert()
            expire_str = cert["notAfter"]
            expire_date = datetime.strptime(expire_str, "%b %d %H:%M:%S %Y %Z").replace(tzinfo=timezone.utc)
            days_left = (expire_date - datetime.now(timezone.utc)).days
            return days_left

def check_http(hostname: str) -> tuple[int, float]:
    url = f"https://{hostname}"
    req = urllib.request.Request(url, headers={"User-Agent": "LinuxAdminCheck/1.0"})
    start = time.monotonic()
    try:
        with urllib.request.urlopen(req, timeout=10) as resp:
            elapsed_ms = (time.monotonic() - start) * 1000
            return resp.status, elapsed_ms
    except urllib.error.HTTPError as e:
        elapsed_ms = (time.monotonic() - start) * 1000
        return e.code, elapsed_ms

def main() -> None:
    domains = sys.argv[1:] or ["selectel.ru", "github.com"]
    print(f"{'ДОМЕН':<25} | {'HTTP':<6} | {'ОТВЕТ':<9} | {'SSL ОСТАЛОСЬ'}")
    print("-" * 68)

    for domain in domains:
        domain = domain.replace("https://", "").replace("http://", "").strip("/")
        try:
            status, ms = check_http(domain)
            days = check_ssl_expiry(domain)
            ssl_note = f"{days} дн." + (" [ВНИМАНИЕ!]" if days < WARN_DAYS else " [OK]")
            print(f"{domain:<25} | {status:<6} | {ms:>6.0f} ms | {ssl_note}")
        except Exception as err:
            print(f"{domain:<25} | ОШИБКА | {'-':<9} | {err}")

if __name__ == "__main__":
    main()
