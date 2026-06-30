---
name: youtube-video-editor
description: >
  專業 YouTube 影片自動化編輯技能 — 涵蓋 FFmpeg 核心操作（剪裁、合併、裁切、濾鏡）、
  自動靜音偵測與跳剪（auto-editor / silence removal）、AI 語音轉字幕
  （Whisper / Whisper.cpp / faster-whisper / FFmpeg 8.0 原生 Whisper 濾鏡）、
  背景音樂混合（amix / acrossfade）、YouTube 下載（yt-dlp）、
  MCP 影片編輯伺服器（mcp-video）整合。提供從下載到出版的完整自動化產線。
version: 1.1.0
author: Research Team
license: MIT
tags:
  - youtube
  - video-editing
  - ffmpeg
  - subtitle
  - whisper
  - auto-editor
  - yt-dlp
  - bgm
  - audio-mixing
  - silence-removal
  - jump-cut
  - automation
  - video-processing
  - mcp
  - mcp-video
  - captions
  - srt
  - transcoding
  - batch-processing
  - content-creation
  - windows
  - powershell
  - bilingual-subtitle
  - zh-TW
  - traditional-chinese
  - translation
  - marianmt
  - opencc
  - s2t
  - en-to-zh
triggers:
  - edit YouTube video automatically
  - add subtitles to video
  - add background music to video
  - remove silence from video
  - auto jump-cut video
  - download YouTube video
  - transcribe video to subtitles
  - burn subtitles into video
  - mix audio tracks in video
  - batch process video files
  - trim and cut video with ffmpeg
  - merge multiple video clips
  - convert video format
  - create video editing pipeline
  - MCP video editing tools
  - AI video subtitle generation
  - 自動影片剪輯
  - 加入字幕到影片
  - 加入背景音樂
  - 移除影片靜音段落
  - 自動跳剪
  - 下載 YouTube 影片
  - 語音轉字幕
  - 批次處理影片
platforms:
  - claude-code
  - codex
  - cursor
  - opencode
  - windsurf
---

# YouTube Video Editor Professional Skill

> 一套完整的 YouTube 影片自動化編輯專業體系：從 FFmpeg 核心操作到 AI 驅動的字幕生成，
> 從自動靜音偵測跳剪到背景音樂混合，從 YouTube 下載到 MCP 工具整合。
> 讓 AI Agent 具備專業影片編輯工程師的深度判斷力。

---

## 1. When To Use This Skill

### Must Use（強制啟用）

- 需要對影片進行自動化剪輯（trim / cut / merge / crop）
- 需要自動生成字幕並燒錄進影片（Whisper + FFmpeg）
- 需要為影片加入背景音樂或混合多軌音訊
- 需要自動移除影片中的靜音段落（silence detection）
- 需要從 YouTube 下載影片或音訊
- 需要批次處理大量影片檔案
- 需要透過 MCP 工具進行 AI 驅動的影片編輯
- 建立從下載到出版的完整自動化產線

### Recommended（建議啟用）

- 為影片套用濾鏡效果（模糊、銳化、色彩調整）
- 影片格式轉換與壓縮
- 從影片中擷取音訊
- 為影片加入浮水印或文字疊加
- 分割影片為多個片段
- 調整影片速度（加速 / 慢動作）

### Skip（不需啟用）

- 純音訊處理（應使用 audio-processing 專用技能）
- 純 AI 影片生成（應使用 video generation 技能）

### Built-in CapCut-like CLI（內建類 CapCut 命令列工具）

本技能內建 `capcut.ps1` CLI，提供類似 CapCut 的直覺式命令列操作，底層完全使用 FFmpeg：
- `capcut trim` / `capcut split` / `capcut merge`
- `capcut text` / `capcut subtitle` / `capcut audio`
- `capcut speed` / `capcut export`
- 無需 GUI，腳本化自動產線

---

## 2. Core Philosophy

### 2.1 FFmpeg 是核心引擎

FFmpeg 是所有影片操作的核心。本技能的所有工作流程都建立在 FFmpeg 的基礎上。
理解 FFmpeg 的 filter graph 模型是進階操作的關鍵：

```
Input → Decode → Filters → Encode → Output
                   │
            [filter_complex]
           ┌────────┴────────┐
       裁剪/縮放          字幕疊加
       濾鏡鏈             音訊混合
```

### 2.2 雙語字幕策略（預設 zh-TW + English）

本技能預設採用 **繁體中文為主、英文為輔** 的雙語字幕策略：

