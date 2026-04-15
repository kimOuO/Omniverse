# Phase 1-2：建場域 + RF 模擬計畫

## Context

Omniverse 環境已建好（Kit App + VNC 遠端存取），Sionna RT 已安裝且 GPU 可用。
目標：建一個室外園區場域（2-3 個基站），跑 RF 光線追蹤模擬，產出信號覆蓋圖和換手分析。

---

## Step 1：建立 Omniverse Extension（程式化建場域）

### 1.1 建立 Extension 骨架
```bash
cd ~/omniverse/kit-app-template
./repo.sh template new
# 選 Extension → Python
# company: mitlab
# extension: ran_scene_builder
```

### 1.2 撰寫 Extension 程式碼
檔案：`source/extensions/mitlab/ran_scene_builder/extension.py`

功能：
- 建地面 (500m x 500m Plane)
- 放 3 棟建築物（不同大小的方塊，設定材質：混凝土/玻璃）
- 放 2-3 個基站（柱子 + 天線標記 + 3D 文字標籤）
- 放幾個 UE 標記
- 所有座標可從 .env 或 JSON 設定檔讀取

### 1.3 載入 Extension 到 App
- 在 ran.scene.editor.kit 加入 extension 路徑
- 啟動後自動建場景

---

## Step 2：匯出場景給 Sionna RT

### 2.1 場景轉換
兩個選項（先試簡單的）：

**選項 A（推薦）**：直接在 Sionna RT 用 Python 建同樣的場景
- 用 Sionna 的 API 建方塊、設材質
- 不需要格式轉換
- 座標和建築物參數從共用 JSON 讀取

**選項 B**：Omniverse USD → Blender → Mitsuba XML → Sionna RT
- 需要裝 Blender + Mitsuba addon
- 流程較長但可重用任意 USD 場景

### 2.2 Sionna RT 場景設定
```python
import sionna.rt as rt
scene = rt.load_scene("my_scene.xml")  # 或用 API 建
# 加基站
scene.add(rt.Transmitter("gNB_1", position=[x, y, z]))
scene.add(rt.Transmitter("gNB_2", position=[x, y, z]))
# 加 UE
scene.add(rt.Receiver("UE_1", position=[x, y, z]))
```

---

## Step 3：RF 光線追蹤模擬

### 3.1 執行模擬
```python
paths = scene.compute_paths(max_depth=5, num_samples=1e6)
```

### 3.2 產出
- RSRP 覆蓋熱力圖
- SINR 分佈圖
- 各基站的信號強度 vs 距離
- 多基站干擾分析

---

## Step 4：換手策略模擬

### 4.1 換手邏輯
- 定義 UE 移動路徑（從基站 A 覆蓋範圍移動到基站 B）
- 在每個位置計算各基站的 RSRP
- 根據 A3 事件觸發換手（鄰區信號 > 服務信號 + offset）

### 4.2 分析指標
- 換手觸發位置
- 換手成功率
- 乒乓換手檢測
- 覆蓋空洞

---

## 關鍵檔案

| 檔案 | 用途 |
|---|---|
| `source/extensions/mitlab/ran_scene_builder/extension.py` | Omniverse 場域建置 Extension |
| `~/omniverse/scene_config.json` | 場域參數（建築物、基站座標） |
| `~/omniverse/sionna_sim/rf_simulation.py` | Sionna RT 模擬腳本 |
| `~/omniverse/sionna_sim/handover_analysis.py` | 換手策略分析 |

---

## 驗證方式

1. Omniverse 裡能看到完整場域（建築物 + 基站 + UE）
2. Sionna RT 能載入場景並完成光線追蹤
3. 產出 RSRP/SINR 覆蓋圖
4. UE 移動時換手觸發正確
