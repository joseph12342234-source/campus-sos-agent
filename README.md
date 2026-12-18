# Campus SOS｜國北教大每日生存導航 AI Agent

專為大學生設計的「今日生存導航」AI Agent。結合 **Dify Workflow**、**台北大安區即時氣象（Open-Meteo API）**、**Google 日曆（`.ics` 解析）** 與**電量連動前端網頁**，協助使用者在 3 秒內看懂當下處境並產出可執行的每日攻略。

## 功能特色
- **生活情境自動感知**：支援連結真實 Google 日曆（iCal `.ics`）、體驗情境劇本與自訂行程輸入。
- **即時氣象連動**：自動抓取台北市大安區（國北教大周邊）氣溫、天氣與降雨機率。
- **電量連動情緒引導**：依使用者選擇或拖動的電量（0%～100%），動態切換最貼近當下狀態的心情快速標籤。
- **行動閉環設計**：產出可勾選的出門防呆清單、空堂時間規劃、校園補給建議，以及一鍵寫入 Google 日曆休息提醒與 BGM 聽歌連結。

## 專案檔案說明
- `index.html`：前端卡片式互動儀表板
- `api/`：Vercel Serverless Functions（`config.js`、`weather.js`、`run.js`），用於雲端安全轉發 Dify API 與氣象 API
- `server.ps1`、`start.bat`、`一鍵啟動.bat`：Windows 本機離線展示用的輕量代理伺服器

## 雲端部署方式（Vercel）
1. 匯入此 GitHub Repository 至 Vercel。
2. 於 **Environment Variables** 新增 `DIFY_API_KEY`（填入 Dify Workflow `app-...` 金鑰），即可直接部署為公開網站。
