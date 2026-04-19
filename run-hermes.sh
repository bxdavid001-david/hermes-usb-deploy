#!/bin/bash
#===============================================================================
# Hermes USB Launcher  —  自動偵測系統並啟動 Hermes Agent
#===============================================================================

USB_ROOT="$(cd "$(dirname "$0")" && pwd)"
export HERMES_HOME="$USB_ROOT/data"
export HERMES_USB="$USB_ROOT"

# --- 偵測作業系統 ---
detect_os() {
    case "$(uname -s)" in
        Linux*)     echo "linux";;
        Darwin*)    echo "macos";;
        CYGWIN*|MINGW*|MSYS*) echo "windows";;
        *)          echo "unknown";;
    esac
}

# --- 偵測 CPU 架構 ---
detect_arch() {
    case "$(uname -m)" in
        x86_64)      echo "x86_64";;
        aarch64|arm64) echo "arm64";;
        armv7l)      echo "arm";;
        *)           echo "x86_64";;
    esac
}

OS="$(detect_os)"
ARCH="$(detect_arch)"

echo "=========================================="
echo "  🦞 Hermes USB Launcher"
echo "  OS: $OS | Arch: $ARCH"
echo "  HERMES_HOME: $HERMES_HOME"
echo "=========================================="

# --- Linux / macOS 啟動邏輯 ---
launch_unix() {
    PYTHON="$USB_ROOT/portable-python/python"

    if [ ! -x "$PYTHON" ]; then
        echo "[ERROR] 找不到便攜 Python: $PYTHON"
        echo "請先執行 install.sh 安裝便攜 Python 環境"
        exit 1
    fi

    # 第一次執行：建立 venv
    VENV="$USB_ROOT/venv"
    if [ ! -d "$VENV" ]; then
        echo ""
        echo "🔧 第一次執行，正在建立 Python 虛擬環境..."
        "$PYTHON" -m venv "$VENV"
        "$VENV/bin/pip" install --upgrade pip
        "$VENV/bin/pip" install hermes-agent
        echo "✅ 環境建立完成"
        echo ""
    fi

    # 啟動 Hermes
    exec "$VENV/bin/hermes" "$@"
}

# --- Windows 啟動邏輯 ---
launch_windows() {
    PYTHON="$USB_ROOT/portable-python/python.exe"
    if [ ! -x "$PYTHON" ] && [ ! -f "$PYTHON" ]; then
        PYTHON="$USB_ROOT/portable-python/python.bat"
    fi

    if [ ! -f "$PYTHON" ]; then
        echo "[ERROR] 找不到便攜 Python"
        echo "請先執行 install.bat 安裝便攜 Python 環境"
        exit 1
    fi

    VENV="$USB_ROOT/venv"
    if [ ! -d "$VENV" ]; then
        echo ""
        echo "🔧 第一次執行，正在建立 Python 虛擬環境..."
        "$PYTHON" -m venv "$VENV"
        "$VENV\Scripts\pip" install --upgrade pip
        "$VENV\Scripts\pip" install hermes-agent
        echo "✅ 環境建立完成"
        echo ""
    fi

    exec "$VENV\Scripts\hermes.exe" "$@"
}

# --- 執行 ---
case "$OS" in
    linux|macos)  launch_unix "$@";;
    windows)      launch_windows "$@";;
    *)            echo "[ERROR] 不支援的作業系統: $OS"; exit 1;;
esac
