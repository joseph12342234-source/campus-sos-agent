# Campus SOS｜國北教大每日生存導航 AI Agent

## 線上立即試玩（Dify 工作流公開版）
👉 [貼上你的Dify公開網址](https://udify.app/workflow/SiarqemhvKzBVTYz)

專為大學生設計的「今日生存導航」AI Agent。結合 **Dify Workflow**、**台北大安區即時氣象（Open-Meteo API）**、**Google 日曆（`.ics` 解析）** 與**電量連動前端網頁**，協助使用者在 3 秒內看懂當下處境並產出可執行的每日攻略。

## 功能特色
- **生活情境自動感知**：支援連結真實 Google 日曆（iCal `.ics`）、體驗情境劇本與自訂行程輸入。
- **即時氣象連動**：自動抓取台北市大安區（國北教大周邊）氣溫、天氣與降雨機率。
- **電量連動情緒引導**：依使用者選擇或拖動的電量（0%～100%），動態切換最貼近當下狀態的心情快速標籤。
- **行動閉環設計**：產出可勾選的出門防呆清單、空堂時間規劃、校園補給建議，以及一鍵寫入 Google 日曆休息提醒與 BGM 聽歌連結。

## 專案檔案說明
- `index.html`：前端卡片式互動儀表板
- `server.ps1`：Windows 本地輕量代理伺服器（安全轉發 Dify Workflow API 與氣象 API）
- `start.bat` / `一鍵啟動.bat`：一鍵啟動本地網頁伺服器

## 本機啟動方式（Windows）
1. 雙擊 `start.bat`（或 `一鍵啟動.bat`），瀏覽器會自動開啟 `http://localhost:8787`。
2. 點擊網頁右上角「點此設定 Dify 金鑰」，貼上由 Dify Workflow「存取點」取得之 `app-...` API 金鑰（僅儲存在本機 `config.json`，不會上傳至 GitHub）。
3. 選擇今日行程來源、體感電量與心情，點擊「產生今日生存攻略」即可使用。