- **預設語言**：繁體中文（zh-TW）為主體，英文（en）為次要
- **字體大小**：中文字幕採用較大字級（如 24px），英文採用較小字級（如 18px）
- **上下行配置**：中文顯示於上方（或第一行），英文顯示於下方（或第二行）
- **實現方式**：使用 ASS 格式定義兩種文字樣式，或透過 Python 腳本合併雙語 SRT

### 2.3 字幕生成的兩階段策略

字幕處理分為兩階段：
1. **生成階段**：使用 Whisper 模型將語音轉為文字，輸出 SRT/ASS 格式（預設語言 `zh`）
2. **燒錄階段**：使用 FFmpeg `subtitles` / `ass` filter 將字幕嵌入影片像素，採雙語 ASS 樣式

FFmpeg 8.0+ 支援原生 Whisper filter，可在單一命令中完成兩階段操作。

### 2.4 無損 vs 有損操作

| 操作類型 | 命令標誌 | 品質影響 | 速度 |
|---------|---------|---------|------|
| 直接複製 | `-c:v copy -c:a copy` | 無損 | 最快 |
| 僅重新編碼音訊 | `-c:v copy -c:a aac` | 影片無損 | 快 |
| 完整重新編碼 | `-c:v libx264 -crf 23` | 有損（可調） | 慢 |
| GPU 加速編碼 | `-c:v h264_nvenc` | 有損（較低壓縮率） | 快 |

### 2.5 自動化優先

本技能優先使用 CLI 工具和腳本實現自動化。所有操作都設計為可批次執行、
可重現、可整合到 CI/CD 管線中。

### 2.6 MCP 工具整合

mcp-video 提供 80+ 結構化影片編輯工具，讓 AI Agent 能透過自然語言操作影片。
本技能涵蓋 mcp-video 的安裝、配置與使用指南。

---

## 3. Ecosystem Matrix

| 類別 | 工具 | 用途 | 平台 |
|------|------|------|------|
| **核心引擎** | FFmpeg | 影片/音訊編解碼、濾鏡、串流操作 | Windows/macOS/Linux |
| **字幕生成** | OpenAI Whisper | AI 語音轉文字 | Python (pip) |
| **字幕生成** | whisper.cpp | 高效能 C++ 語音辨識 | Windows/macOS/Linux |
| **字幕生成** | faster-whisper | 4x 加速 Whisper 推論 | Python (pip) |
| **自動剪輯** | auto-editor | 自動靜音偵測與剪輯 | Windows/macOS/Linux |
| **自動跳剪** | jumpcutter | Python 自動跳剪 | Python (pip) |
| **影片下載** | yt-dlp | YouTube 及 1000+ 網站下載 | Windows/macOS/Linux |
| **MCP 工具** | mcp-video | 80+ 結構化影片編輯 MCP 工具 | Python 3.11+ |
| **音訊處理** | FFmpeg amix | 多軌音訊混合 | 內建於 FFmpeg |
| **格式轉換** | FFmpeg | 支援所有主流格式 | 內建於 FFmpeg |
| **機器翻譯** | HuggingFace MarianMT | 本地離線 EN→zh-CN 翻譯 | Python (transformers) |
| **繁簡轉換** | OpenCC | zh-CN ↔ zh-TW 高精度轉換 | Python (pip) |
| **雙語整合** | generate_bilingual_ass.py | 合併中英文 SRT 為雙語 ASS（動態字級縮放） | Python 3.8+ |

---

## 4. Architecture Overview

