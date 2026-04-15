# Ubuntu vGPU 環境 - 切換 NVIDIA GPU 為主要渲染裝置

## 問題背景

虛擬機 (vGPU) 環境中有兩張顯示卡：

| 顯示卡 | 裝置 | 用途 |
|---|---|---|
| 虛擬 VGA (`1234:1111`) | `/dev/dri/card1` | 虛擬機預設顯示，接桌面螢幕 |
| NVIDIA A40-16Q | `PCI:10:0:0` | vGPU passthrough，沒接螢幕 |

X11 啟動時自動選了虛擬 VGA 當主螢幕，導致使用 **llvmpipe (CPU 軟體渲染)**，NVIDIA A40 閒置。

Omniverse 硬性要求 NVIDIA GPU + RTX 支援，llvmpipe 無法運行。

---

## 修改的檔案

`/etc/X11/xorg.conf`

---

## 修改前 (原始)

```
Section "Device"
    Identifier     "Device0"
    VendorName     "NVIDIA Corporation"
    ChipId          0x0
    ChipRev         0x0
    IRQ             0
EndSection

Section "Screen"
    Identifier     "Screen0"
    Device         "Device0"
    Monitor        "Monitor0"
    DefaultDepth    24
    SubSection     "Display"
        Depth       24
    EndSubSection
EndSection
```

## 修改後

```
Section "Device"
    Identifier     "Device0"
    Driver         "nvidia"
    BusID          "PCI:10:0:0"
    VendorName     "NVIDIA Corporation"
EndSection

Section "Screen"
    Identifier     "Screen0"
    Device         "Device0"
    Monitor        "Monitor0"
    DefaultDepth    24
    Option         "AllowEmptyInitialConfiguration" "True"
    SubSection     "Display"
        Depth       24
        Virtual     1920 1080
    EndSubSection
EndSection
```

---

## 每項改動的用途

| 改動 | 位置 | 作用 |
|---|---|---|
| `Driver "nvidia"` | Device | 強制使用 NVIDIA 驅動，而非自動選到 modesetting |
| `BusID "PCI:10:0:0"` | Device | 指定使用 A40 GPU（PCI 匯流排地址 `0a:00.0` 轉十進位 = `10:0:0`） |
| 移除 `ChipId`, `ChipRev`, `IRQ` | Device | 這些是舊的預設值，讓驅動自動偵測更可靠 |
| `AllowEmptyInitialConfiguration` | Screen | 允許 GPU 在沒有接實體螢幕的情況下正常初始化（vGPU 必要） |
| `Virtual 1920 1080` | Screen > Display | 設定虛擬螢幕解析度，否則 vGPU 沒螢幕不知道該用多大 |

---

## BusID 怎麼來的

```bash
lspci | grep -i nvidia
# 輸出: 0a:00.0 VGA compatible controller: NVIDIA Corporation GA102GL [A40]
```

`0a:00.0` 是十六進位，轉成十進位：`0a` = `10`，所以 BusID 是 `PCI:10:0:0`。

---

## 操作步驟

```bash
# 1. 備份原始設定
sudo cp /etc/X11/xorg.conf /etc/X11/xorg.conf.bak

# 2. 覆蓋新設定（xorg.conf.new 為預先寫好的新設定檔）
sudo cp /home/mitlab/xorg.conf.new /etc/X11/xorg.conf

# 3. 重啟桌面
sudo systemctl restart gdm3

# 4. 驗證渲染裝置
sudo DISPLAY=:0 XAUTHORITY=/run/user/128/gdm/Xauthority glxinfo | grep "OpenGL renderer"
# 預期結果: OpenGL renderer string: NVIDIA A40-16Q/PCI/SSE2
```

---

## 還原方式（如果出問題）

```bash
sudo cp /etc/X11/xorg.conf.bak /etc/X11/xorg.conf
sudo systemctl restart gdm3
```

---

## 相關檔案位置

| 檔案 | 說明 |
|---|---|
| `/etc/X11/xorg.conf` | X11 主設定檔 |
| `/etc/X11/xorg.conf.bak` | 修改前的備份 |
| `/home/mitlab/xorg.conf.new` | 新設定檔副本 |
| `/var/log/Xorg.0.log` | X11 啟動 log，排錯用 |

---

## 環境資訊

- OS: Ubuntu 22.04.5 LTS (Desktop)
- GPU: NVIDIA A40-16Q (vGPU)
- Driver: 570.211.01
- CUDA: 12.8
- 日期: 2026-04-12
