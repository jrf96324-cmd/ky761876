# 安裝「工程進度管理」為 App：在桌面與開始功能表建立捷徑（Edge App 視窗，獨立圖示與工作列按鈕）
# 參數：-Startup 開機自動開啟行事曆便利貼；-Uninstall 移除捷徑
param([switch]$Startup, [switch]$Uninstall)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$html = Join-Path $root 'index.html'
if (-not (Test-Path -LiteralPath $html)) { Write-Host "找不到 $html，請保持資料夾結構（windows 資料夾需在 index.html 旁）。"; exit 1 }

$desktop  = [Environment]::GetFolderPath('Desktop')
$programs = Join-Path ([Environment]::GetFolderPath('Programs')) '工程進度管理'
$startDir  = [Environment]::GetFolderPath('Startup')
$mainName = '工程進度管理.lnk'; $noteName = '工程行事曆便利貼.lnk'

if ($Uninstall) {
  foreach ($p in @((Join-Path $desktop $mainName), (Join-Path $desktop $noteName), (Join-Path $startDir $noteName))) {
    if (Test-Path -LiteralPath $p) { Remove-Item -LiteralPath $p -Force }
  }
  if (Test-Path -LiteralPath $programs) { Remove-Item -LiteralPath $programs -Recurse -Force }
  Write-Host '已移除捷徑（資料仍保留在 Edge 瀏覽器中）。'
  exit 0
}

# 找 Microsoft Edge
$edge = $null
foreach ($k in 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\msedge.exe','HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\msedge.exe') {
  try { $v = (Get-ItemProperty -Path $k -ErrorAction Stop).'(default)'; if ($v -and (Test-Path -LiteralPath $v)) { $edge = $v; break } } catch {}
}
if (-not $edge) {
  foreach ($p in @("${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe", "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe", "$env:LOCALAPPDATA\Microsoft\Edge\Application\msedge.exe")) {
    if (Test-Path -LiteralPath $p) { $edge = $p; break }
  }
}
if (-not $edge) { Write-Host '找不到 Microsoft Edge，請先安裝 Edge。'; exit 1 }

$url = ([Uri]$html).AbsoluteUri
Add-Type -AssemblyName System.Windows.Forms
$a = [System.Windows.Forms.Screen]::PrimaryScreen.WorkingArea
$w = [int]($a.Width * 0.48); $h = [int]($a.Height * 0.62)
$x = [int]($a.X + ($a.Width - $w) / 2); $y = [int]($a.Y + ($a.Height - $h) / 2)

$appIco  = Join-Path $root 'icons\app.ico'
$noteIco = Join-Path $root 'icons\note.ico'
$mainArgs = "--app=`"$url`" --start-maximized"
$noteArgs = "--app=`"$url`?note`" --window-size=$w,$h --window-position=$x,$y"

$ws = New-Object -ComObject WScript.Shell
function New-Lnk([string]$path, [string]$arguments, [string]$icon, [string]$desc) {
  $s = $ws.CreateShortcut($path)
  $s.TargetPath = $edge; $s.Arguments = $arguments; $s.WorkingDirectory = $root
  if (Test-Path -LiteralPath $icon) { $s.IconLocation = "$icon,0" }
  $s.Description = $desc; $s.Save()
}
New-Item -ItemType Directory -Force -Path $programs | Out-Null
foreach ($dir in @($desktop, $programs)) {
  New-Lnk (Join-Path $dir $mainName) $mainArgs $appIco '工程進度、問題、每日負荷管理'
  New-Lnk (Join-Path $dir $noteName) $noteArgs $noteIco '螢幕中間的行事曆便利貼'
}
if ($Startup) {
  New-Lnk (Join-Path $startDir $noteName) $noteArgs $noteIco '開機自動開啟行事曆便利貼'
  Write-Host '已設定：開機自動開啟「工程行事曆便利貼」。'
}
Write-Host ''
Write-Host '安裝完成：'
Write-Host "  桌面 / 開始功能表 → 工程進度管理、工程行事曆便利貼"
Write-Host '  想固定到工作列：開啟 App 後，在工作列圖示按右鍵 →「釘選到工作列」。'
