# Omniverse USD 資產清單（場景 / 人物）

> 更新日期：2026-04-15

這份表格整理你目前解壓後「可直接用」的 USD 入口檔，並用中文描述每個檔案在模擬中代表什麼（情境/角色）。

## 場景（Scene Templates）

| 分類 | 檔名 | 路徑 | 中文用途（在模擬什麼） | 建議用途（RAN DT） |
|---|---|---|---|---|
| Default | DefaultStage.usd | [omniverse/USD_dataset/Scene_Templates_NVD@10011/Assets/Scenes/Templates/Default/DefaultStage.usd](../USD_dataset/Scene_Templates_NVD@10011/Assets/Scenes/Templates/Default/DefaultStage.usd) | Omniverse 的「預設空白舞台」基底場景（含基本光/地面配置的模板） | 當作新場景起點；再把 gNB/UE/建築 reference 或程式生成進來 |
| Basic | white_void.usd | [omniverse/USD_dataset/Scene_Templates_NVD@10011/Assets/Scenes/Templates/Basic/white_void.usd](../USD_dataset/Scene_Templates_NVD@10011/Assets/Scenes/Templates/Basic/white_void.usd) | 無限白棚/白色虛空場景（乾淨背景） | 做「物件可視化」與 debug（不干擾視覺） |
| Basic | clean_cloudy_sky_and_floor.usd | [omniverse/USD_dataset/Scene_Templates_NVD@10011/Assets/Scenes/Templates/Basic/clean_cloudy_sky_and_floor.usd](../USD_dataset/Scene_Templates_NVD@10011/Assets/Scenes/Templates/Basic/clean_cloudy_sky_and_floor.usd) | 室外陰天天空 + 地面（簡單戶外氛圍） | 快速做「戶外」的 UE/gNB 視覺展示；也適合先跑 RF 大致路徑 |
| Basic | abandoned_parking_lot.usd | [omniverse/USD_dataset/Scene_Templates_NVD@10011/Assets/Scenes/Templates/Basic/abandoned_parking_lot.usd](../USD_dataset/Scene_Templates_NVD@10011/Assets/Scenes/Templates/Basic/abandoned_parking_lot.usd) | 「模板 wrapper」入口（此包多為幾 KB 的 stage wrapper；不保證含停車場幾何遮蔽物） | 建議當作背景/地面模板；若要遮蔽/NLoS，改用程式化建築或另下載含幾何的場景資產包 |
| Interior | ZetCG_ExhibitionHall.usd | [omniverse/USD_dataset/Scene_Templates_NVD@10011/Assets/Scenes/Templates/Interior/ZetCG_ExhibitionHall.usd](../USD_dataset/Scene_Templates_NVD@10011/Assets/Scenes/Templates/Interior/ZetCG_ExhibitionHall.usd) | 「模板 wrapper」入口（可能需要外部內容庫/Nucleus 才有完整展廳幾何） | 若你本機只有此包，先當作背景模板；遮蔽請用程式化建築或改用含完整幾何的資產 |
| LookDev | Decor_Concrete.usd | [omniverse/USD_dataset/Scene_Templates_NVD@10011/Assets/Scenes/Templates/LookDev/Decor_Concrete.usd](../USD_dataset/Scene_Templates_NVD@10011/Assets/Scenes/Templates/LookDev/Decor_Concrete.usd) | 混凝土風格的 LookDev 展示場景（材質/打光用） | 主要是視覺/材質展示；RF 方面可當作「室內硬材質」的簡化測試 |
| LookDev | Decor_Wood.usd | [omniverse/USD_dataset/Scene_Templates_NVD@10011/Assets/Scenes/Templates/LookDev/Decor_Wood.usd](../USD_dataset/Scene_Templates_NVD@10011/Assets/Scenes/Templates/LookDev/Decor_Wood.usd) | 木質風格的 LookDev 展示場景（材質/打光用） | 視覺/材質展示；RF 方面可當作「室內木材質」的簡化測試 |
| Outdoor | Puddles.usd | [omniverse/USD_dataset/Scene_Templates_NVD@10011/Assets/Scenes/Templates/Outdoor/Puddles.usd](../USD_dataset/Scene_Templates_NVD@10011/Assets/Scenes/Templates/Outdoor/Puddles.usd) | 戶外地面水窪（濕地/反射感強的地面） | 視覺上有反射效果；RF 方面可用來做「戶外地表」的簡化展示 |

## 人物（Characters）

