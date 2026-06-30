# CapCut-like Video Editor CLI — FFmpeg Backend

## Mission

提供類似 **CapCut** 的直覺式命令列影片編輯體驗，底層完全使用 **FFmpeg** 引擎。
無需 GUI，腳本化自動產線，所有操作都可重現。

## Core Philosophy

```
capcut trim      →  ffmpeg -ss/-to + libx264
capcut split     →  ffmpeg -ss (分兩次輸出)
capcut merge     →  ffmpeg concat demuxer
capcut text      →  ffmpeg drawtext 濾鏡
capcut audio     →  ffmpeg amix + volume
capcut speed     →  ffmpeg setpts + atempo
capcut subtitle  →  ffmpeg subtitles filter + force_style
capcut export    →  ffmpeg libx264 + aac 重新編碼
capcut info      →  ffprobe JSON 摘要
```

- 所有指令皆圍繞 FFmpeg 封裝，無額外依賴
- 可直接取用 FFmpeg 的所有格式、編解碼器、濾鏡
- 80% 的常見剪輯操作可一鍵完成；進階需求回到原始 FFmpeg

## Quick Reference

### 剪輯
```powershell
.\capcut.ps1 trim input.mp4 -start 00:30 -end 01:30 -o clip.mp4
```

### 分割
```powershell
.\capcut.ps1 split input.mp4 -at 00:45
```

### 合併
```powershell
.\capcut.ps1 merge "part1.mp4,part2.mp4" -o merged.mp4
```

### 文字
```powershell
.\capcut.ps1 text input.mp4 -t "超強解說" -FontSize 48 -o titled.mp4
```

### 背景音樂
```powershell
.\capcut.ps1 audio input.mp4 -bgm bgm.mp3 -o with_bgm.mp4
```

### 速度
```powershell
.\capcut.ps1 speed input.mp4 -rate 2.0 -o fast.mp4
```

### 字幕
```powershell
.\capcut.ps1 subtitle input.mp4 -srt caption.srt -o subbed.mp4
```

### 資訊
```powershell
.\capcut.ps1 info input.mp4
```

## Scope

**In scope:**
- 影片/音訊的 trim、split、merge
- 文字疊加（drawtext 濾鏡）
- 背景音樂混音（amix + volume）
- 播放速度調整（setpts + atempo）
- 字幕燒錄（subtitles filter）
- 格式轉換與匯出（libx264 + aac）
- 檔案資訊查詢（ffprobe）

**Out of scope:**
- 多軌道 Timeline 編輯（使用專業 NLE）
- 即時預覽（本技能為批次/非互動模式）
- AI 影片生成

## Quality Gates

- [ ] FFmpeg 已安裝 (`ffmpeg -version`)
- [ ] 輸入檔案存在且格式正確
- [ ] 輸出路徑有足夠磁碟空間
- [ ] 操作後產出檔案可播放、可讀取

## Dependencies

- **FFmpeg** 6.0+（必需）
- PowerShell 7+（Windows）或 PowerShell Core（跨平台）

## Related Skill

本技能為 **video-editing** 專案的一部分。
姊妹技能 **youtube-videos-editor** 提供完整影片產線（下載、Whisper 字幕、旁白、縮圖）。
