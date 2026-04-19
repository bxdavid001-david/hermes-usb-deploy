# 🦞 Lobster Hermes USB 部署套件

將 Hermes Agent 隨身攜帶，在任何電腦上即插即用。

## 支援平台

| 平台 | 支援 | 備註 |
|------|------|------|
| Windows 10/11 (x64) | ✅ | 使用 `install.bat` + `run-hermes.bat` |
| Linux (x64, arm64) | ✅ | 使用 `install.sh` + `run-hermes.sh` |
| macOS (Intel/Apple Silicon) | ✅ | 使用 `install.sh` + `run-hermes.sh` |

## 快速開始

### 第一次設定（在有網路的電腦上操作一次即可）

**Windows:**
```
1. 插入 USB
2. 右鍵點擊 install.bat → 以系統管理員執行
3. 等待下載 + 安裝完成（約 3-5 分鐘）
4. 編輯 data\.env，填入你的 API Key
```

**Linux / macOS:**
```
1. 插入 USB，開啟終端機
2. chmod +x install.sh run-hermes.sh
3. ./install.sh
4. 等待下載 + 安裝完成（約 3-5 分鐘）
5. 編輯 data/.env，填入你的 API Key
```

### 之後每次使用

```
Windows:  執行 run-hermes.bat
Linux:    ./run-hermes.sh
macOS:    ./run-hermes.sh
```

## USB 目錄結構

```
USB_ROOT/
├── portable-python/      # 便攜 Python 環境（首次執行後出現）
├── venv/                 # Hermes Python 虛擬環境（安裝後出現）
├── data/                 # HERMES_HOME（設定檔、工作階段）
│   ├── config.yaml       # 使用者設定
│   ├── .env              # API Key（請自行填入）
│   └── sessions/         # 對話紀錄
├── scripts/              # 工具腳本（可選）
└── run-hermes.bat/sh     # 啟動腳本
```

## 關於 HERMES_HOME

所有資料（設定檔、對話紀錄、skills）都存在 USB 的 `data/` 目錄。
`HERMES_HOME` 會自動指向 USB，不會佔用主機任何空間。

## API Key 設定

編輯 `data/.env`：

```env
# 推薦使用 OpenRouter（支援 100+ 模型）
OPENROUTER_API_KEY=sk-or-v1-xxxxxxxxxxxxxxxxxxxx

# 或使用其他 provider
# ANTHROPIC_API_KEY=sk-ant-xxxx
# XAI_API_KEY=gsk_xxxx
```

## 常見問題

**Q: 第一次執行很慢？**
> 是的，首次需要下載便攜 Python（~100MB）和 Python 套件（約 500MB），
> 建議在有網路的環境執行一次。

**Q: USB 容量要多大？**
> 建議 16GB 以上。實際使用約 1.2GB（Python + Hermes + 工作資料）。

**Q: 為什麼 Windows 需要系統管理員？**
> 有些防毒軟體會警告。下載的 Python 是官方的 python-build-standalone，
> 可以通過驗證。

**Q: 可以帶著走同時在多台電腦用嗎？**
> 可以。但建議同一時間只用一台電腦，避免 session 衝突。

**Q: Linux 安裝需要網路嗎？**
> 是的，install.sh 需要網路以下載便攜 Python 和 hermes-agent。
> 如果 Linux 電腦已有 Python 3.10+，可以直接執行：
>   `HERMES_HOME=/path/to/usb/data pip install hermes-agent`
>   `python -m hermes`

## 更新 Hermes

在有網路的環境執行：
```bash
# Linux/macOS
./run-hermes.sh --update

# 或進入 venv 更新
venv/bin/pip install --upgrade hermes-agent
```

## 安全性注意

- `.env` 包含你的 API Key，請勿上傳至 Git 或分享給他人
- 建議完成設定後將 `.env` 設為唯讀
- 攜帶外出時請留意實體安全
