# DIY RAN 數位雙生環境建置計畫

## Context

在現有 Ubuntu 22.04 + NVIDIA A40-16Q (16GB VRAM) 環境上，建立簡化版 RAN 數位雙生。
不使用 AODT（需 48GB+ VRAM），改用 Omniverse 建場景 + Sionna RT 做 RF 模擬 + OAI/RIC 做 xApp 驗證。

GPU 渲染已切換完成（xorg.conf 已設定 NVIDIA 為主要渲染裝置）。

---

## 整體架構

```
Phase 1: Omniverse（建 3D 場域）
    ↓ 匯出場景
Phase 2: Sionna RT（RF 信號光線追蹤模擬）
    ↓ RF 環境數據
Phase 3: OAI + O-RAN RIC + xApp（換手策略驗證）
```

---

## Phase 1：安裝 Omniverse 環境 + 建立 3D 場域

### Step 1.1 — 安裝 Omniverse Kit SDK

Omniverse Launcher 已於 2025/10 停用，現在用 pip 安裝 Kit SDK：

```bash
# 建立 Python 虛擬環境（需 Python 3.12）
sudo apt install python3.12 python3.12-venv
python3.12 -m venv ~/omniverse-env
source ~/omniverse-env/bin/activate

# 安裝 Omniverse Kit
pip install omniverse-kit --extra-index-url https://pypi.nvidia.com

# 驗證
python -m omni.kit_app
```

系統需求確認：
| 項目 | 需求 | 你的環境 | 狀態 |
|---|---|---|---|
| OS | Ubuntu 22.04 | Ubuntu 22.04.5 | OK |
| GPU | RTX 3070+ | A40-16Q (16GB) | OK（超過最低 10GB） |
| RAM | 16GB+ | 待確認 | 需確認 |
| Driver | R550+ (550.144.03) | 570.211.01 | OK |
| 儲存 | 250GB+ | 待確認 | 需確認 |

### Step 1.2 — 安裝 USD Composer（建場景工具）

方式一：透過 Kit App Template 建置
```bash
git clone https://github.com/NVIDIA-Omniverse/kit-app-template.git
cd kit-app-template
# 依照 README 建置
```

方式二：如果 pip 版本可直接使用 USD Composer 功能，則不需額外安裝

### Step 1.3 — 建立 3D 場域

在 Omniverse 中建立簡單場域：
- 放置建築物/障礙物（牆壁、建築、樹木等）
- 設定材質（影響 RF 反射/穿透特性）
- 放置基站位置標記
- 匯出為 USD 或可被 Sionna 匯入的格式

---

## Phase 2：安裝 Sionna + RF 信號模擬

### Step 2.1 — 安裝 Sionna

```bash
# 在另一個虛擬環境（Sionna 需要 Python 3.11+, PyTorch 2.9+）
python3.11 -m venv ~/sionna-env
source ~/sionna-env/bin/activate

pip install sionna        # 完整安裝（含 RT）
# 或
pip install sionna-rt     # 僅光線追蹤模組
```

### Step 2.2 — 匯入場景到 Sionna RT

Sionna RT 使用 Mitsuba 3 XML 格式載入場景：

**轉換流程**：Omniverse USD → Blender（匯入 USD）→ Mitsuba XML（匯出）→ Sionna RT

或者直接用 Python 程式碼建立場景（不經過 Omniverse）：
```python
import sionna.rt as rt
scene = rt.load_scene("my_scene.xml")
scene.add(rt.Transmitter("tx", position=[x, y, z]))
scene.add(rt.Receiver("rx", position=[x, y, z]))
paths = scene.compute_paths()
```

### Step 2.3 — RF 模擬

- 設定基站（Transmitter）位置、頻率、功率、天線
- 設定 UE（Receiver）位置和移動路徑
- 執行 GPU 光線追蹤
- 產出：信號覆蓋圖、干擾分析、RSRP/SINR 分佈

---

## Phase 3：OAI + xApp 換手策略驗證（後續階段）

### Step 3.1 — 部署 OpenAirInterface
- 蒐集真實 RAN 數據校準 Sionna 模擬

### Step 3.2 — 整合 O-RAN RIC + xApp
- 用 Sionna RF 數據餵給 RIC
- 測試 xApp 換手策略

（Phase 3 細節待 Phase 1 & 2 完成後再細化）

---

## 執行順序

| 步驟 | 工作 | 預計依賴 |
|---|---|---|
| 1.1 | 確認系統資源（RAM、磁碟） | 無 |
| 1.2 | 安裝 Omniverse Kit SDK | Python 3.12 |
| 1.3 | 安裝 Kit App Template / USD Composer | Step 1.2 |
| 1.4 | 建立簡單 3D 場域 | Step 1.3 |
| 2.1 | 安裝 Sionna | Python 3.11+, PyTorch |
| 2.2 | 場景轉換（USD → Mitsuba XML） | Step 1.4 |
| 2.3 | RF 光線追蹤模擬 | Step 2.1 + 2.2 |
| 3.1 | 部署 OAI | 獨立 |
| 3.2 | 整合 RIC + xApp | Step 2.3 + 3.1 |

---

## 今天先做的事

1. 確認系統資源（RAM、磁碟空間）
2. 安裝 Python 3.12（Omniverse Kit 需要）
3. 安裝 Omniverse Kit SDK
4. 驗證 Omniverse 能啟動
5. 安裝 Sionna，跑一個內建範例場景確認 GPU 光線追蹤正常

---

## 驗證方式

- Omniverse Kit 能啟動且使用 NVIDIA A40 渲染
- Sionna RT 能載入場景並完成光線追蹤計算
- `nvidia-smi` 顯示 GPU 記憶體被正確使用

---

## 關鍵檔案

| 檔案 | 用途 |
|---|---|
| `/etc/X11/xorg.conf` | GPU 渲染設定（已完成） |
| `/etc/X11/xorg.conf.bak` | 備份 |
| `/home/mitlab/omniverse_note/` | 設定筆記 |
| `/home/mitlab/omniverse_plan/` | 專案計畫 |

---

## 參考資料

- [Omniverse Kit SDK (PyPI)](https://pypi.org/project/omniverse-kit/)
- [Kit App Template](https://github.com/NVIDIA-Omniverse/kit-app-template)
- [USD Composer 技術需求](https://docs.omniverse.nvidia.com/composer/latest/common/technical-requirements.html)
- [Sionna GitHub](https://github.com/NVlabs/sionna)
- [Sionna RT 教學](https://nvlabs.github.io/sionna/rt/tutorials/Introduction.html)
- [Sionna 場景匯入](https://nvlabs.github.io/sionna/rt/index.html)
