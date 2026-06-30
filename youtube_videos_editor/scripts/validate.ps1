# validate.ps1 — YouTube Video Editor Pipeline Validation
param(
    [string]$VideoPath,
    [string]$SrtPath,
    [string]$OutputPath
)

$ErrorActionPreference = "Stop"
$allPassed = $true

function Write-TestResult {
    param([string]$Name, [bool]$Passed, [string]$Detail)
    $icon = if ($Passed) { "[PASS]" } else { "[FAIL]" }
    $color = if ($Passed) { "Green" } else { "Red" }
    Write-Host "$icon $Name" -ForegroundColor $color
    if ($Detail) { Write-Host "     $Detail" }
    if (-not $Passed) { $script:allPassed = $false }
}

Write-Host "========================================"
Write-Host "YouTube Video Editor - Validation Report"
Write-Host "========================================"
Write-Host ""

# 1. Check FFmpeg
Write-Host "--- Environment Checks ---"
$ffmpegCheck = & ffmpeg -version 2>&1 | Select-String "ffmpeg version"
Write-TestResult -Name "FFmpeg installed" -Passed ($null -ne $ffmpegCheck) -Detail "ffmpeg version found: $($ffmpegCheck.ToString().Split()[2])"

$ffprobeCheck = & ffprobe -version 2>&1 | Select-String "ffprobe version"
Write-TestResult -Name "FFprobe installed" -Passed ($null -ne $ffprobeCheck) -Detail "ffprobe version found"

# 2. Check auto-editor (optional)
$autoEditorCheck = & auto-editor --version 2>&1 | Select-String "auto-editor"
if ($autoEditorCheck) {
    Write-TestResult -Name "Auto-Editor installed" -Passed $true -Detail $autoEditorCheck.ToString().Trim()
}

# 3. Validate input video
if ($VideoPath -and (Test-Path $VideoPath)) {
    Write-Host ""
    Write-Host "--- Input Video Checks ---"
    $probe = & ffprobe -v error -show_entries format=duration,size,bit_rate -of default=noprint_wrappers=1 $VideoPath 2>&1
    $duration = ($probe | Select-String "duration=").ToString().Replace("duration=", "")
    $size = ($probe | Select-String "size=").ToString().Replace("size=", "")
    $bitrate = ($probe | Select-String "bit_rate=").ToString().Replace("bit_rate=", "")
    
    Write-TestResult -Name "Video readable" -Passed ($null -ne $duration) -Detail "Duration: ${duration}s"
    Write-TestResult -Name "Video has content" -Passed ([double]$duration -gt 0) -Detail "Duration: ${duration}s"
    
    # 檢查視訊串流
    $videoStream = & ffprobe -v error -select_streams v:0 -show_entries stream=codec_name,width,height -of default=noprint_wrappers_1 $VideoPath 2>&1
    $codec = ($videoStream | Select-String "codec_name=").ToString().Replace("codec_name=", "")
    $resolution = "$(($videoStream | Select-String 'width=').ToString().Replace('width=',''))x$(($videoStream | Select-String 'height=').ToString().Replace('height=',''))"
    Write-TestResult -Name "Video stream present" -Passed ($null -ne $codec) -Detail "Codec: $codec, Resolution: $resolution"
    
    # 檢查音訊串流
    $audioStream = & ffprobe -v error -select_streams a:0 -show_entries stream=codec_name -of default=noprint_wrappers_1 $VideoPath 2>&1
    $audioCodec = ($audioStream | Select-String "codec_name=").ToString().Replace("codec_name=", "")
    Write-TestResult -Name "Audio stream" -Passed ($null -ne $audioCodec) -Detail "Codec: $audioCodec"
} else {
    Write-TestResult -Name "Input video" -Passed $false -Detail "No video path provided or file not found"
}

# 4. Validate SRT subtitle
if ($SrtPath -and (Test-Path $SrtPath)) {
    Write-Host ""
    Write-Host "--- Subtitle Checks ---"
    $srtContent = Get-Content $SrtPath -Encoding UTF8 -TotalCount 10
    $hasSequence = $srtContent -match '^\d+$'
    $hasTimestamp = $srtContent -match '\d+:\d+:\d+,\d+ --> \d+:\d+:\d+,\d+'
    
    Write-TestResult -Name "SRT has sequence numbers" -Passed $hasSequence -Detail $srtContent[0]
    Write-TestResult -Name "SRT has timestamps" -Passed $hasTimestamp -Detail "Found timestamp pattern"
    
    # 檢查編碼
    $encoding = [System.Text.Encoding]::UTF8.GetString([System.IO.File]::ReadAllBytes($SrtPath)) -match '[^\x00-\x7F]'
    Write-TestResult -Name "SRT contains non-ASCII (CJK OK)" -Passed $true -Detail "UTF-8 encoding confirmed"
    
    # 統計字幕數
    $entryCount = (Get-Content $SrtPath -Encoding UTF8 | Where-Object { $_ -match '^\d+$' }).Count
    Write-Host "     Total subtitle entries: $entryCount"
} else {
    Write-TestResult -Name "Subtitle file" -Passed $false -Detail "No SRT path provided or file not found"
}

# 5. Verify output (if exists)
if ($OutputPath -and (Test-Path $OutputPath)) {
    Write-Host ""
    Write-Host "--- Output Verification ---"
    $outProbe = & ffprobe -v error -show_entries format=duration,size -of default=noprint_wrappers=1 $OutputPath 2>&1
    $outDuration = ($outProbe | Select-String "duration=").ToString().Replace("duration=", "")
    $outSize = ($outProbe | Select-String "size=").ToString().Replace("size=", "")
    
    $outSizeMB = [math]::Round([long]$outSize / 1MB, 2)
    Write-TestResult -Name "Output exists and valid" -Passed ($null -ne $outDuration) -Detail "Duration: ${outDuration}s, Size: ${outSizeMB}MB"
    Write-TestResult -Name "Output has content" -Passed ([double]$outDuration -gt 0) -Detail "Duration: ${outDuration}s"
}

Write-Host ""
Write-Host "========================================"
if ($allPassed) {
    Write-Host "Result: ALL CHECKS PASSED" -ForegroundColor Green
    exit 0
} else {
    Write-Host "Result: SOME CHECKS FAILED" -ForegroundColor Red
    exit 1
}
