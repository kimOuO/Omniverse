# vGPU Profile 與 License Pool 不匹配問題

日期：2026-04-14

---

## 一句話總結

**VM 的 vGPU profile 是 `A40-16Q`（Workstation 類型），驅動強制要求 vWS 授權，但 License Pool 只有 NVAIE，名稱不匹配導致 Unlicensed。解法：請管理員改 profile 為 `A40-16C`（Compute 類型）。**

---

## Profile 命名規則

```
A40 - 16 - Q
 │    │    │
 │    │    └─ 類型（決定要什麼授權）
 │    │         Q = Workstation  → vWS
 │    │         C = Compute      → vCS / NVAIE  ← 我們有這個
 │    │         B = Basic PC     → vPC
 │    │         A = Apps         → vApps
 │    └────── 顯存大小 (16 GB)
 └─────────── 實體 GPU 型號
```

---

## 證據 1：目前的 vGPU Profile 是 Q

```bash
nvidia-smi --query-gpu=name --format=csv,noheader
```

**輸出**：
```
NVIDIA A40-16Q
```

> 最後一個字母 **Q** 表示 Workstation profile，驅動會硬性要求 vWS 授權。

---

## 證據 2：License Status 是 Unlicensed

```bash
nvidia-smi -q | grep -A2 License
```

**輸出**：
```
vGPU Software Licensed Product
    Product Name                      : NVIDIA RTX Virtual Workstation
    License Status                    : Unlicensed
```

> Product Name 顯示 `NVIDIA RTX Virtual Workstation` (vWS)，但 Status 是 Unlicensed。

---

## 證據 3：Licensing Daemon Log 顯示名稱不匹配

```bash
journalctl -u nvidia-gridd --no-pager -n 15
```

**關鍵輸出**：
```
nvidia-gridd: Acquiring license. (Info: api.cls.licensing.nvidia.com;
              NVIDIA RTX Virtual Workstation)

nvidia-gridd: Failed to acquire license from api.cls.licensing.nvidia.com
              (Info: NVIDIA RTX Virtual Workstation -
               Error: No pool features found for : NVIDIA RTX Virtual Workstation)
```

> Client 向 CLS (api.cls.licensing.nvidia.com) 要 **NVIDIA RTX Virtual Workstation**，
> Server 回應 **"No pool features found"** — pool 裡沒有 vWS 這個 feature。

---

## 證據 4：Driver 的 FeatureType 選項沒有 NVAIE

```bash
sudo cat /etc/nvidia/gridd.conf.template
```

**關鍵片段**：
```
# Possible values:
#    0 => for unlicensed state
#    1 => for NVIDIA vGPU (Optional, autodetected as per vGPU type)
#    2 => for NVIDIA RTX Virtual Workstation
#    4 => for NVIDIA Virtual Compute Server
# All other values reserved
FeatureType=0
```

> 驅動只支援這 4 種 feature type，**沒有 NVAIE 選項**。
> 嘗試設 `FeatureType=4` 也無效，因為 Q profile 在驅動層級硬寫死要 vWS，
> `gridd.conf` 無法 override。

---

## 證據 5：License Pool 只有 NVAIE

**需擷取的圖片**：

### 圖 A：Entitlements 頁面（有開 Group by Feature toggle）

位置：NVIDIA Licensing Portal → Entitlements → Standard

要顯示：
- Feature: `NVAIE_Licensing-1.0`
- Family: `NVAIE`
- License Type: `CONCURRENT COUNTED SINGLE`
- Allocated/Total: `60/60`
- Expiration: `May 13, 2026`

### 圖 B：License Server Details → Server Features 分頁

位置：License Servers → List Servers → MITLAB → Server Features

要顯示：
- Feature: `NVAIE_Licensing-1.0`
- Assigned/Allocated: `0/60`
- License Type: `CONCURRENT COUNTED SINGLE`
- 證明 pool 裡**只有一個 feature，且不是 vWS**

---

## 不匹配示意圖

```
VM (A40-16Q) 驅動要求：
    ┌──────────────────────────────┐
    │ NVIDIA RTX Virtual Workstation│
    └──────────────┬───────────────┘
                   │ 向 CLS 請求
                   ▼
         ┌────────────────────┐
         │ api.cls.licensing  │
         │ License Server      │
         │ Pool:              │
         │ - NVAIE_Licensing-1.0 × 60  ← 只有這個
         └─────────┬──────────┘
                   │
                   ▼
         ❌ No pool features found for: vWS
```

---

## 解法：改 vGPU Profile

請實驗室管理員（有 hypervisor 存取權限者）把 VM profile 改成：

```
A40-16Q  →  A40-16C
```

### 管理員需要做的事

1. 關機 VM（mitlab-None / 10.3.0.217）
2. 在 hypervisor（vSphere / KVM / Proxmox）修改 vGPU profile
3. 重啟 VM

### 改完後的預期狀態

| 項目 | 現在 (16Q) | 改後 (16C) |
|---|---|---|
| 顯存 | 16 GB | 16 GB（不變） |
| CUDA (Sionna RT) | 可用 | 可用 |
| Omniverse 基本功能 | 可用（卡） | 可用（順） |
| RTX 硬體光追 | 壞 | 用不到（C 不支援） |
| NVENC 硬體編碼 | 壞 | 可用 |
| WebRTC streaming | 壞 | 可用 |
| 授權狀態 | **Unlicensed** | **Licensed** |

### 對 RAN 專案影響

- Sionna RT 本來就只用 CUDA，不需要 RTX → **無影響**
- Omniverse 視覺化本來就在用 Storm → **無影響**
- 額外得到 NVENC → **WebRTC streaming 可用，遠端操作順暢**

**結論：改成 16C 對專案是純利多。**

---

## 需要擷取的完整圖片清單

| 編號 | 內容 | 位置 |
|---|---|---|
| 圖 A | Entitlements 頁面（Group by Feature ON） | Licensing Portal → Entitlements → Standard |
| 圖 B | License Server Details → Server Features 分頁 | License Servers → List Servers → MITLAB |
| 圖 C | `nvidia-smi --query-gpu=name` 輸出 | Terminal |
| 圖 D | `nvidia-smi -q \| grep License` 輸出 | Terminal |
| 圖 E | `journalctl -u nvidia-gridd -n 15` 輸出 | Terminal |
| 圖 F | `cat /etc/nvidia/gridd.conf.template` 的 FeatureType 段落 | Terminal |

**把這份 md 檔 + 這 6 張圖給管理員**，他就能理解問題和解法。

---

## 一鍵產生所有指令輸出的腳本

```bash
# 執行這段可以一次收集所有證據到 /tmp/vgpu_report.txt
{
  echo "=== GPU Name ==="
  nvidia-smi --query-gpu=name --format=csv,noheader
  echo ""
  echo "=== License Status ==="
  nvidia-smi -q | grep -A2 License
  echo ""
  echo "=== nvidia-gridd Log ==="
  journalctl -u nvidia-gridd --no-pager -n 20
  echo ""
  echo "=== gridd.conf.template (FeatureType 說明) ==="
  sudo cat /etc/nvidia/gridd.conf.template | grep -A10 FeatureType
} > /tmp/vgpu_report.txt

cat /tmp/vgpu_report.txt
```

---

## 短期 workaround（等管理員改 profile 前）

繼續用 x11vnc + Omniverse Storm 渲染器。Sionna RT 不受影響，RAN 模擬核心流程可以正常進行。
