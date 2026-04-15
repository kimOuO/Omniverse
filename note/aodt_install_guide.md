# NVIDIA Aerial Omniverse Digital Twin (AODT) 安裝指南

## 你的需求對應的 NVIDIA 工具

| 需求 | NVIDIA 工具 | 說明 |
|---|---|---|
| 場域 3D 建模 + 障礙物 | Omniverse (USD 場景) | 建立 3D 環境 |
| RF 信號傳播 + 干擾模擬 | AODT EM 模式 | GPU 光線追蹤計算電磁傳播 |
| 5G RAN 協議模擬 | AODT RAN 模式 | PHY/MAC 層模擬 |
| xApp 換手策略驗證 | AODT + O-RAN RIC | 支援 rApp/xApp 開發測試 |
| OAI RAN 資料蒐集 | OpenAirInterface | 獨立於 AODT，需另外部署 |

---

## 系統需求

### 硬體

| 部署場景 | GPU 數量 | GPU VRAM | GPU 類型 | 備註 |
|---|---|---|---|---|
| 僅前端 | 1 | 12GB+ | GTX/RTX | 如 RTX 6000 Ada、A10、L40 |
| 僅後端 | 1 | 48GB+ | — | RTX 6000 Ada、L40、A100、H100 |
| 前端+後端(初始和回放) | 1 | 48GB+ | — | RTX 6000 Ada、L40 |
| 前端+後端(共置) | 2 | 見說明 | 1 個前端 GPU + 1 個後端 GPU | — |

後端 GPU 支援 SM 架構：80、86、89、90

### 軟體

| 項目 | 需求 |
|---|---|
| OS | Ubuntu 22.04（後端）；Windows 11/Server 2022 或 Ubuntu 22.04（前端） |
| NVIDIA Driver | 575.57.0（AWS 為 576.80） |
| Docker | Docker Engine + Docker Compose |
| NVIDIA Container Toolkit | 讓 Docker 容器使用 GPU |
| NGC API Key | 需註冊 NVIDIA NGC 帳號（免費） |
| 其他套件 | jq, unzip |

### 目前環境狀態

| 項目 | 目前狀態 | 需要 |
|---|---|---|
| OS | Ubuntu 22.04.5 LTS | OK |
| GPU | NVIDIA A40-16Q (16GB VRAM) | 官方建議 48GB+，先試試 |
| Driver | 570.211.01 | 需升級到 575.57.0 |
| Docker | 待確認 | 需安裝 |
| NGC 帳號 | 待申請 | 需註冊 |

---

## AODT 架構元件

AODT 後端由 Docker Compose 管理，包含以下服務：

| 元件 | 功能 |
|---|---|
| aodt-sim | 模擬引擎（EM 光線追蹤 + RAN 協議） |
| aodt-gis | 地理資訊服務 |
| ClickHouse | 資料庫，存儲模擬結果 |
| Jupyter Notebook | 資料分析介面 |
| NATS | 訊息傳遞系統，元件間通訊 |
| Nucleus | Omniverse 伺服器，管理 USD 場景 |

AODT 支援兩種模擬模式：
- **EM 模式**：使用 GPU 光線追蹤計算電磁傳播（信號強度、干擾、障礙物反射等）
- **RAN 模式**：在 EM 基礎上執行 5G RAN PHY/MAC 層協議

---

## 安裝步驟

### Step 1 — 升級 NVIDIA Driver 到 575.57.0

```bash
# 目前版本: 570.211.01，需升級到 575.57.0
# 從 NVIDIA 官網下載 .run 檔（不要用 apt PPA）
# https://www.nvidia.com/Download/Find.aspx

# 進入 TTY 模式
# Ctrl+Alt+F3

# 停止桌面
sudo systemctl stop gdm3

# 卸載舊驅動
sudo nvidia-uninstall

# 安裝新驅動
sudo sh NVIDIA-Linux-x86_64-575.57.run

# 重啟
sudo reboot
```

> 注意：升級後需重新驗證 xorg.conf 設定和 GPU 渲染

### Step 2 — 安裝 Docker + NVIDIA Container Toolkit

```bash
# 安裝 Docker Engine
sudo apt-get update
sudo apt-get install -y docker.io docker-compose-v2

# 安裝 NVIDIA Container Toolkit
# 參考: https://docs.nvidia.com/datacenter/cloud-native/container-toolkit/install-guide.html

# 驗證
docker run --rm --gpus all nvidia/cuda:12.8.0-base-ubuntu22.04 nvidia-smi
```

### Step 3 — 註冊 NGC 帳號 + 取得 API Key

1. 前往 https://ngc.nvidia.com 註冊帳號
2. 登入後前往 Setup > API Key
3. 產生並記錄 API Key

### Step 4 — 下載 AODT 安裝包

```bash
sudo apt-get install -y jq unzip
export NGC_API_KEY=<your_key>

curl -L "https://api.ngc.nvidia.com/v2/org/nvidia/team/aerial/resources/aodt-installer/versions/1.4.0/files/aodt_1.4.0.zip" \
  -H "Authorization: Bearer $NGC_API_KEY" \
  -o ~/aodt_1.4.0.zip

unzip ~/aodt_1.4.0.zip
```

### Step 5 — 執行安裝（透過 SSH，不要在桌面環境執行）

```bash
cd aodt_1.4.0
./make_install.sh
./install.sh
```

### Step 6 — 驗證安裝

1. 啟動 AODT 應用
2. 點擊齒輪圖示
3. 登入帳密：`omniverse` / `aerial_123456`
4. 新增連線至 `omniverse-server`
5. 開啟測試場景（如 Tokyo 地圖）驗證 RF 傳播視覺化

---

## 驗證指令

```bash
# 確認 driver 版本
nvidia-smi

# 確認 Docker GPU 存取
docker run --rm --gpus all nvidia/cuda:12.8.0-base-ubuntu22.04 nvidia-smi

# 確認 OpenGL 渲染
DISPLAY=:0 glxinfo | grep "OpenGL renderer"

# 檢查 AODT 後端服務
cd ~/aodt_1.4.0/backend
docker compose ps
docker compose logs -f clickhouse
```

---

## 風險與注意事項

- **Driver 升級**：從 570 升到 575 需要重啟，升級後需重新驗證 xorg.conf 設定
- **VRAM 限制**：16GB 可能無法跑完整 RAN 模擬，但 EM 模式（光線追蹤）可能可以先試
- **備份**：升級 driver 前確保 `/etc/X11/xorg.conf.bak` 還在
- **SSH 安裝**：官方建議安裝步驟透過 SSH 執行，不要在桌面環境中執行

---

## 官方文件參考

- [AODT 安裝文件](https://docs.nvidia.com/aerial/aerial-dt/text/installation.html)
- [RAN Digital Twin 架構](https://docs.nvidia.com/aerial/aerial-dt/text/ran_digital_twin.html)
- [AODT 首頁](https://developer.nvidia.com/aerial-omniverse-digital-twin)
- [AODT 技術部落格](https://developer.nvidia.com/blog/developing-next-gen-wireless-networks-with-nvidia-aerial-omniverse-digital-twin/)
- [Omniverse Linux 疑難排解](https://docs.omniverse.nvidia.com/dev-guide/latest/linux-troubleshooting.html)
- [Omniverse 技術需求](https://docs.omniverse.nvidia.com/install-guide/latest/common/technical-requirements.html)
