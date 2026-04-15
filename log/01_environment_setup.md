# 環境建置步驟記錄

日期：2026-04-12

---

## Step 1：GPU 渲染切換

**問題**：X11 使用虛擬 VGA (llvmpipe CPU 渲染)，未使用 NVIDIA A40

**操作**：
```bash
# 備份
sudo cp /etc/X11/xorg.conf /etc/X11/xorg.conf.bak

# 寫好新設定檔到 ~/xorg.conf.new，關鍵改動：
# - Device 區段加 Driver "nvidia" 和 BusID "PCI:10:0:0"
# - Screen 區段加 AllowEmptyInitialConfiguration 和 Virtual 1920 1080

# 覆蓋
sudo cp /home/mitlab/xorg.conf.new /etc/X11/xorg.conf

# 重啟桌面
sudo systemctl restart gdm3
```

**驗證**：
```bash
sudo DISPLAY=:0 XAUTHORITY=/run/user/128/gdm/Xauthority glxinfo | grep "OpenGL renderer"
# 結果: OpenGL renderer string: NVIDIA A40-16Q/PCI/SSE2
```

**狀態**：完成

---

## Step 2：安裝 Python 3.11 + 3.12

**原因**：Omniverse Kit 需要 Python 3.12，Sionna 需要 Python 3.11+

**操作**：
```bash
sudo add-apt-repository -y ppa:deadsnakes/ppa
sudo apt update
sudo apt install -y python3.11 python3.11-venv python3.11-dev python3.12 python3.12-venv python3.12-dev
```

**驗證**：
```bash
python3.12 --version  # Python 3.12.13
python3.11 --version  # Python 3.11.15
```

**狀態**：完成

---

## Step 3：安裝 Docker

**操作**：
```bash
sudo apt install -y docker.io docker-compose-v2
sudo usermod -aG docker mitlab

# 需要重新登入讓 group 生效
newgrp docker
```

**驗證**：
```bash
docker --version  # Docker version 29.1.3
docker ps         # 正常回應（空列表）
```

**狀態**：完成

---

## Step 4：安裝 Omniverse Kit SDK

**操作**：
```bash
# 建立虛擬環境
python3.12 -m venv ~/omniverse-env
source ~/omniverse-env/bin/activate

# 安裝 Kit SDK
pip install omniverse-kit --extra-index-url https://pypi.nvidia.com

# 首次啟動需接受 EULA
DISPLAY=:0 python -m omni.kit_app
# 輸入 Yes 接受 EULA
```

**驗證**：
```bash
source ~/omniverse-env/bin/activate
DISPLAY=:0 python -m omni.kit_app
# Kit Version: 110.0.0+feature.276876.4a5123f4.gl
```

**安裝結果**：
- 版本：omniverse-kit 110.0.0
- EULA 標記：~/omniverse-env/lib/python3.12/site-packages/omni/EULA_ACCEPTED

**狀態**：完成

---

## Step 5：安裝 Sionna（RF 光線追蹤模擬）

**操作**：
```bash
# 建立獨立虛擬環境
python3.12 -m venv ~/sionna-env
source ~/sionna-env/bin/activate

# 安裝 Sionna（會自動裝 PyTorch + CUDA）
pip install sionna
```

**問題**：Sionna 自動安裝了 PyTorch 2.11.0 (CUDA 13.0)，但系統 Driver (570.211.01) 只支援 CUDA 12.8，導致 `torch.cuda.is_available()` 回傳 False。

**修復**：降級 PyTorch 到 CUDA 12.8 版本
```bash
source ~/sionna-env/bin/activate
pip install torch==2.7.1+cu128 --index-url https://download.pytorch.org/whl/cu128 --force-reinstall
```

**注意**：降級後 pip 會報 dependency conflict 警告（sionna 2.0.1 要求 torch>=2.9.1），但實際功能正常運作。

**驗證**：
```bash
source ~/sionna-env/bin/activate
python -c "
import torch
print(f'PyTorch: {torch.__version__}')       # 2.7.1+cu128
print(f'CUDA available: {torch.cuda.is_available()}')  # True
print(f'GPU: {torch.cuda.get_device_name(0)}')         # NVIDIA A40-16Q
print(f'VRAM: {torch.cuda.get_device_properties(0).total_memory / 1024**3:.1f} GB')  # 15.8 GB
import sionna; print(f'Sionna: {sionna.__version__}')   # 2.0.1
import sionna.rt as rt; print('Sionna RT: OK')
"
```

**安裝結果**：
- Sionna: 2.0.1
- Sionna RT: 2.0.1
- PyTorch: 2.7.1+cu128
- Mitsuba: 3.8.0
- CUDA: 可用，偵測到 NVIDIA A40-16Q (15.8 GB)

**狀態**：完成

---

## 環境總覽

| 項目 | 版本/狀態 |
|---|---|
| OS | Ubuntu 22.04.5 LTS Desktop |
| GPU | NVIDIA A40-16Q (16GB VRAM) |
| Driver | 570.211.01 |
| CUDA | 12.8 |
| GPU 渲染 | NVIDIA（已切換） |
| Python 3.12 | 3.12.13 |
| Python 3.11 | 3.11.15 |
| Docker | 29.1.3 |
| Omniverse Kit | 110.0.0（~/omniverse-env） |
| Sionna | 2.0.1（~/sionna-env） |
| Sionna RT | 2.0.1 |
| PyTorch | 2.7.1+cu128 |
| Mitsuba | 3.8.0 |

---

## 虛擬環境位置

| 環境 | 路徑 | 用途 |
|---|---|---|
| omniverse-env | ~/omniverse-env | Omniverse Kit SDK（Python 3.12） |
| sionna-env | ~/sionna-env | Sionna RF 模擬（Python 3.12） |

---

## 下一步

- 用 Kit App Template 建立 Omniverse 應用
- 建立 3D 場域
- 用 Sionna RT 跑 RF 光線追蹤測試
