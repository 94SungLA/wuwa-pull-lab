# 鳴潮抽卡規劃

`鳴潮抽卡規劃` 是一個以 Flutter 開發、偏向 iOS 橫向體驗的本地優先工具，聚焦在《鳴潮》卡池模擬、抽卡歷史分析與 Monte Carlo 風險評估。

這個專案的核心目標不是重現完整遊戲客戶端，而是提供一個可離線使用、可持續擴充、接近玩家實際決策流程的抽卡分析工具：
- 先選卡池
- 模擬單抽 / 十連
- 累積保底與大保底狀態
- 分析自己到底有多常歪
- 用 Monte Carlo 估算資源成功率

## 功能介紹

### 1. 卡池主畫面
- 以卡池角色 / 武器大圖作為滿版背景
- 左側固定卡池切換列
- 右下可直接進行：
  - 抽卡歷史分析
  - 模擬單抽
  - 模擬十連

### 2. 抽卡模擬
- 支援單抽與十連
- 支援角色池 / 武器池
- 模擬保底與保證狀態
- 支援抽卡演出影片播放
- 抽卡結果以 icon 形式顯示

### 3. 抽卡機制模擬
- 5★ 基礎機率：`0.8%`
- 4★ 基礎機率：`6.0%`
- 角色池 `80` 抽 5★ 保底
- `10` 抽至少 4★ 或以上
- 角色池 5★ 採 `50/50`
- 武器池 5★ 為當期限定直出
- 同一期共享 `pitySharedGroup` 的卡池會共用保底進度
- 已加入社群實測校準版軟保底曲線

說明：
- 官方公開的是基礎機率與硬保底
- 軟保底曲線為社群實測推定，用於讓模擬更貼近玩家體感

### 4. 歷史分析
- 總抽數
- 5★ / 4★ 數量
- 平均每 5★ 抽數
- 平均每 4★ 抽數
- 最早 / 最近 / 平均 5★ 保底
- 50/50 勝率
- 歪掉次數
- 限定 5★ / 常駐 5★ 統計
- 目前大保底狀態摘要
- 幸運等級：`SSS / S / A / B / C / D`
- 固定規則判斷的繁中評語，例如：
  - `歐到離譜`
  - `今天還算能抽`
  - `建議觀望`
  - `你今天先冷靜`

### 5. Monte Carlo 風險分析
- 可設定：
  - 卡池
  - 當前 5★ 保底
  - 當前 4★ 保底
  - 是否為大保底
  - 可用抽數
  - 目標類型
- 目標類型支援：
  - 當期角色 x1
  - 當期角色 xN
  - 專武 x1
  - 角色 + 武器
- 模式支援：
  - `快速`：1000 次
  - `標準`：10000 次
  - `除錯`：可自訂 trial count
- 輸出：
  - 成功率
  - 平均抽數
  - 中位數
  - P80 / P90
  - 最小 / 最大樣本抽數
  - 最常見抽數區間
  - 風險建議

風險分級規則：
- `>= 85%`：Safe to pull
- `60%–84%`：Reasonable risk
- `35%–59%`：Risky
- `< 35%`：Very risky

## 專案結構

```text
lib/
  app/
    app.dart
    router.dart
    theme.dart
  features/
    analysis/
      domain/
      presentation/
    animation/
      presentation/
    banners/
      data/
      domain/
      presentation/
    evaluator/
      domain/
      presentation/
    simulator/
      domain/
      presentation/
assets/
  animations/
  cards/
  data/
test/
```

目前的設計原則：
- UI 與商業邏輯分離
- 模擬規則集中在 domain service
- 分析邏輯使用純 Dart 可測試函式
- 本地資料優先，不依賴後端

## 主要技術

- Flutter
- Riverpod
- GoRouter
- fl_chart
- video_player

## 本地資料與素材

### 卡池資料

目前 fallback 卡池資料放在：

- [assets/data/fallback_banner_feed.json](/Users/sungla/Developer/Flutter(1142)/iosdemoapp/assets/data/fallback_banner_feed.json)

每個角色 / 武器條目支援：
- `name`
- `displayName`
- `cardAssetPath`
- `iconAssetPath`

也就是說，更新正確名稱或換圖時，通常只需要改這份 JSON。

### 卡面素材

卡面請放在：

- [assets/cards/README.md](/Users/sungla/Developer/Flutter(1142)/iosdemoapp/assets/cards/README.md)

建議欄位：
- `cardAssetPath`：首頁滿版大圖
- `iconAssetPath`：抽卡結果 icon / 縮圖

### 抽卡演出素材

抽卡影片請放在：

- [assets/animations/README.md](/Users/sungla/Developer/Flutter(1142)/iosdemoapp/assets/animations/README.md)

目前支援：
- `gacha_ing_rarity_5_fixed.mp4`
- `gacha_ing_rarity_4.mp4`

## 開發環境

### 需求

- Flutter `3.41.x` 或相近版本
- Dart `3.11.x`
- Xcode
- iOS Simulator

### 安裝依賴

```bash
flutter pub get
```

### 執行

```bash
flutter run -d "iPhone 17 Pro Max"
```

### 靜態檢查

```bash
flutter analyze
```

### 測試

```bash
flutter test
```

## 設計說明

### 為什麼是橫向介面

這個專案的首頁與模擬頁刻意朝遊戲喚取畫面靠近，因此使用橫向版型：
- 左側卡池切換
- 中央 / 背景為角色或武器主視覺
- 右下保留主要操作按鈕

### 為什麼還保留 `evaluator`

舊的 `evaluator` 模組已存在於專案中。現在新的分析頁已整合：
- 歷史分析
- Monte Carlo 分析

目前 `/evaluator/:bannerId` 已導向新的分析頁 Monte Carlo 分頁，以避免舊入口失效。

## 已完成的分析邏輯

### 歷史分析
- 基礎抽數統計
- 5★ 保底統計
- 50/50 勝負統計
- 歪掉統計
- 幸運等級與評語
- 目標效率分析

### Monte Carlo
- 共享現有抽卡規則
- 可背景計算
- 支援區間分布與分位數
- 支援風險建議分類

## 測試覆蓋

目前已有測試覆蓋：
- 保底觸發
- 50/50 保證邏輯
- 百分位統計
- 歷史分析
- 目標判定
- Monte Carlo 匯總
- 基本 widget smoke test

## 注意事項

- 這是一個本地模擬工具，不會讀取遊戲帳號真實資料
- 社群校準軟保底不等於官方明示概率
- 如果缺少圖片或影片素材，UI 會使用 fallback 顯示，不會直接崩潰

## 後續可擴充方向

- 更完整的歷史時間線
- 更像遊戲的結果結算頁動畫
- 分析頁圖表再細化
- 角色 / 武器圖鑑資料拆分為獨立 catalog
- 分析模型切換：
  - 官方保守版
  - 社群校準版

## 授權與用途

本專案目前為私人開發用途，未串接官方服務，亦不包含後端。