```
┌─────────────────────────────────────────────────────────┐
│                    Input Sources                         │
│  YouTube (yt-dlp) │ Local Files │ Screen Recording      │
└────────────────────────┬────────────────────────────────┘
                         ▼
┌─────────────────────────────────────────────────────────┐
│                  Pre-processing                          │
│  Trim / Crop / Resize / Speed / Format Convert          │
│  └─ FFmpeg filter graphs, stream copy or re-encode      │
└────────────────────────┬────────────────────────────────┘
                         ▼
┌─────────────────────────────────────────────────────────┐
│              Auto Editing (Optional)                     │
│  auto-editor: silence detection → jump cuts              │
│  jumpcutter: Python-based silence/voice detection        │
└────────────────────────┬────────────────────────────────┘
                         ▼
┌─────────────────────────────────────────────────────────┐
│              Subtitle Generation                         │
│  Whisper(zh) → audio extraction → transcription → SRT   │
│  Whisper(translate) → English SRT                       │
│  Merge → bilingual SRT (zh-TW main + EN secondary)      │
│  FFmpeg 8.0+: native whisper filter for single-step     │
└────────────────────────┬────────────────────────────────┘
                         ▼
┌─────────────────────────────────────────────────────────┐
│              Narration Generation (Optional)              │
│  narrate.py: subtitles → narration script per segment    │
│  Edge-TTS: TTS in zh-TW / en / ja / ko...               │
│  --mode intro: stage-by-stage guide                     │
│  --mode full/summary: read-aloud or short summary       │
└────────────────────────┬────────────────────────────────┘
                         ▼
┌─────────────────────────────────────────────────────────┐
│              Audio Mixing                                │
│  amix: mix original audio + BGM                         │
│  sidechaincompress: auto-duck when narration plays      │
│  acrossfade: smooth transitions between segments        │
│  volume: adjust individual track levels                 │
└────────────────────────┬────────────────────────────────┘
                         ▼
┌─────────────────────────────────────────────────────────┐
│              CapCut-like CLI (capcut.ps1)                │
│  trim / split / merge / text / audio / speed / subtitle │
│  All operations fall back to pure FFmpeg                │
└────────────────────────┬────────────────────────────────┘
                         ▼
┌─────────────────────────────────────────────────────────┐
│              Output & Publishing                        │
│  subtitle burn: bilingual ASS / SRT                     │
│  thumbnail.py: YouTube thumbnail with large bold text   │
│  capcut export: encode final output                     │
│  ffmpeg: direct encode                                  │
└─────────────────────────────────────────────────────────┘
┌─────────────────────────────────────────────────────────┐
│              Subtitle Burning                            │
│  subtitles filter: burn SRT/ASS into video frames       │
│  force_style: customize font, color, position           │
│  -SubBg none:   transparent, outline+shadow             │
│  -SubBg black:  black box behind text (default)         │
└────────────────────────┬────────────────────────────────┘
                         ▼
┌─────────────────────────────────────────────────────────┐
│                  Output                                  │
│  MP4 / WebM / MKV / Custom format                       │
│  Single file or batch output                            │
└─────────────────────────────────────────────────────────┘
```

---

## 5. Quick Reference: Common FFmpeg Commands

### Video Trimming
```powershell
ffmpeg -i input.mp4 -ss 00:01:30 -t 00:00:30 -c:v copy -c:a copy output.mp4
```

### Burn Bilingual Subtitles with ASS (zh-TW + EN, default: outline+shadow)
```powershell
# 使用 ASS 雙語字幕（預設不透明背景 BorderStyle=1：外框+陰影）
# 中文 Noto Sans TC FontSize=22，英文 Arial FontSize=16（1080p 基準，動態縮放）
# 自動偵測影片高度計算字級（—scale 或 —video-height）
ffmpeg -i input.mp4 -vf "ass=bilingual.ass" -c:v libx264 -crf 23 -c:a aac output.mp4

# 黑底模式（BorderStyle=4）— 遮蓋原始影片字幕
python scripts/generate_bilingual_ass.py zh.srt en.srt bilingual.ass --background black --video-height 720
ffmpeg -i input.mp4 -vf "ass=bilingual.ass" -c:v libx264 -crf 23 -c:a aac output.mp4
```

### Generate Bilingual SRT (zh-TW + EN merged)
```powershell
# Whisper 中文轉錄 + 英文翻譯 → 合併雙語 SRT → 燒錄
whisper audio.wav --language zh --task transcribe --output_format srt
whisper audio.wav --language zh --task translate --output_format srt
python scripts/merge_bilingual_srt.py audio.zh.srt audio.en.srt bilingual.srt
ffmpeg -i input.mp4 -vf "subtitles=bilingual.srt:force_style='FontName=Noto Sans TC,FontSize=22,PrimaryColour=&H00FFFFFF,OutlineColour=&H00000000,Outline=2,Shadow=1,MarginV=50,BorderStyle=1'"
       -c:v libx264 -crf 23 -c:a aac output.mp4
```

### Add Background Music (amix)
```powershell
ffmpeg -i input.mp4 -i bgm.mp3 -filter_complex "[0:a][1:a]amix=inputs=2:duration=shortest:dropout_transition=2[aout]"
       -map 0:v:0 -map "[aout]" -c:v copy -c:a aac -b:a 192k output.mp4
```

### Auto-Editor Silence Removal
```powershell
auto-editor input.mp4 --edit audio:threshold:-20dB --output output.mp4
```

