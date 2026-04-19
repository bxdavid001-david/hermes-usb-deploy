@echo off
setlocal enabledelayedexpansion

set "USB_ROOT=%~dp0"
set "USB_ROOT=%USB_ROOT:~0,-1%"
set "PYTHON_DIR=%USB_ROOT%\portable-python"
set "VENV=%USB_ROOT%\venv"
set "TEMP_DIR=%TEMP%\hermes-usb-install"

echo ==========================================
echo   Lobster Hermes USB Installer
echo ==========================================

REM ----------------------------------------------------------------------------
REM 下載便攜 Python for Windows
REM ----------------------------------------------------------------------------
if exist "%PYTHON_DIR%\python.exe" (
    echo [OK] 便攜 Python 已存在
) else (
    echo [INFO] 下載便攜 Python（~120MB）...

    if not exist "%PYTHON_DIR%" mkdir "%PYTHON_DIR%"
    if not exist "%TEMP_DIR%" mkdir "%TEMP_DIR%"

    REM python-build-standalone Windows x86_64
    set "TAG=20250111"
    set "TARBALL=python-3.12-%TAG%-x86_64-pc-windows-msvc-shared_with_findpython.tar.gz"
    set "URL=https://github.com/indygreg/python-build-standalone/releases/download/%TAG%/%TARBALL%"

    echo    URL: !URL!
    powershell -Command "Invoke-WebRequest -Uri '!URL!' -OutFile '%TEMP_DIR%\python-standalone.tar.gz'"

    echo [INFO] 解壓縮中...
    powershell -Command "tar -xzf '%TEMP_DIR%\python-standalone.tar.gz' -C '%TEMP_DIR%'"
    xcopy /E /Y "%TEMP_DIR%\python\*" "%PYTHON_DIR%\" >nul 2>&1
    del /f /q "%TEMP_DIR%\python-standalone.tar.gz"
    echo [OK] 便攜 Python 安裝完成
)

REM ----------------------------------------------------------------------------
REM 建立 venv 並安裝 hermes-agent
REM ----------------------------------------------------------------------------
if exist "%VENV%\Scripts\hermes.exe" (
    echo [OK] Hermes 環境已存在
) else (
    echo [INFO] 建立 Python 虛擬環境（首次需幾分鐘）...
    "%PYTHON_DIR%\python.exe" -m venv "%VENV%"

    echo [INFO] 安裝 hermes-agent（請稍候）...
    "%VENV%\Scripts\pip.exe" install --upgrade pip
    "%VENV%\Scripts\pip.exe" install hermes-agent

    echo [OK] Hermes Agent 安裝完成
)

REM ----------------------------------------------------------------------------
REM 建立初始 .env
REM ----------------------------------------------------------------------------
if not exist "%USB_ROOT%\data\.env" (
    mkdir "%USB_ROOT%\data" 2>nul
    (
        echo # ============================================================
        echo # Hermes Agent 環境變數
        echo # ============================================================
        echo OPENROUTER_API_KEY=sk-or-v1-xxxx
    ) > "%USB_ROOT%\data\.env"
    echo [OK] 範例 .env 已建立，請編輯填入 API Key
)

echo.
echo ==========================================
echo   [OK] 安裝完成！
echo.
echo   啟動方式：run-hermes.bat
echo   請先編輯 data\.env 填入 API Key
echo ==========================================
pause
