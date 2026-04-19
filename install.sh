#!/bin/bash
#===============================================================================
# Hermes USB Install Script — 自動下載便攜 Python + 安裝 Hermes Agent
#===============================================================================

set -e

USB_ROOT="$(cd "$(dirname "$0")" && pwd)"
PYTHON_DIR="$USB_ROOT/portable-python"
VENV_DIR="$USB_ROOT/venv"

#-------------------------------------------------------------------------------
# 偵測系統
#-------------------------------------------------------------------------------
detect_os() {
    case "$(uname -s)" in
        Linux*)     echo "linux";;
        Darwin*)    echo "macos";;
        *)          echo "unsupported";;
    esac
}

detect_arch() {
    case "$(uname -m)" in
        x86_64)      echo "x86_64";;
        aarch64|arm64) echo "arm64";;
        *)           echo "x86_64";;
    esac
}

OS="$(detect_os)"
ARCH="$(detect_arch)"

echo "=========================================="
echo "  🦞 Hermes USB Installer"
echo "  Platform: $OS / $ARCH"
echo "=========================================="

if [ "$OS" = "unsupported" ]; then
    echo "[ERROR] 不支援的作業系統"
    echo "此腳本僅支援 Linux 和 macOS"
    exit 1
fi

#-------------------------------------------------------------------------------
# 下載 python-build-standalone 便攜 Python
#-------------------------------------------------------------------------------
if [ -d "$PYTHON_DIR" ] && [ -f "$PYTHON_DIR/python" ]; then
    echo "✅ 便攜 Python 已存在，略過下載"
else
    echo ""
    echo "📥 下載便攜 Python（~100MB）..."

    PYTHON_VERSION="3.12"
    # python-build-standalone 發布頁
    BASE_URL="https://github.com/indygreg/python-build-standalone/releases/download"

    # 查詢最新發布日期標籤（這裡 hardcode 常見可用版本）
    TAG="20250111"

    if [ "$OS" = "linux" ]; then
        ARCH_NAME="x86_64-v3"
        ARCH_SUBDIR="x86_64-unknown-linux-gnu"
        TARBALL="python-${PYTHON_VERSION}-${TAG}-${ARCH_NAME}-${ARCH_SUBDIR}-install_only.tar.gz"
        DOWNLOAD_URL="${BASE_URL}/${TAG}/${TARBALL}"
    elif [ "$OS" = "macos" ]; then
        if [ "$ARCH" = "arm64" ]; then
            ARCH_NAME="aarch64"
            ARCH_SUBDIR="aarch64-apple-darwin"
        else
            ARCH_NAME="x86_64"
            ARCH_SUBDIR="x86_64-unknown-linux-gnu"
        fi
        TARBALL="python-${PYTHON_VERSION}-${TAG}-${ARCH_NAME}-${ARCH_SUBDIR}-install_only.tar.gz"
        DOWNLOAD_URL="${BASE_URL}/${TAG}/${TARBALL}"
    fi

    echo "   URL: $DOWNLOAD_URL"

    mkdir -p "$PYTHON_DIR"
    cd /tmp
    curl -L -o python-standalone.tar.gz "$DOWNLOAD_URL"
    tar -xzf python-standalone.tar.gz
    mv python/* "$PYTHON_DIR/"
    rm -rf python python-standalone.tar.gz

    echo "✅ 便攜 Python 安裝完成"
fi

#-------------------------------------------------------------------------------
# 建立 venv 並安裝 hermes-agent
#-------------------------------------------------------------------------------
if [ -d "$VENV_DIR" ]; then
    echo ""
    echo "✅ Hermes 環境已存在"
    echo "   若要重新安裝，請刪除 venv 目錄後再執行"
else
    echo ""
    echo "📦 建立 Python 虛擬環境..."
    "$PYTHON_DIR/python" -m venv "$VENV_DIR"

    echo "📥 安裝 hermes-agent（請稍候）..."
    "$VENV_DIR/bin/pip" install --upgrade pip
    "$VENV_DIR/bin/pip" install hermes-agent

    echo "✅ Hermes Agent 安裝完成！"
fi

#-------------------------------------------------------------------------------
# 建立初始設定
#-------------------------------------------------------------------------------
mkdir -p "$USB_ROOT/data"

if [ ! -f "$USB_ROOT/data/.env" ]; then
    cat > "$USB_ROOT/data/.env" << 'ENVEOF'
# ============================================================
# Hermes Agent 環境變數
# 將你的 API Key 填在這裡
# ============================================================

# OpenRouter（推薦，支援多模型）
# OPENROUTER_API_KEY=sk-or-v1-xxxx

# 或使用其他 provider
# ANTHROPIC_API_KEY=sk-ant-xxxx
# XAI_API_KEY=gsk_xxxx
ENVEOF
    echo "✅ 範例 .env 已建立，請編輯填入你的 API Key"
fi

#-------------------------------------------------------------------------------
# 完成
#-------------------------------------------------------------------------------
echo ""
echo "=========================================="
echo "  ✅ 安裝完成！"
echo ""
echo "  啟動方式："
echo "    Linux/macOS:  ./run-hermes.sh"
echo ""
echo "  首次使用請先編輯 data/.env 填入 API Key"
echo "=========================================="