### Generate Video Narration from Subtitles (TTS Voiceover)
```powershell
# 從字幕產生階段性旁白（繁體中文，intro 模式）
python scripts/narrate.py --subs bilingual.srt --lang zh-TW --mode intro --output narration.wav

# 英文旁白（用於國際化）
python scripts/narrate.py --subs bilingual.srt --lang en --voice en-US-AriaNeural --output narration_en.wav

# 自訂旁白稿
python scripts/narrate.py --script narration_script.txt --lang zh-TW --output narration.wav

# 旁白 + 對齊時間軸的字幕輸出（旁白說什麼，字幕就顯示什麼）
python scripts/narrate.py --subs bilingual.srt --lang zh-TW --mode intro --output narration.wav --output-subs narration.srt

# 混音：旁白 + 原始音訊（auto-ducking）
ffmpeg -i input.mp4 -i narration.wav `
    -filter_complex "[1:a][0:a]sidechaincompress=level_in=1:threshold=0.015:ratio=10:attack=100:release=500[ducked];[ducked][1:a]amix=inputs=2:duration=first[aout]" `
    -map 0:v -map "[aout]" -c:v copy -c:a aac output.mp4
```

### Generate Bilingual Subtitles with Whisper (zh-TW + EN)
```powershell
# Step 1: Audio extraction
ffmpeg -i input.mp4 -vn -acodec pcm_s16le -ar 16000 -ac 1 audio.wav
# Step 2: Transcribe Chinese (zh)
whisper audio.wav --model small --language zh --task transcribe --output_format srt
# Step 3: Translate to English
whisper audio.wav --model small --language zh --task translate --output_format srt
# Step 4: Merge bilingual SRT (Chinese main, English sub)
python scripts/merge_bilingual_srt.py audio.zh.srt audio.en.srt bilingual.srt
# Step 5: Burn bilingual subtitles (Chinese larger, English smaller via ASS)
ffmpeg -i input.mp4 -vf "subtitles=bilingual.srt" -c:v libx264 -crf 23 -c:a copy output.mp4
```

### Full Bilingual Pipeline: English Audio → zh-TW + EN Subtitles

> ⚠️ **v1.2 起 deprecated**：generate_bilingual_from_en.py 不再維護。
> 改用兩階段 Whisper 管線（更簡單、更準確）：

```powershell
# Step 1: 中文轉錄
whisper audio.wav --language zh --task transcribe --output_format srt -o output/
# Step 2: 英文翻譯（保留中文，另產生英文 SRT）
whisper audio.wav --language zh --task translate --output_format srt -o output/
# Step 3: 合併為雙語 ASS（自動偵測影片高度動態縮放字級）
python scripts/generate_bilingual_ass.py output/audio.zh.srt output/audio.en.srt bilingual.ass --background none --video-height (ffprobe -v error -select_streams v:0 -show_entries stream=height -of default=noprint_wrappers=1:nokey=1 input.mp4)
# Step 4: 燒錄雙語字幕（Noto Sans TC 開源字型，動態字級）
ffmpeg -i input.mp4 -vf "ass=bilingual.ass" -c:v libx264 -crf 23 -c:a aac output.mp4
```

### YouTube Download with yt-dlp
```powershell
yt-dlp -f "bestvideo+bestaudio" --merge-output-format mp4 "URL"
```

### Generate YouTube Thumbnail (eye-catching large text overlay)
```powershell
# 從圖片產生縮圖（1280×720，大字發光標題）
python scripts/thumbnail.py --bg background.jpg --title "重磅消息" --subtitle "Breaking News" --output thumb.jpg

# 從影片擷取畫面做背景
python scripts/thumbnail.py --video input.mp4 --time 10 --title "超強教學" --title-size 120 --glow "#FF4400" --output thumb.jpg
```

### CapCut-like CLI (FFmpeg backend)
```powershell
# 剪輯片段
.\scripts\capcut.ps1 trim input.mp4 -start 00:30 -end 01:30 -o clip.mp4

# 分割影片
.\scripts\capcut.ps1 split input.mp4 -at 00:45

# 合併多段
.\scripts\capcut.ps1 merge "part1.mp4,part2.mp4" -o combined.mp4

# 加入文字標題
.\scripts\capcut.ps1 text input.mp4 -t "超強解說" -o titled.mp4

# 加入背景音樂
.\scripts\capcut.ps1 audio input.mp4 -bgm bgm.mp3 -o with_bgm.mp4

# 調整速度
.\scripts\capcut.ps1 speed input.mp4 -rate 2.0 -o fast.mp4

# 燒錄字幕
.\scripts\capcut.ps1 subtitle input.mp4 -srt subtitle.srt -o subbed.mp4

# 顯示影片資訊
.\scripts\capcut.ps1 info input.mp4
```

---

## 6. Quality Gates

### Pre-flight Checks
- [ ] FFmpeg 已安裝並在 PATH 中 (`ffmpeg -version`)
- [ ] 輸入檔案存在且可讀取
- [ ] 輸出目錄有足夠的磁碟空間
- [ ] 字幕檔案格式正確（SRT 使用 UTF-8 編碼）
- [ ] BGM 檔案格式受支援