| 分類 | 檔名 | 路徑 | 中文角色/模擬對象（在模擬什麼） | 建議用途（RAN DT） |
|---|---|---|---|---|
| 一般人（ActorCore） | business-f-0002.usd | [omniverse/USD_dataset/Characters_NVD@10012/Assets/Characters/Reallusion/ActorCore/Business_F_0002/business-f-0002.usd](../USD_dataset/Characters_NVD@10012/Assets/Characters/Reallusion/ActorCore/Business_F_0002/business-f-0002.usd) | 商務女性/辦公族行人（一般 UE 代表） | 最適合當 UE：城市/辦公區行人移動、handover 測試 |
| 一般人（ActorCore） | party-m-0001.usd | [omniverse/USD_dataset/Characters_NVD@10012/Assets/Characters/Reallusion/ActorCore/Party_M_0001/party-m-0001.usd](../USD_dataset/Characters_NVD@10012/Assets/Characters/Reallusion/ActorCore/Party_M_0001/party-m-0001.usd) | 一般男性行人（偏休閒/社交風格的 UE 代表） | 當 UE；可與商務角色混合做多 UE 視覺/路徑 |
| 一般人（ActorCore） | uniform_f_0001.usd | [omniverse/USD_dataset/Characters_NVD@10012/Assets/Characters/Reallusion/ActorCore/Uniform_F_0001/uniform_f_0001.usd](../USD_dataset/Characters_NVD@10012/Assets/Characters/Reallusion/ActorCore/Uniform_F_0001/uniform_f_0001.usd) | 制服女性（可當作保全、交管、服務人員等 UE 代表） | 當 UE；也可當「固定或小範圍巡邏」的 UE 行為模型 |
| 一般人（ActorCore） | uniform_m_0001.usd | [omniverse/USD_dataset/Characters_NVD@10012/Assets/Characters/Reallusion/ActorCore/Uniform_M_0001/uniform_m_0001.usd](../USD_dataset/Characters_NVD@10012/Assets/Characters/Reallusion/ActorCore/Uniform_M_0001/uniform_m_0001.usd) | 制服男性（同上，可當保全/交管/工作人員 UE） | 當 UE；適合做「特定區域」的 coverage/切換測試 |
| 其他角色 | Debra.usd | [omniverse/USD_dataset/Characters_NVD@10012/Assets/Characters/Reallusion/Debra/Debra.usd](../USD_dataset/Characters_NVD@10012/Assets/Characters/Reallusion/Debra/Debra.usd) | 女性角色（細節較多的角色資產） | 當 UE 的「高擬真外觀」展示；若你要做 demo 很適合 |
| 其他角色 | Worker.usd | [omniverse/USD_dataset/Characters_NVD@10012/Assets/Characters/Reallusion/Worker/Worker.usd](../USD_dataset/Characters_NVD@10012/Assets/Characters/Reallusion/Worker/Worker.usd) | 工人/施工人員（戶外或工地情境的 UE 代表） | 當 UE；可搭配戶外場景（停車場/工地）測試遮蔽 |
| 其他角色 | Orc.usd | [omniverse/USD_dataset/Characters_NVD@10012/Assets/Characters/Reallusion/Orc/Orc.usd](../USD_dataset/Characters_NVD@10012/Assets/Characters/Reallusion/Orc/Orc.usd) | 奇幻生物（非寫實角色，主要是視覺資產） | 一般不建議用在真實 RAN 情境；但可用於壓測「多個動態角色」的流程 |

## 建築 / AEC（AECDemo）

> 這包主要是 AEC 的 BrownstoneDemo（住宅街區）。以下列出「最常用、可直接 reference」的建築與 demo world 入口 USD。

