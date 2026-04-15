# SKILL: Omniverse Kit × USD 造景與相容性調整（RAN Scene Builder 實戰版）

> 目標：把「看得到、可切換顯示內容、資產可 reference、跨版本不易炸」這件事做成可重複套用的工作方法。
>
> 適用情境：
> - Omniverse Kit App / Extension 以 Python 程式化建立 USD Scene
> - 需要外部 USD 資產 reference（環境模板、角色）
> - 在 Storm / RTX / 不同 USD Python 綁定版本下維持可用

---

## 1) USD 核心概念（做工具的人要抓的那幾個）

### 1.1 Stage / Prim / Path
- **Stage**：整個 USD 場景容器。
- **Prim**：場景中的節點（Xform、Mesh、Light、BasisCurves…）。
- **Path**：Prim 的唯一識別（例：`/World/UE_1`）。

常用：
- `stage.GetPrimAtPath("/World")`
- `prim.IsValid()`：任何操作前都要先檢查。

### 1.2 Xformable 與 XformOps（translate/scale/rotate）
- Omniverse 常用 `UsdGeom.Xformable` + `AddTranslateOp/AddScaleOp/...`。
- 已存在 xformOp 時：要**讀出原 precision**，用一致的 Vec3f/Vec3d 設值，避免型別錯配。

實戰要點：
- 不要假設一定是 double 或 float。
- 寫工具時最好封裝 `_set_xform()`。

### 1.3 Reference（引用外部 USD）
- `prim.GetReferences().AddReference(asset_path)`
- Reference 是**非破壞式**重用資產；但你對 referenced prim 下的屬性覆寫，會產生 override。

實戰要點：
- 在你要「可重建」的工具裡，Reference 前先 `ClearReferences()`，避免疊加。

### 1.4 Meters Per Unit / Up Axis（單位與軸向）
- `UsdGeom.SetStageMetersPerUnit(stage, 1.0)`
- `UsdGeom.SetStageUpAxis(stage, UsdGeom.Tokens.y)`

最常見坑：
- **角色資產很多是 cm authored**（高度約 170–200「units」），但你的 stage 是 1 unit = 1 m。
- 如果直接用 bbox 算出 177.89 並當成「177.89 m」，就會把人縮到幾乎看不到。

---

## 2) Kit Extension 造景技術（我們這個專案用到的）

### 2.1 最小可用流程（Build / Clear）
- Build：
  1) 讀 config（JSON）
  2) 確保 `/World`
  3) Reference 環境模板 `/World/Environment`
  4) 建 lights
  5) 建 gNB / UE / buildings
  6) Frame camera

- Clear：刪除 `/World` 子節點（保留 `/World` 本身）。

### 2.2 Config 驅動（避免把 UI 寫死）
建議 config 包含：
- `environment.template_usd`
- `environment.force_clear_material_bindings`（只在 Storm 需要時才清）
- `ue_asset.usd`, `ue_asset.target_height_m`
- `render_only_gnb`, `skip_buildings`, `skip_ues`

### 2.3 Camera framing（跨版本穩定做法）
優先：
- `omni.kit.viewport.utility.frame_viewport_prims(...)`

再 fallback：
- `FramePrimsCommand`（不同 Kit 版本 signature 會變；有的必填 `prim_to_move`）

實戰要點：
- framing 的 prims 要包含環境 ground（否則你會只看到 grid，以為 template 沒載）。

---

## 3) 常見相容性坑與修法（重點是「不猜版本」）

### 3.1 `UsdGeom.BBoxCache.__init__ signature mismatch`
現象：
- 同一段 Python 在不同 USD build 上，BBoxCache 的 Python signature 不一樣。

解法（實戰版）：
- 優先用**位置參數**建立 `UsdGeom.BBoxCache(timeCode, purposes, useExtentsHint)`
- 失敗再 `except TypeError` 加第四參數（某些 build 有 ignoreVisibility）。

### 3.2 角色 reference 的自動縮放（cm vs m）
現象：
- bbox 高度落在 50–300 這種值（很像 cm），但 stage metersPerUnit 是 1.0（m）。

我們採用的 heuristic：
- 若 `meters_per_unit >= 0.5` 且 `50 <= height <= 300` 且原本算出的 `scale_factor < 0.1`
  - 視為 cm authored：`scale_factor *= 100`

### 3.3 Storm 白畫面 / 材質不支援
現象：
- Storm 對 MDL/某些 OmniPBR 支援不完整，會全白或不如預期。

解法策略：
- 用 `displayColor` fallback 讓「至少看得到」
- **只有在 Storm 時**（或你 config 強制）才清 `material:binding*`，避免 RTX 下破壞材質並引發 Fabric 警告。

### 3.4 RTX Hydra `widths primvar is not valid`（BasisCurves）
現象：
- 你畫 ring wave 用 BasisCurves，但 widths 陣列長度不符合 Hydra 期待（常被解讀成 vertex interpolation）。

