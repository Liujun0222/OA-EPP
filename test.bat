@echo off
REM ═══════════════════════════════════════════════════════════════════════════════
REM test.bat — Windows 命令行测试脚本
REM 用法:
REM   test.bat                 全部测试
REM   test.bat 021             F-S-021 版本功能测试
REM ═══════════════════════════════════════════════════════════════════════════════
setlocal
set "SCRIPT_DIR=%~dp0"
set "VENV_PYTHON=%SCRIPT_DIR%.venv\Scripts\python.exe"

if not exist "%VENV_PYTHON%" (
    echo 虚拟环境不存在，请先运行: setup.bat
    exit /b 1
)

set "PYTHONPATH=%SCRIPT_DIR%oaepp;%SCRIPT_DIR%backend;%SCRIPT_DIR%"
cd /d "%SCRIPT_DIR%"

if "%1"=="" (
    echo ==========================================
    echo   OA-EPP 测试: 全部
    echo ==========================================
    "%VENV_PYTHON%" -m pytest tests\reflex\ -v --tb=short --color=yes
) else if "%1"=="021" (
    echo ==========================================
    echo   OA-EPP 测试: F-S-021
    echo ==========================================
    "%VENV_PYTHON%" -m pytest tests\reflex\test_F_S_021_versions.py -v --tb=short --color=yes
) else (
    echo ==========================================
    echo   OA-EPP 测试: -k %*
    echo ==========================================
    "%VENV_PYTHON%" -m pytest tests\reflex\ %* --color=yes
)

exit /b %ERRORLEVEL%