| 分類 | 檔名 | 路徑 | 中文用途（在模擬什麼） | 建議用途（RAN DT） |
|---|---|---|---|---|
| AEC Demo World | World_BrownstoneDemopack_Lite(11Gb).usd | [omniverse/USD_dataset/AECDemo_NVD@10012/Demos/AEC/BrownstoneDemo/World_BrownstoneDemopack_Lite(11Gb).usd](../USD_dataset/AECDemo_NVD@10012/Demos/AEC/BrownstoneDemo/World_BrownstoneDemopack_Lite(11Gb).usd) | BrownstoneDemo 的完整展示世界（Lite 版本入口） | 直接開這個做「完整街區」的遮蔽/反射 demo（資源較重） |
| AEC Demo World | World_BrownstoneDemopack_Brownstone(8Gb).usd | [omniverse/USD_dataset/AECDemo_NVD@10012/Demos/AEC/BrownstoneDemo/World_BrownstoneDemopack_Brownstone(8Gb).usd](../USD_dataset/AECDemo_NVD@10012/Demos/AEC/BrownstoneDemo/World_BrownstoneDemopack_Brownstone(8Gb).usd) | BrownstoneDemo 的完整展示世界（Brownstone 版本入口） | 同上；用於較完整的遮蔽物/街區幾何 |
| Building | Brownstone01.usd | [omniverse/USD_dataset/AECDemo_NVD@10012/Demos/AEC/BrownstoneDemo/Assets/Brownstone01.usd](../USD_dataset/AECDemo_NVD@10012/Demos/AEC/BrownstoneDemo/Assets/Brownstone01.usd) | 單棟 Brownstone 住宅（建築遮蔽物） | 當作「獨立建築遮蔽物」放進 RAN 場景，做 NLoS/反射/陰影 |
| Building | Brownstone02.usd | [omniverse/USD_dataset/AECDemo_NVD@10012/Demos/AEC/BrownstoneDemo/Assets/Brownstone02.usd](../USD_dataset/AECDemo_NVD@10012/Demos/AEC/BrownstoneDemo/Assets/Brownstone02.usd) | 單棟 Brownstone 住宅（另一款） | 同上；用多樣建築形狀增加幾何複雜度 |
| Building | Brownstone03.usd | [omniverse/USD_dataset/AECDemo_NVD@10012/Demos/AEC/BrownstoneDemo/Assets/Brownstone03.usd](../USD_dataset/AECDemo_NVD@10012/Demos/AEC/BrownstoneDemo/Assets/Brownstone03.usd) | 單棟 Brownstone 住宅（另一款） | 同上 |
| Building Variant | Brownstone02_Referenced.usd | [omniverse/USD_dataset/AECDemo_NVD@10012/Demos/AEC/BrownstoneDemo/Assets/Create_Brownstone02/Brownstone02_Referenced.usd](../USD_dataset/AECDemo_NVD@10012/Demos/AEC/BrownstoneDemo/Assets/Create_Brownstone02/Brownstone02_Referenced.usd) | Brownstone02 的 reference/組裝版本（常用於示範 reference workflow） | 適合當作「reference 版本建築」放進場景做 asset pipeline demo |
| Building Variant | Brownstone02_Backyard.usd | [omniverse/USD_dataset/AECDemo_NVD@10012/Demos/AEC/BrownstoneDemo/Assets/Create_Brownstone02/Brownstone02_Backyard.usd](../USD_dataset/AECDemo_NVD@10012/Demos/AEC/BrownstoneDemo/Assets/Create_Brownstone02/Brownstone02_Backyard.usd) | Brownstone02 + 後院/周邊（較完整戶外） | 當作更複雜遮蔽與反射物件（牆/圍籬/周邊） |
| Site | BrownstoneSite.usd | [omniverse/USD_dataset/AECDemo_NVD@10012/Demos/AEC/BrownstoneDemo/Assets/BrownstoneSite.usd](../USD_dataset/AECDemo_NVD@10012/Demos/AEC/BrownstoneDemo/Assets/BrownstoneSite.usd) | 場地/街區地面與配置（site） | 可搭配單棟建築做更合理的街區尺度 |

## 動畫 / Skeleton（AnimGraph）

> 你說動畫先不管；這裡先把「可用的入口 USD」列出，之後要接動畫再用。

| 分類 | 檔名 | 路徑 | 中文用途（在模擬什麼） | 建議用途（RAN DT） |
|---|---|---|---|---|
| Character (Rigged) | biped_demo.usd | [omniverse/USD_dataset/AnimGraph_NVD@10010/Assets/AnimGraph/104.0/Characters/NVIDIA/biped_demo.usd](../USD_dataset/AnimGraph_NVD@10010/Assets/AnimGraph/104.0/Characters/NVIDIA/biped_demo.usd) | 內建 biped 範例角色（有骨架/可套 skelanim） | 當作「可動畫 UE」的技術驗證角色 |
| SkelAnim | stand_idle_loop.skelanim.usd | [omniverse/USD_dataset/AnimGraph_NVD@10010/Assets/AnimGraph/104.0/Animations/NVIDIA/biped_demo/stand_idle_loop.skelanim.usd](../USD_dataset/AnimGraph_NVD@10010/Assets/AnimGraph/104.0/Animations/NVIDIA/biped_demo/stand_idle_loop.skelanim.usd) | 站立待機循環動畫 | 之後可用來做 UE 原地等待/停留 |
| SkelAnim | stand_walk_loop.skelanim.usd | [omniverse/USD_dataset/AnimGraph_NVD@10010/Assets/AnimGraph/104.0/Animations/NVIDIA/biped_demo/stand_walk_loop.skelanim.usd](../USD_dataset/AnimGraph_NVD@10010/Assets/AnimGraph/104.0/Animations/NVIDIA/biped_demo/stand_walk_loop.skelanim.usd) | 走路循環動畫 | 之後可用於 UE 移動（視覺） |
| SkelAnim | push_button.skelanim.usd | [omniverse/USD_dataset/AnimGraph_NVD@10010/Assets/AnimGraph/104.0/Animations/NVIDIA/biped_demo/push_button.skelanim.usd](../USD_dataset/AnimGraph_NVD@10010/Assets/AnimGraph/104.0/Animations/NVIDIA/biped_demo/push_button.skelanim.usd) | 按按鈕動作 | 當作事件觸發動作範例 |

## 使用方式（最短路徑）

- 場景：用 Omniverse 的「File → Open」打開上面的場景 USD。
- 人物：在 Stage 裡選一個 prim（例如 `/World/UE_0`），用「Add Reference」把人物 USD reference 進去，或直接從 Content Browser 拖曳進場景。
