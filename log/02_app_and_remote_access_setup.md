# App 建立與遠端存取設定記錄

日期：2026-04-12

---

## Step 1：建立 Omniverse Kit App

**操作**：
```bash
cd ~/omniverse/kit-app-template

# 建立 App（互動式）
./repo.sh template new
# 選擇：Application → Kit Base Editor
# 名稱：ran.scene.editor
# 顯示名稱：RAN Scene Editor
# 版本：0.1.0
# Application layers：未選（0 layer selected）

# 前置套件
sudo apt install -y build-essential git-lfs

# Build
./repo.sh build
```

**結果**：
- BUILD (RELEASE) SUCCEEDED (Took 62.41 seconds)
- App 檔案：`source/apps/ran.scene.editor.kit`
- Build 產出：`_build/linux-x86_64/release/`

**狀態**：完成

---

## Step 2：Sionna RT 測試（PyTorch CUDA 修復）

**問題**：Sionna 自動安裝了 PyTorch 2.11.0 (CUDA 13.0)，但系統 Driver (570.211.01) 只支援 CUDA 12.8，`torch.cuda.is_available()` 回傳 False。

**修復**：
```bash
source ~/sionna-env/bin/activate
pip install torch==2.7.1+cu128 --index-url https://download.pytorch.org/whl/cu128 --force-reinstall
```

**注意**：pip 會報 dependency conflict 警告（sionna 2.0.1 要求 torch>=2.9.1），但實際功能正常。

**驗證**：
```bash
source ~/sionna-env/bin/activate
python -c "
import torch
print(f'PyTorch: {torch.__version__}')       # 2.7.1+cu128
print(f'CUDA available: {torch.cuda.is_available()}')  # True
print(f'GPU: {torch.cuda.get_device_name(0)}')         # NVIDIA A40-16Q
import sionna; print(f'Sionna: {sionna.__version__}')   # 2.0.1
import sionna.rt as rt; print('Sionna RT: OK')
"
```

**狀態**：完成

---

## Step 3：遠端存取方案嘗試

### 3a. Kit App Streaming（WebRTC）— 失敗

**做了什麼**：
1. 建立 `ran.scene.editor.streaming.kit`，加入 livestream extensions
2. 加入 `omni.services.livestream.webrtc` 提供瀏覽器 web client (port 8011)
3. 啟動成功，port 49100（信令）和 8011（web client）正常開啟

**需要的 X display 權限設定**：
```bash
sudo DISPLAY=:0 XAUTHORITY=/run/user/128/gdm/Xauthority xhost +local:
```

**啟動指令**：
```bash
cd ~/omniverse/kit-app-template
DISPLAY=:0 _build/linux-x86_64/release/kit.sh \
  _build/linux-x86_64/release/apps/ran.scene.editor.streaming.kit \
  --enable omni.kit.livestream.app \
  --enable omni.services.livestream.webrtc \
  --enable omni.services.core \
  --enable omni.services.transport.server.http
```

**失敗原因**：
- 連線透過 VPN，VPN 只轉發 TCP 不轉發 UDP
- WebRTC 信令走 TCP (port 49100) → 成功（瀏覽器顯示 CONNECTED）
- WebRTC 媒體流走 UDP (port 47998) → 被 VPN 擋住 → 畫面空白

**嘗試修復**：
- 安裝 coturn (TURN server) 嘗試將 UDP 中繼為 TCP
- coturn 持續報 403 Forbidden IP 錯誤，無法解決
- 最終移除 coturn

**結論**：VPN 環境下 WebRTC streaming 不可行

### 3b. web-viewer-sample — 同樣失敗

**做了什麼**：
```bash
# 安裝 Node.js
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.1/install.sh | bash
source ~/.bashrc
nvm install 20
nvm use 20

# 安裝 web viewer
cd ~/omniverse
git clone https://github.com/NVIDIA-Omniverse/web-viewer-sample.git
cd web-viewer-sample
npm install

# 啟動
npm run dev -- --host 0.0.0.0
# 瀏覽器開 http://10.3.0.217:5173
```