穩定解法（最不會吵的）：
- widths 用 **vertex**：提供 `len(points)` 個 width
- `UsdGeom.Curves(prim).SetWidthsInterpolation(UsdGeom.Tokens.vertex)`

此外：
- 工具要能「Wave 已存在也更新」，不然你改程式但舊 prim 還在，warning 永遠不消失。

### 3.5 場景 template 看起來像「背景貼圖 / 一片地」（其實是 wrapper USD）
現象：
- 你切換到 `abandoned_parking_lot` / `ZetCG_ExhibitionHall` 之類模板，但畫面看起來幾乎沒有 3D 遮蔽物。
- 你的 fallback log 可能只顯示 colored 很少 mesh（例如 1 個）。

典型原因：
- 入口 `.usd` 檔案本身很小（幾 KB～幾十 KB），只負責 reference/payload 到「外部內容庫」（Nucleus/內容伺服器/另一包資產）。
- 你手上這包資料（例如 `Scene_Templates_NVD@10011`）如果只有 `Assets/Scenes/Templates`，通常代表它不含真正場景幾何。

快速判斷：
- 檢查模板 `.usd` 檔案大小（`ls -lh`）。若只有幾 KB，先假設它是 wrapper。
- 檢查資產包是否包含 template 以外的 Scenes/Props/Environments 等資料夾；若沒有，表示缺幾何資產。

工作策略：
- 若你要做 RT 遮蔽仿真：不要只靠 template；請用程式化 buildings/道具，或確保外部內容庫可用（Nucleus 可連、資產已下載/已 cache）。

---

## 4) Warning 快速分級（該修 vs 可忽略）

### 4.1 優先修（會影響你做的幾何/資料）
- `rtx.hydra ... widths primvar is not valid`
- `BBoxCache signature mismatch`

### 4.2 次要（不致命，但會吵、可能影響視覺控制）
- `omni.fabric.plugin Unsupported type encountered during VtValue extraction`
- `Attempting to set an invalid data source to array attribute`

這類通常來自：
- 錯誤型別的 array attribute
- 或對不存在/不一致的 relationship 做操作

### 4.3 多半可忽略（資產/版本相容性提示）
- `MDLC:COMPILER unused parameter` / `soft_range ignored`
- `omni.rtx.materials Parameter ... not available in the MDL representation`

重點：
- 只要畫面正常、場景建置正常，這些通常不需要追到零。

---

## 5) 實作模板（你下個 Extension 可以直接複製的骨架）

### 5.1 可靠的 reference + xform
- 先確保 Xform prim 存在
- `ClearReferences()` 再 `AddReference()`
- translate/scale 走封裝 `_set_xform()`

### 5.2 可靠的 bbox + auto-scale + 貼地
- bbox：使用兼容的 BBoxCache 建立方式
- auto-scale：加入 cm authored heuristic
- 貼地：用 bbox 的 minY 與 desired ground y 做 delta

### 5.3 可靠的曲線 primvar（BasisCurves）
- points、curveVertexCounts、type
- widths：vertex + 長度匹配

---

## 6) 本專案已驗證的設計決策（為什麼這樣做）

- **不硬鎖 renderer**：讓使用者可在 UI 切 RTX/Storm。
- **Storm 才做 aggressive fallback**：RTX 下保留資產材質，降低 Fabric warning。
- **用 config 控制顯示**：`render_only_gnb/skip_*` 讓你能快速 isolate 問題。
- **framing 包含 environment**：避免使用者誤判「模板沒載」。

---

## 7) 你可以立刻使用的 Debug Checklist

1) 確認 runtime 真的載到哪份 extension：startup log 印 `__file__`
2) 若 UE 不見：看 auto-scale log（是否縮到 0.01~0.02）
3) 若畫面全白：
   - Storm：走 displayColor fallback +（必要時）清 material binding
   - RTX：不要清材質，改查 MDL warning 是否只是參數忽略
4) 若 wave 噴 widths：改成 vertex widths array（長度=points）
5) 若 template 看不到：framing 加入 `/World/Environment/ground`
6) 若 template 「像背景」：先看模板 `.usd` 大小；幾 KB 通常是 wrapper，需外部內容庫或改用程式化遮蔽物

---

## 8) 延伸：下一步接 Sionna RT / KPM / RIC

Omniverse 端先做到：
- 位置、朝向、資產、可見性、可切模式

再接：
- 把 gNB/UE 的 pose 與 metadata（頻率、Tx power、天線）輸出成可被 Sionna 使用的資料
- 或把幾何導出成 RT 可用的 mesh/材質簡化版本

---

如果你希望我把這份 skill 拆成更「可被流程引用」的多檔（例如 `usd_basics.md`, `kit_extension_patterns.md`, `warnings_triage.md`），我也可以再幫你整理。