# Agent Instructions — Video Editing Suite

## 專案結構

```
D:\video-editing\
│
├── youtube_videos_editor\    ← 全流程影片編輯技能
│   ├── SKILL.md              ─ 完整影片產線（Whisper、雙語字幕、旁白、縮圖）
│   ├── scripts/              ─ narrate.py, generate_bilingual_ass.py, thumbnail.py
│   ├── ffmpeg-core/          ─ FFmpeg 操作指南
│   ├── ai-subtitles/         ─ AI 字幕 / 旁白
│   ├── auto-editing/         ─ 自動剪輯（silence removal）
│   ├── youtube-download/     ─ YouTube 下載
│   ├── mcp-tools/            ─ MCP 工具
│   └── workflows/            ─ 完整產線、批次處理
│
└── capcut-videos-editor\     ← 類 CapCut 命令列編輯技能
    ├── SKILL.md              ─ 8 個指令（trim/split/merge/text/audio/speed/subtitle/export/info）
    ├── scripts/
    │   └── capcut.ps1        ─ 主 CLI（FFmpeg 引擎）
    └── workflows/
        └── capcut-cli.md     ─ 文件
```

## 分工

| 子專案 | 職責 | 適用場景 |
|--------|------|---------|
| `youtube_videos_editor` | 完整影片產線：下載→AI字幕→雙語→旁白→BGM→縮圖 | YouTube 頻道經營、教學影片製作、大量批次處理 |
| `capcut-videos-editor` | 快速 CLI 剪輯：trim/split/merge/text/audio/speed/subtitle | 快速裁剪、合併、加文字、加音樂、無需 AI |

## 使用原則

- **youtube_videos_editor** 是主要技能，涵蓋 AI 與自動化
- **capcut-videos-editor** 是輕量 CLI 介面，80% 常見操作一鍵完成
- 兩個技能可獨立使用，也可組合：
  ```
  # capcut 快速裁剪 → youtube 完整後製
  .\capcut.ps1 trim raw.mp4 -start 00:30 -end 10:00 -o trimmed.mp4
  # 然後用 youtube 流程處理
  ```

## File-Scoped Commands

### youtube_videos_editor
| Task | Command |
|------|---------|
| 驗證字幕腳本 | `python scripts/merge_bilingual_srt.py --help` |
| 產生雙語 ASS | `python scripts/generate_bilingual_ass.py --help` |
| 產生旁白 | `python scripts/narrate.py --help` |
| 產生縮圖 | `python scripts/thumbnail.py --help` |

### capcut-videos-editor
| Task | Command |
|------|---------|
| CLI 說明 | `.\scripts\capcut.ps1 help` |
| 剪輯 | `.\scripts\capcut.ps1 trim input.mp4 -start 00:30 -end 01:30 -o out.mp4` |
| 合併 | `.\scripts\capcut.ps1 merge "a.mp4,b.mp4" -o out.mp4` |
| 資訊 | `.\scripts\capcut.ps1 info input.mp4` |
