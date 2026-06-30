# check-dependencies.ps1 — YouTube Video Editor Dependency Check

$ErrorActionPreference = "Continue"

Write-Host "========================================"
Write-Host "YouTube Video Editor - Dependency Check"
Write-Host "========================================"
Write-Host ""

$deps = @(
    @{Name="FFmpeg"; Command="ffmpeg -version"; Check={$args[0] -match "ffmpeg version"}},
    @{Name="FFprobe"; Command="ffprobe -version"; Check={$args[0] -match "ffprobe version"}},
    @{Name="Auto-Editor (optional)"; Command="auto-editor --version"; Optional=$true; Check={$args[0] -match "auto-editor"}},
    @{Name="yt-dlp (optional)"; Command="yt-dlp --version"; Optional=$true; Check={$args[0] -match "^\d+"}},
    @{Name="Whisper/Python (optional)"; Command="whisper --version 2>&1"; Optional=$true; Check={$args[0] -match "whisper"}},
    @{Name="Python 3.10+ (optional)"; Command="python --version"; Optional=$true; Check={$args[0] -match "Python 3\.1[0-9]"}}
)

$allPassed = $true
$missingOptional = @()

foreach ($dep in $deps) {
    $isOptional = $dep.Optional -eq $true
    try {
        $output = & cmd /c "$($dep.Command)" 2>&1
        $outputStr = $output -join " "
        $checkResult = & $dep.Check $outputStr
        if ($checkResult) {
            Write-Host "[  OK  ] $($dep.Name)" -ForegroundColor Green
            $versionLine = ($outputStr -split "`n")[0].Trim()
            if ($versionLine.Length -gt 100) { $versionLine = $versionLine.Substring(0,100) }
            Write-Host "         $versionLine"
        } else {
            Write-Host "[FAILED] $($dep.Name) - version check mismatch" -ForegroundColor Red
            Write-Host "         Output: $($outputStr.Substring(0, [Math]::Min(100, $outputStr.Length)))"
            if (-not $isOptional) { $allPassed = $false }
            else { $missingOptional += $dep.Name }
        }
    } catch {
        if ($isOptional) {
            Write-Host "[ SKIP ] $($dep.Name) - not installed" -ForegroundColor Yellow
            $missingOptional += $dep.Name
        } else {
            Write-Host "[FAILED] $($dep.Name) - $_" -ForegroundColor Red
            $allPassed = $false
        }
    }
    Write-Host ""
}

Write-Host "========================================"
if ($allPassed) {
    Write-Host "Essential dependencies: ALL OK" -ForegroundColor Green
} else {
    Write-Host "Essential dependencies: SOME MISSING" -ForegroundColor Red
    Write-Host "Install FFmpeg from: https://ffmpeg.org/download.html" -ForegroundColor Cyan
}

if ($missingOptional.Count -gt 0) {
    Write-Host ""
    Write-Host "Optional tools not found:" -ForegroundColor Yellow
    foreach ($tool in $missingOptional) {
        Write-Host "  - $tool" -ForegroundColor Yellow
    }
    Write-Host "Run 'winget install yt-dlp' for yt-dlp" -ForegroundColor Cyan
    Write-Host "Run 'pip install auto-editor' for auto-editor" -ForegroundColor Cyan
    Write-Host "Run 'pip install openai-whisper' for Whisper" -ForegroundColor Cyan
}

Write-Host ""
Write-Host "To install all dependencies (requires admin):" -ForegroundColor Cyan
Write-Host "  winget install FFmpeg" -ForegroundColor Cyan
Write-Host "  winget install yt-dlp" -ForegroundColor Cyan
Write-Host "  pip install auto-editor openai-whisper" -ForegroundColor Cyan

if ($allPassed) { exit 0 } else { exit 1 }
