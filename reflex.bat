@echo off
REM ═══════════════════════════════════════════════════════════════════════════════
REM reflex.bat — Windows 命令行启动 Reflex 应用
REM 用法:
REM   reflex.bat               默认端口 8000
REM   reflex.bat 3000          指定端口
REM ═══════════════════════════════════════════════════════════════════════════════
setlocal
set "SCRIPT_DIR=%~dp0"
set "VENV_PYTHON=%SCRIPT_DIR%.venv\Scripts\python.exe"

if not exist "%VENV_PYTHON%" (
    echo 虚拟环境不存在，请先运行: setup.bat
    exit /b 1
)

set "PYTHONPATH=%SCRIPT_DIR%oaepp;%SCRIPT_DIR%"
set "PORT=8000"
if not "%1"=="" set "PORT=%1"

echo ==========================================
echo   OA-EPP Reflex 应用
echo   http://localhost:%PORT%
echo ==========================================
echo   按 Ctrl+C 停止
echo.

cd /d "%SCRIPT_DIR%oaepp"
"%VENV_PYTHON%" -m reflex run --backend-port %PORT%
