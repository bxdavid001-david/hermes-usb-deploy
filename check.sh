#!/bin/bash
#===============================================================================
# Hermes USB 健康檢查
#===============================================================================

USB_ROOT="$(cd "$(dirname "$0")" && pwd)"
echo "USB Root: $USB_ROOT"
echo ""

ERRORS=0

# 1. 檢查 venv
if [ -d "$USB_ROOT/venv" ]; then
    if [ -f "$USB_ROOT/venv/bin/hermes" ] || [ -f "$USB_ROOT/venv/Scripts/hermes.exe" ]; then
        echo "✅ Hermes venv 已就緒"
    else
        echo "❌ venv 存在但沒有 hermes，請重新執行 install.sh"
        ERRORS=$((ERRORS+1))
    fi
else
    echo "⚠️  venv 不存在（尚未執行 install.sh）"
fi

# 2. 檢查 HERMES_HOME
if [ -d "$USB_ROOT/data" ]; then
    echo "✅ HERMES_HOME 目錄存在: $USB_ROOT/data"
else
    mkdir -p "$USB_ROOT/data"
    echo "⚠️  已建立 data 目錄"
fi

# 3. 檢查 .env
if [ -f "$USB_ROOT/data/.env" ]; then
    if grep -q "sk-or-v1-xxxx" "$USB_ROOT/data/.env" 2>/dev/null; then
        echo "⚠️  .env 尚未填入真實 API Key"
    else
        echo "✅ API Key 已設定"
    fi
else
    echo "⚠️  .env 不存在"
fi

# 4. 檢查 portable Python
if [ -f "$USB_ROOT/portable-python/python" ] || [ -f "$USB_ROOT/portable-python/python.exe" ]; then
    echo "✅ Portable Python 已就緒"
else
    echo "⚠️  Portable Python 不存在（可選，有 venv 即可）"
fi

echo ""
if [ $ERRORS -eq 0 ]; then
    echo "🎉 USB 部署檢查通過！"
    echo "   啟動：./run-hermes.sh"
else
    echo "⚠️  有 $ERRORS 個問題需要處理"
fi