### Post-flight Verification
- [ ] 輸出檔案存在且大小合理
- [ ] 影片長度與預期一致
- [ ] 雙語字幕顯示正確（中文主體在上、英文在下、時間軸對齊）
- [ ] 中文字級較大、英文字級較小（ASS 雙樣式檢查）
- [ ] 音訊混合比例恰當（BGM 不蓋過人聲）
- [ ] 自動剪輯未移除重要內容

### Output Quality Metrics
| 指標 | 目標值 | 檢查方式 |
|------|--------|---------|
| 輸出檔案可播放 | 是 | `ffprobe output.mp4` |
| 影音同步 | ±1 影格 | 視覺檢查 |
| 字幕時間準確度 | ±0.5s | 抽查 3 個時間點 |
| 雙語字幕對齊 | 中文/英文時間一致 | 檢查兩條 SRT 時間戳差異 < 0.3s |
| 字型大小比例 | 中文 > 英文 4~6px | 視覺檢查 ASS 樣式定義 |
| 字幕背景模式 | 黑底僅包覆文字，非全螢幕寬 | 檢查 BorderStyle=4 的渲染範圍 |
| 無黑底模式 | 背景完全透明，不遮蓋畫面 | 檢查 BorderStyle=1 + Outline/Shadow |
| 旁白時間同步 | 旁白與對應字幕段落同時出現 | 聽覺檢查 ±0.5s |
| Ducking 效果 | 旁白播放時原始音訊降至 ~30% | 波形檢查旁白區間的音量降低 |
| BGM 音量比例 | 人聲 -6dB ~ -3dB | 聽覺 + 波形檢查 |

---

## 7. Violation Rules

### Never（禁止）
- ❌ 不要使用未驗證的字幕檔案（可能包含亂碼或時間軸偏移）
- ❌ 不要在未備份原始影片的情況下直接覆蓋輸出
- ❌ 不要對串流使用 `-c copy` 時又疊加需要重新編碼的濾鏡
- ❌ 不要在未確認版權的情況下使用受版權保護的 BGM
- ❌ 不要使用 `ffmpeg` 的 `-y` 旗標而意外覆蓋重要檔案

### Warn（警告）
- ⚠️ GPU 加速編碼（NVENC/AMF）的壓縮率低於軟體編碼
- ⚠️ Whisper 大模型需要大量 VRAM（large-v3 約需 10GB）
- ⚠️ 批次處理時注意磁碟空間和 CPU/GPU 溫度
- ⚠️ 自動剪輯可能誤刪有意的暫停/留白
- ⚠️ SRT 字幕合併時 FFmpeg 可能無聲失敗

### Always（務必）
- ✅ 大量操作前先用單一檔案測試管線
- ✅ 為輸出檔案使用明確的路徑和檔名
- ✅ 記錄使用的 FFmpeg 命令以便重現
- ✅ 字幕生成後抽查正確性
- ✅ 使用新版 FFmpeg（8.0+）以獲得 Whisper 原生支援

---

## 8. Related Skills

- **python-llm-professional**: Whisper/faster-whisper 的 Python 生態整合
- **windows-terminal-professional**: PowerShell/WSL 環境下執行 FFmpeg
- **rlm**: 處理大型影片日誌與分析報告

---

## 9. References

- [FFmpeg Official Documentation](https://ffmpeg.org/documentation.html)
- [FFmpeg Filters Documentation](https://ffmpeg.org/ffmpeg-filters.html)
- [OpenAI Whisper](https://github.com/openai/whisper)
- [Whisper.cpp](https://github.com/ggml-org/whisper.cpp)
- [faster-whisper](https://github.com/SYSTRAN/faster-whisper)
- [Auto-Editor](https://github.com/WyattBlue/auto-editor)
- [yt-dlp](https://github.com/yt-dlp/yt-dlp)
- [mcp-video](https://github.com/KyaniteLabs/mcp-video)
- [FFmpeg 8.0 Whisper Filter](https://ffmpeg.org/ffmpeg-filters.html#whisper)
- [FFmpeg Subtitles HowTo](https://trac.ffmpeg.org/wiki/HowToBurnSubtitlesIntoVideo)
- [Helsinki-NLP/opus-mt-en-zh (MarianMT)](https://huggingface.co/Helsinki-NLP/opus-mt-en-zh)
- [OpenCC (繁簡轉換)](https://github.com/BYVoid/OpenCC)
- [faster-whisper](https://github.com/SYSTRAN/faster-whisper)
