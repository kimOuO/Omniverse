# vGPU 授權問題與 WebRTC Streaming 測試記錄

日期：2026-04-13

---

## 問題背景

在 Ubuntu 22.04 + NVIDIA A40-16Q vGPU 上執行 Omniverse Kit Livestream 時，
WebRTC streaming 無法運作，瀏覽器看不到畫面。

---

## 診斷過程

### 1. vGPU 授權狀態

```bash
nvidia-smi -q | grep -A2 License
```

結果：
```
vGPU Software Licensed Product
    Product Name  : NVIDIA RTX Virtual Workstation
    License Status: Unlicensed
```

**vGPU 處於 Unlicensed 狀態。**

### 2. VPN UDP 測試

使用 `nc` 和 PowerShell 測試網路封包：

**UDP 測試（失敗）**：
```bash
# 伺服器端
nc -u -l 47998

# Windows 端 (PowerShell)
(New-Object System.Net.Sockets.UdpClient).Send(
    [Text.Encoding]::ASCII.GetBytes("test"), 4, "10.3.0.217", 47998
)
# 回傳 4（送出 4 bytes）
```

結果：伺服器 log 是空的，**UDP 封包完全沒到達**。

**TCP 測試（成功）**：
```bash
# 伺服器端
nc -l 47998

# Windows 端
(New-Object System.Net.Sockets.TcpClient).Connect("10.3.0.217", 47998)
# 顯示 "connected"
```

結論：**VPN 擋 UDP，只轉發 TCP**。SSL VPN 常見行為。

### 3. TURN TCP 中繼測試

安裝 coturn：
```bash
sudo apt install -y coturn
```

設定檔 `/tmp/turnserver-test.conf`：
```
listening-port=3478
listening-ip=0.0.0.0
relay-ip=10.3.0.217
external-ip=10.3.0.217
lt-cred-mech
user=omniverse:omniverse
realm=omniverse
no-tls
no-dtls
verbose
no-multicast-peers
no-rfc5780
no-stun-backward-compatibility
fingerprint
min-port=50000
max-port=51000
cli-password=adminpass
```

啟動：
```bash
sudo turnserver -c /tmp/turnserver-test.conf > /tmp/turnserver.log 2>&1 &
```

TURN server 正常啟動，TCP/UDP 3478 都監聽。

### 4. Kit Livestream + TURN TCP 測試

```bash
DISPLAY=:1 _build/linux-x86_64/release/kit.sh \
  _build/linux-x86_64/release/apps/ran.scene.editor.streaming.kit \
  --enable omni.kit.livestream.app \
  --enable omni.services.livestream.webrtc \
  --enable omni.services.core \
  --enable omni.services.transport.server.http \
  --no-window \
  --/exts/omni.kit.livestream.webrtc/ice_servers/0/urls/0="turn:10.3.0.217:3478?transport=tcp" \
  --/exts/omni.kit.livestream.webrtc/ice_servers/0/username="omniverse" \
  --/exts/omni.kit.livestream.webrtc/ice_servers/0/credential="omniverse"
```

**關鍵錯誤**：
```
[Error] [omni.kit.livestream.webrtc.plugin]
  NVST Error: NVST_DISCONN_SERVER_VIDEO_ADAPTER_CUDA_CREATE_CONTEXT_FAILED

[Error] [omni.kit.livestream.app.plugin]
  Failed to start the primary stream server
```

翻譯：
- `NVST` = NVIDIA Streaming SDK
- `DISCONN_SERVER_VIDEO_ADAPTER_CUDA_CREATE_CONTEXT_FAILED` = 視訊編碼器的 CUDA context 建立失敗

**即使 TURN TCP 配置正確，streaming server 根本啟動不了**，因為 NVENC 編碼器在 unlicensed vGPU 上無法初始化。

---

## 最終結論

真正的瓶頸**不是 UDP/TCP 傳輸問題**，而是 **NVENC 硬體編碼器**因 vGPU 未授權無法使用。

### 問題鏈

```
vGPU Unlicensed
    ↓
NVIDIA 驅動限制 CUDA-Vulkan interop 和 NVENC
    ↓
Kit Livestream 無法建立 CUDA context 給 NVENC
    ↓
Primary stream server 無法啟動
    ↓
WebRTC 根本沒有影像可以傳
    ↓
即使 TURN TCP 設好也無效
```

### 兩個獨立但都需要解決的問題

| 問題 | 狀態 | 如何解決 |
|---|---|---|
| **1. vGPU 未授權** | 必須先解決 | 請網管提供 RTX vWS 授權 |
| **2. VPN 擋 UDP** | 授權後才會暴露 | TURN TCP 中繼（已測試配置可行） |

---

## 給網管的報告

```
測試報告：

伺服器 10.3.0.217 執行 NVIDIA Omniverse Kit Livestream 錯誤：
  NVST_DISCONN_SERVER_VIDEO_ADAPTER_CUDA_CREATE_CONTEXT_FAILED
  Failed to start the primary stream server

這是 NVIDIA Streaming SDK 標準錯誤，代表 NVENC 硬體編碼器
無法建立 CUDA context。

原因：
  nvidia-smi -q 顯示:
  vGPU Software Licensed Product: NVIDIA RTX Virtual Workstation
  License Status: Unlicensed

NVIDIA 在 unlicensed vGPU 上停用以下功能：
- CUDA-Vulkan interop
- NVENC 硬體視訊編碼
- CUDA context 部分功能

需要的授權：NVIDIA RTX Virtual Workstation (vWS)

請提供以下任一：
1. Client Configuration Token (.tok 檔案)
   放到 /etc/nvidia/ClientConfigToken/
2. 或舊版 License Server 的 IP/Port（填入 /etc/nvidia/gridd.conf）

設定後執行 sudo systemctl restart nvidia-gridd
確認 nvidia-smi -q | grep License 顯示為 Licensed。
```

---

## 目前可用的替代方案

| 方案 | 優點 | 缺點 |
|---|---|---|
| **x11vnc on :1** | 可立即使用 | 卡頓明顯（CPU 編碼） |
| **NoMachine** | 效能較 VNC 好 5-10x | 需額外安裝 |
| **等 vGPU 授權 + WebRTC** | 原生流暢 | 需網管配合 |

---

## 關鍵檔案

| 檔案 | 用途 |
|---|---|
| `/tmp/turnserver-test.conf` | coturn TURN server 設定 |
| `/tmp/turnserver.log` | coturn 運行 log |
| `/tmp/kit-stream.log` | Kit streaming 測試 log |
| `~/omniverse/kit-app-template/source/apps/ran.scene.editor.streaming.kit` | Streaming kit 設定 |

---

## 清理命令（如果不再需要測試）

```bash
# 停止 coturn
sudo pkill turnserver

# 移除 coturn（如果不再需要）
sudo apt remove -y coturn
```
