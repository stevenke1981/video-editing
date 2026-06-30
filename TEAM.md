# Video Editing Suite — Team Charter

## Mission
提供可腳本化、可重現、AI 增強的影片編輯工具鏈，涵蓋從原始素材到最終上架的完整產線。

## Sub-Projects

### youtube_videos_editor
- 自動影片下載（yt-dlp）
- AI 語音轉文字字幕（Whisper）
- 雙語字幕（zh-TW + EN）合併與 ASS 樣式
- 影片旁白 / 語音解說（Edge-TTS）
- 背景音樂混音與 ducking
- YouTube 縮圖產生
- 完整批次處理管線

### capcut-videos-editor
- 類似 CapCut 的直覺式 CLI
- trim / split / merge / text / audio / speed / subtitle / export
- 所有操作底層使用 FFmpeg

## Core Principles
- **FFmpeg 優先**：所有功能建立在 FFmpeg 之上
- **腳本化**：所有操作可寫成 script 批次執行
- **可重現**：相同的輸入 + 參數 → 相同的輸出
- **無 GUI**：伺服器、CI/CD、大量批次處理友善

## Delivery Standards
- 每個操作需確認 FFmpeg 可用
- 產出檔案需可播放驗證
- 失敗時顯示明確錯誤訊息

## Related Project
- `D:\Research-Team` — LLM agent workflows research (separate project)
