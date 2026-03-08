將角色或武器卡面放在這裡。

現在建議直接在 [fallback_banner_feed.json](/Users/sungla/Developer/Flutter(1142)/iosdemoapp/assets/data/fallback_banner_feed.json) 的每個角色/武器條目內設定：

```json
{
  "id": "char_luuk_herssen",
  "name": "陸·赫斯",
  "displayName": "陸・赫思",
  "cardAssetPath": "assets/cards/char_luuk_herssen.png",
  "iconAssetPath": "assets/cards/char_luuk_herssen_icon.png"
}
```

欄位說明：
- `name`：原始資料名，保留用
- `displayName`：UI 顯示名稱；你要修正繁中名稱時，優先改這個
- `cardAssetPath`：首頁滿版背景、卡池詳情、大卡面使用
- `iconAssetPath`：抽卡結果 icon、小縮圖使用；不填時會自動沿用 `cardAssetPath`

建議：
- `cardAssetPath` 使用直式大圖，格式 `PNG`，比例約 `2:3`
- `iconAssetPath` 可以和 `cardAssetPath` 指向同一張圖，也可以放裁好的 icon
- 尺寸建議至少 `800x1200`

如果沒有對應卡面，UI 會顯示名稱與占位卡片，不會報錯。
