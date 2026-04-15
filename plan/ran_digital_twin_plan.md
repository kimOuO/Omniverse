# RAN 數位雙生專案計畫

## 專案目標

在 NVIDIA Aerial Omniverse Digital Twin (AODT) 平台上建立 RAN 數位雙生環境，用於：
1. 模擬 RAN 基站部署在場域中的信號傳播與干擾
2. 驗證 xApp 換手策略的正確性
3. 確認策略有效後，部署回實體環境

---

## 階段規劃

### 階段一：環境建置

**目標**：在 Ubuntu 22.04 上安裝完整 AODT 環境

**工作項目**：
- 升級 NVIDIA Driver 到 575.57.0
- 安裝 Docker + NVIDIA Container Toolkit
- 註冊 NGC 帳號 + 取得 API Key
- 下載並安裝 AODT 1.4.0
- 驗證安裝成功

**產出**：可運行的 AODT 環境

---

### 階段二：場域建模

**目標**：在 Omniverse 中建立目標場域的 3D 模型

**工作項目**：
- 建立場域的 USD 場景（建築物、障礙物、地形等）
- 在場景中放置 RAN 基站（gNB）
- 設定基站參數（頻率、功率、天線類型、方向等）
- 放置 UE（使用者設備）及其移動路徑

**需要的資料**：
- 場域的實際尺寸和佈局
- 障礙物材質（影響信號反射/穿透）
- 基站的實際規格

---

### 階段三：RF 信號模擬（EM 模式）

**目標**：模擬信號傳播、干擾、遮蔽效應

**工作項目**：
- 使用 AODT EM 模式進行 GPU 光線追蹤
- 分析信號覆蓋範圍
- 分析多基站間的干擾情況
- 分析障礙物對信號的影響（反射、繞射、穿透）
- 產生 RF 熱力圖

**產出**：場域的 RF 環境模型

---

### 階段四：OAI RAN 資料蒐集

**目標**：從 OpenAirInterface (OAI) 實際 RAN 部署中蒐集真實數據

**工作項目**：
- 部署或連接 OAI 最新版 RAN（gNB + UE）
- 蒐集 RAN 內部物理狀態數據
  - CSI（Channel State Information）
  - RSRP / RSRQ / SINR
  - 換手事件 log
  - 基站負載
- 蒐集信號測量數據
- 將真實數據與 AODT 模擬數據對比校準

**產出**：真實 RAN 數據集，用於校準數位雙生模型

---

### 階段五：RAN 協議模擬（RAN 模式）

**目標**：在 AODT 中執行完整的 5G RAN 協議模擬

**工作項目**：
- 在 EM 模式基礎上啟用 RAN 模式
- 模擬 PHY 層（物理層）行為
- 模擬 MAC 層行為
- 使用 OAI 蒐集的真實數據校準模擬參數
- 驗證模擬結果與真實環境的一致性

**產出**：校準後的 RAN 數位雙生模型

---

### 階段六：xApp 換手策略驗證

**目標**：在數位雙生環境中測試和驗證 xApp 換手策略

**工作項目**：
- 在 AODT 上整合 O-RAN RIC（Near-RT RIC）
- 部署 xApp 換手策略
- 設計測試場景：
  - UE 在基站間移動的換手觸發
  - 高負載下的換手決策
  - 信號干擾下的換手行為
  - 障礙物遮蔽導致的換手
- 收集 KPI（換手成功率、延遲、掉話率等）
- 調整策略參數

**產出**：驗證完成的 xApp 換手策略

---

### 階段七：部署回實體環境

**目標**：將驗證過的策略部署到真實 RAN 環境

**工作項目**：
- 將 xApp 從數位雙生環境匯出
- 部署到實體 O-RAN RIC
- 在實體環境中進行小規模驗證
- 對比實體結果與數位雙生預測
- 全面部署

**產出**：在實體環境中運行的換手策略

---

## 技術架構

```
+------------------------------------------+
|          Omniverse (USD 場景)              |
|    建築物、障礙物、gNB、UE 的 3D 模型      |
+------------------------------------------+
                    |
+------------------------------------------+
|        AODT EM 模式 (GPU 光線追蹤)         |
|    信號傳播、反射、干擾、遮蔽模擬           |
+------------------------------------------+
                    |
+------------------------------------------+
|        AODT RAN 模式 (PHY/MAC)            |
|    5G NR 協議模擬、排程、資源分配           |
+------------------------------------------+
                    |
+------------------------------------------+
|        O-RAN RIC + xApp                   |
|    換手策略、決策邏輯、KPI 監控            |
+------------------------------------------+
                    |
          校準 <---> OAI 真實 RAN 數據
```

---

## 現有環境

| 項目 | 狀態 |
|---|---|
| OS | Ubuntu 22.04.5 LTS Desktop |
| GPU | NVIDIA A40-16Q (16GB VRAM, vGPU) |
| Driver | 570.211.01（需升級到 575.57.0） |
| GPU 渲染 | 已切換到 NVIDIA（xorg.conf 已修改） |
| Docker | 待安裝 |
| AODT | 待安裝 |

---

## 風險

| 風險 | 影響 | 緩解措施 |
|---|---|---|
| GPU VRAM 不足 (16GB vs 建議 48GB+) | 可能無法跑完整 RAN 模擬 | 先試 EM 模式；不行再申請更大 vGPU 或用雲端 |
| Driver 升級可能影響現有設定 | 桌面可能無法啟動 | 保留 xorg.conf.bak，可快速還原 |
| OAI RAN 數據格式與 AODT 整合 | 可能需要寫轉換工具 | 待研究 AODT 的資料匯入格式 |
| xApp 與 AODT RIC 整合 | AODT 的 O-RAN 支援程度待確認 | 查閱 AODT 1.4.0 文件中的 O-RAN 章節 |

---

## 參考資料

- [NVIDIA AODT 官方文件](https://docs.nvidia.com/aerial/aerial-dt/index.html)
- [AODT RAN Digital Twin](https://docs.nvidia.com/aerial/aerial-dt/text/ran_digital_twin.html)
- [AODT 技術部落格](https://developer.nvidia.com/blog/developing-next-gen-wireless-networks-with-nvidia-aerial-omniverse-digital-twin/)
- [NVIDIA Sionna (RF 模擬)](https://developer.nvidia.com/sionna)
- [OpenAirInterface](https://openairinterface.org/)
