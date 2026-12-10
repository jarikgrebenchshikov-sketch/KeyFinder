@echo off
setlocal
chcp 65001 >nul
set "ROOT=%~dp0"
cd /d "%ROOT%"

echo Запуск KeyFinder...

if not exist "backend\.venv\Scripts\python.exe" (
    echo Создаю виртуальное окружение Python...
    py -3 -m venv "backend\.venv"
    if errorlevel 1 goto :python_error
)

if not exist "backend\.venv\Scripts\python.exe" goto :python_error

if not exist "backend\.venv\Lib\site-packages\fastapi" goto :install_backend_dependencies
if not exist "backend\.venv\Lib\site-packages\uvicorn" goto :install_backend_dependencies
if not exist "backend\.venv\Lib\site-packages\python_multipart" goto :install_backend_dependencies
if not exist "backend\.venv\Lib\site-packages\librosa" goto :install_backend_dependencies
if not exist "backend\.venv\Lib\site-packages\soundfile.py" goto :install_backend_dependencies
if not exist "backend\.venv\Lib\site-packages\scipy" goto :install_backend_dependencies
if not exist "backend\.venv\Lib\site-packages\numpy" goto :install_backend_dependencies
goto :backend_dependencies_ready

:install_backend_dependencies
    echo Устанавливаю зависимости backend. Это нужно только при первом запуске...
    "backend\.venv\Scripts\python.exe" -m pip install -r "backend\requirements.txt"
    if errorlevel 1 goto :dependency_error

:backend_dependencies_ready

if not exist "frontend\node_modules\next\dist\bin\next" (
    echo Устанавливаю зависимости frontend. Это нужно только при первом запуске...
    call npm.cmd install --prefix "frontend"
    if errorlevel 1 goto :dependency_error
)

set "API_RUNNING="
set "WEB_RUNNING="
curl.exe --fail --silent --max-time 2 --output NUL http://127.0.0.1:8000/api/health >nul 2>&1
if not errorlevel 1 set "API_RUNNING=1"
curl.exe --fail --silent --max-time 2 --output NUL http://127.0.0.1:3000 >nul 2>&1
if not errorlevel 1 set "WEB_RUNNING=1"

if not defined API_RUNNING start "KeyFinder Backend" /D "%ROOT%backend" cmd.exe /k ""%ROOT%backend\.venv\Scripts\python.exe" -m uvicorn app.main:app --reload"
if not defined WEB_RUNNING start "KeyFinder Frontend" /D "%ROOT%frontend" cmd.exe /k "npm.cmd run dev -- --port 3000"

echo Ожидаю запуск сайта...
for /L %%i in (1,1,30) do (
    curl.exe --fail --silent --max-time 2 --output NUL http://127.0.0.1:3000 && curl.exe --fail --silent --max-time 2 --output NUL http://127.0.0.1:8000/api/health
    if not errorlevel 1 goto :open_site
    ping -n 2 127.0.0.1 >nul
)

echo Frontend или backend не ответил вовремя. Проверьте окна Backend и Frontend на сообщения об ошибках.
pause
exit /b 1

:open_site
echo KeyFinder запущен: http://localhost:3000
start "" "http://localhost:3000"
exit /b 0

:python_error
echo Не удалось создать виртуальное окружение. Установите Python 3 и проверьте команду py.
pause
exit /b 1

:dependency_error
echo Не удалось установить зависимости. Проверьте подключение к интернету и сообщения выше.
pause
exit /b 1
