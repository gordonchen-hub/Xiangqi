# Xiangqi 專案交接給 MUSE

更新日期：2026-12-11

## 專案狀態

- Ren'Py SDK：8.5.3
- Git 分支：`main`
- Git 遠端：`origin` → `https://github.com/gordonchen-hub/Xiangqi.git`
- 畫面尺寸：1920×1080
- 最新一次 Ren'Py lint：可通過；只剩中文字型檔名的發行相容性警告。

## 已完成內容

- 四章劇情背景已換成原創東方象棋科幻美術。
- 已新增主城背景 `game/images/room.png`。
- 五張棋盤、紅黑棋子與操作標記已統一重繪。
- itch.io 封面已輸出：
  - `game/images/store/itch_cover_630x500.png`（直接上傳版）
  - `game/images/store/itch_cover_source.png`（高解析來源）
- `game/logic.rpy` 包含尚未提交的 AI／Grandmaster／搜尋與學習策略改進，請保留。
- 新增四份對局學習資料（2026-09 至 2026-10），應一併提交。
- 圖片來源及產生方式記錄於 `game/images/ASSET_PROVENANCE.md`。

## 重要檔案

- `game/script.rpy`：劇情、章節流程、背景宣告與棋盤設定。
- `game/logic.rpy`：象棋規則、AI、搜尋、機器學習資料匯出。
- `game/screens.rpy`：棋盤畫面與互動 UI。
- `game/images/`：遊戲圖片及現有音效。
- `game/ml_dataset/`：AI 對局資料。
- `tools/generate_original_assets.ps1`：棋盤與棋子原創素材產生器。

## 必須注意

1. `Xiangqi-1.0-dists/` 是舊 Web 發行包，仍含替換前圖片；已改為不再追蹤。請勿把舊發行包重新加入 Git。
2. Git 歷史中的舊 commit 仍可能包含舊圖片；若要徹底公開發行，之後需另行清理 Git 歷史。
3. 現有五個音效／音樂檔的來源與授權尚未驗證：
   `bg_music.mp3`、`eat.mp3`、`lose.mp3`、`move.wav`、`win.mp3`。
   公開或商業發布前應稽核或換成明確 CC0／自製素材。
4. `game/fonts/辰宇落雁體.ttf` 的非 ASCII 檔名會觸發 Ren'Py 發行警告；若改名，必須同步更新所有程式引用。
5. `project.json` 是本機 Ren'Py Launcher 偏好，已忽略，不需要提交。

## 建議 MUSE 接續工作

1. 實際遊玩四章，檢查 AI 回合、勝負流程、悔棋與技能效果。
2. 稽核或替換所有音效與背景音樂。
3. 修正字型檔名警告。
4. 用目前原始碼重新建立 Web 發行包，再上傳 itch.io。
5. 更新版本號與 README／遊戲操作說明。

## 驗證指令

在專案根目錄執行：

```powershell
& "..\..\renpy.exe" "." lint
```

GitHub 更新完成後，MUSE 應先閱讀本文件及
`game/images/ASSET_PROVENANCE.md`，不要從舊發行包還原任何圖片。