**stream.config.json 設定**：
```json
{
    "source": "local",
    "local": {
        "server": "127.0.0.1",
        "signalingPort": 49100,
        "mediaPort": null
    }
}
```

**失敗原因**：同上，WebRTC UDP 媒體流被 VPN 擋住

### 3c. VNC — 成功

**安裝**：
```bash
sudo apt install -y tigervnc-standalone-server dbus-x11
vncpasswd  # 設定密碼
```

**設定 xstartup（跳過 GDM 登入畫面，直接進桌面）**：
```bash
mkdir -p ~/.vnc
cat > ~/.vnc/xstartup << 'EOF'
#!/bin/sh
unset SESSION_MANAGER
unset DBUS_SESSION_BUS_ADDRESS
export XKL_XMODMAP_DISABLE=1
exec dbus-launch gnome-session
EOF
chmod +x ~/.vnc/xstartup
```

**啟動**：
```bash
vncserver :2 -geometry 1920x1080 -localhost no
```

**連線**：
- 用 TigerVNC Viewer 連 `10.3.0.217:5902`
- port 規則：5900 + display 號碼（:2 = 5902）

**在 VNC 桌面裡啟動 Omniverse**：
```bash
cd ~/omniverse/kit-app-template
./repo.sh launch
# 選 ran.scene.editor
```

**結果**：成功看到 RAN Scene Editor 畫面，RTX 正在載入 shader

**狀態**：完成

---

## Step 4：清理不需要的服務

**執行腳本**：`~/omniverse/cleanup_and_setup_vnc.sh`

**清理內容**：
- 移除 coturn
- 停掉 kit streaming 和 web viewer 背景程序

**保留的東西**：
- web-viewer-sample（未來如果網路環境改善可以用）
- Node.js / nvm（web-viewer-sample 需要）
- streaming.kit 設定檔（留作參考）

---

## 遠端存取方案比較

| 方案 | 協定 | VPN 相容 | 結果 |
|---|---|---|---|
| Kit App Streaming (WebRTC) | TCP + UDP | 否（UDP 被擋） | 失敗 |
| web-viewer-sample | TCP + UDP | 否（同上） | 失敗 |
| VNC | TCP only | 是 | 成功 |

**結論**：在 VPN 環境下使用 VNC 遠端存取 Omniverse

---

## 目前啟動 Omniverse 的完整流程

```bash
# 1. 啟動 VNC（如果沒在跑）
vncserver :2 -geometry 1920x1080 -localhost no

# 2. TigerVNC Viewer 連 10.3.0.217:5902

# 3. 在 VNC 桌面的 Terminal 裡
cd ~/omniverse/kit-app-template
./repo.sh launch
# 選 ran.scene.editor
```

---

## 新增安裝的軟體

| 軟體 | 版本 | 位置 |
|---|---|---|
| Node.js | v20.20.2 | nvm (~/.nvm) |
| npm | 10.8.2 | nvm |
| TigerVNC Server | 1.12.0 | apt |
| web-viewer-sample | 1.5.2 | ~/omniverse/web-viewer-sample |
| build-essential | 12.9 | apt |
| git-lfs | 3.0.2 | apt |

---

## 相關檔案

| 檔案 | 用途 |
|---|---|
| `~/omniverse/kit-app-template/source/apps/ran.scene.editor.kit` | App 主設定檔 |
| `~/omniverse/kit-app-template/source/apps/ran.scene.editor.streaming.kit` | Streaming 版設定（留作參考） |
| `~/omniverse/web-viewer-sample/stream.config.json` | Web viewer 設定 |
| `~/.vnc/xstartup` | VNC 桌面啟動設定 |
| `~/omniverse/cleanup_and_setup_vnc.sh` | 清理 + VNC 設定腳本 |
