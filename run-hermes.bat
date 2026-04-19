@echo off
setlocal enabledelayedexpansion

set "USB_ROOT=%~dp0"
set "USB_ROOT=%USB_ROOT:~0,-1%"
set "HERMES_HOME=%USB_ROOT%\data"
set "VENV=%USB_ROOT%\venv"

echo ==========================================
echo   Lobster Hermes USB Launcher
echo ==========================================

if not exist "%VENV%\Scripts\hermes.exe" (
    echo [ERROR] Hermes 未安裝
    echo 請先執行 install.bat
    pause
    exit /b 1
)

call "%VENV%\Scripts\activate.bat"
hermes %*
