# Omniverse 平台筆記（Kit / App / Extension / USD / Workflow）

本筆記整理 Omniverse 平台概念、USD 資產與工作流，以及「用 API / Extension 驅動場景」的做法，並對照目前專案（kit-app-template）實作差異。

## 1) 平台分層：Package → Extension → Kit → Application

概念脈絡（由下到上組裝）：

```
[ Python Packages ]  (NumPy, PyTorch, FastAPI...)
         ^
         |
[ Extensions ]       (可插拔模組/外掛)
         ^
         |
[ Omniverse Kit ]    (Runtime + API + Event Loop)
         ^
         |
[ Application ]      (最終使用者 App：決定載入哪些 extensions 與設定)
```

- Python Packages
  - 一般 Python 套件，與 Omniverse 無綁定；只要 Kit 內的 Python 環境可用，就能在 Extension 裡 import 使用。
- Extensions
  - 以 Python/C++ 實作的模組，會被 Kit 在執行時載入。
  - Extension 透過其設定檔（extension.toml）宣告 metadata/依賴。
  - Extension 啟動後可註冊 UI、指令、事件回呼、對 USD Stage 做讀寫等。
- Omniverse Kit
  - 核心 Runtime：事件迴圈、渲染、內嵌 Python、Extension 載入、各種 API。
- Application (App)
  - 建在 Kit 上的「產品/工具」：用 .kit 配置檔決定 UI、renderer、要啟用的 extensions 與設定。

## 2) USD：場景/資產/動作的承載

USD 在本專案扮演：
- 場景容器：World / Buildings / gNB / UE 等 Prim 的階層結構
- Asset 組裝：可以引用外部 USD（References）或直接建立幾何 Prim
- 動作/狀態：物件 Transform、Material/Attributes、甚至自訂屬性（例如 rsrp_dbm、sinr_db）都可寫回 USD

重要觀念：
- 視覺化只是其中一個用途；USD 更關鍵是「可機器讀寫」與「跨工具交換」。

## 3) 兩種常見路線：內容製作工作流 vs 工程式生成

### A. 內容製作（Asset Pipeline）路線

典型流程：
1) 3D Scanner / DCC 製作（產出 .usdz/.usd）
2) 多個素材（Asset1 + Asset2 …）組合封裝成一個 USD
3) 在 Omniverse 加入互動/流程（Action Graph 或 Script）
4) 輸出 USD（給協作、版本控管、下游模擬/渲染/整合使用）

特徵：
- 重點在「資產品質、貼圖材質、可視化調整、可讓非工程人員參與」。
- Action Graph 很適合把互動邏輯做成節點式流程，易於展示、調參、交接。

### B. 工程式生成（Procedural / Config-driven）路線

典型流程：
1) 用 JSON/程式描述場景結構與參數（gNB/UE 位置、建築尺寸、材質分類…）
2) Extension 啟動後，直接建立/更新 Stage Prim 與屬性
3) 每個 tick 更新 UE 位置、指標，並可輸出/同步到下游模擬器（例如 Sionna RT）

特徵：
- 重點在「可重現、可批次跑情境、便於接模擬與控制迴圈」。
- 非常適合 RAN Digital Twin：場景是輸入，RF 指標是輸出，再餵到 RIC/xApp。

## 4) Action Graph（何時要用）

Action Graph 的定位：
- 視覺化、事件驅動的節點式邏輯編排（Nodes + Edges）
- 適合用來做：互動、動畫流程、觸發器、簡易控制回路展示

在本專案的取捨建議：
- 若你要「快速做 demo、讓非工程同事調整流程」：Action Graph 很有價值。
- 若你目標是「可控的模擬閉環（UE 移動→RF→KPM→xApp）」：先用 Python Extension 寫死/參數化通常更快。
- 兩者可共存：核心邏輯用 Extension，Action Graph 做外層展示/觸發。

## 5) API 驅動 Asset 在虛擬世界移動（Extension 方式）

你筆記中的作法核心概念：
- 在 Extension 裡建立 UI（按鈕）或 HTTP API（FastAPI）
- 透過 omni.usd / pxr API 修改 Prim 的 xformOp（translate / rotate）

關鍵工程點：
- USD Stage 的修改通常要在 Kit 的主執行緒/更新迴圈中做
  - 因此若用 FastAPI/其他 thread 呼叫，常需要 queue 任務，並在 on_update 裡執行
- 以 xformOp 驅動：
  - translate：xformOp:translate
  - rotate：xformOp:rotateXYZ
  - 記得維護 xformOpOrder

## 6) 與目前專案（kit-app-template）實作的對照

你目前的專案已經完整落在「B. 工程式生成」路線：

- App：RAN Scene Editor
  - 由 .kit 檔決定啟用的擴充、UI、renderer 等
  - 參考：omniverse/kit-app-template/source/apps/ran.scene.editor.kit

- Extension：RAN Scene Builder
  - 提供 UI 視窗與按鈕（Build Scene / Clear Scene）
  - 讀取 JSON config（ground/buildings/gnbs/ues）直接建場景
  - 參考：
    - omniverse/kit-app-template/source/extensions/mitlab.ran.scene.builder/mitlab/ran/scene/builder/extension.py
    - omniverse/scene_config.json
    - omniverse/kit-app-template/source/extensions/mitlab.ran.scene.builder/config/extension.toml

差異摘要：
- 你的筆記比較強調「資產掃描 → 組合 → Action Graph → 輸出 USD」
- 你目前的做法是「用 config+Extension 直接生成 USD Stage」
- 這不是衝突，而是兩條路線：
  - 若要真實場域外觀：把掃描/資產匯入接進來即可
  - 若要大規模模擬：保留 config 驅動能最快批次跑情境

## 7) 下一步（接 RF 模擬與指標回寫）

針對 RAN Digital Twin 的閉環，建議的最小可行迭代：
- 在 Extension（或另一個 extension）加入 update loop：
  - 每 tick 更新 UE 位置（或讀路徑）
  - 呼叫外部 RF 模擬（Sionna RT）或讀其結果
  - 把 rsrp_dbm/sinr_db/serving_cell 等寫回 UE Prim 自訂屬性
  - UI 上可以在 Property 面板直接看到

## 8) 安全備註（API Key）

如果筆記或程式碼中出現雲端服務 API key（例如 nvapi-...），建議視為已曝露：
- 立刻撤銷/輪替
- 改用環境變數或本機私密設定檔，不要提交到 repo 或放在文件截圖中
