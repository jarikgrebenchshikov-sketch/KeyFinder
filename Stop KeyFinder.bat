@echo off
chcp 65001 >nul
taskkill /FI "WINDOWTITLE eq KeyFinder Backend*" /T /F >nul 2>&1
taskkill /FI "WINDOWTITLE eq KeyFinder Frontend*" /T /F >nul 2>&1
set "STILL_RUNNING="
curl.exe --fail --silent --max-time 2 --output NUL http://127.0.0.1:8000/api/health >nul 2>&1
if not errorlevel 1 set "STILL_RUNNING=1"
curl.exe --fail --silent --max-time 2 --output NUL http://127.0.0.1:3000 >nul 2>&1
if not errorlevel 1 set "STILL_RUNNING=1"
if defined STILL_RUNNING (
    echo Не удалось закрыть серверы автоматически. Закройте окна Backend и Frontend вручную.
) else (
    echo Серверы KeyFinder остановлены.
)
ping -n 2 127.0.0.1 >nul
