# 工程看板桌布：把最新的「工程看板桌布*.png」（便利貼，透明背景）疊到你原本的桌布上
# 用法：powershell -ExecutionPolicy Bypass -File set-wallpaper.ps1 [-Source 下載資料夾] [-Base 原桌布圖檔] [-Restore]
param(
  [string]$Source = (Join-Path $env:USERPROFILE 'Downloads'),
  [string]$Base = '',
  [switch]$Restore
)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

$destDir = Join-Path $env:USERPROFILE 'Pictures\工程看板'
New-Item -ItemType Directory -Force -Path $destDir | Out-Null
$desk = 'HKCU:\Control Panel\Desktop'

if (-not ('EngBoardWP' -as [type])) {
  Add-Type -TypeDefinition @"
using System.Runtime.InteropServices;
public class EngBoardWP {
  [DllImport("user32.dll", CharSet = CharSet.Unicode, SetLastError = true)]
  public static extern int SystemParametersInfo(int uAction, int uParam, string lpvParam, int fuWinIni);
}
"@
}
function Set-Wall([string]$path, [string]$style) {
  Set-ItemProperty $desk -Name WallpaperStyle -Value $style
  Set-ItemProperty $desk -Name TileWallpaper -Value '0'
  [void][EngBoardWP]::SystemParametersInfo(20, 0, $path, 3)
}

# ---- 記住「原本的桌布」(只要目前桌布不是本工具產生的，就更新為新的原桌布) ----
$baseInfo = Join-Path $destDir 'base.txt'
$cur = (Get-ItemProperty $desk).Wallpaper
if ($Base) {
  $ext = [IO.Path]::GetExtension($Base); $bf = Join-Path $destDir ('base' + $ext)
  Copy-Item -LiteralPath $Base -Destination $bf -Force
  Set-Content -LiteralPath $baseInfo -Value $bf -Encoding UTF8
} elseif ($cur -and (Test-Path -LiteralPath $cur) -and -not $cur.StartsWith($destDir, 'OrdinalIgnoreCase')) {
  $ext = [IO.Path]::GetExtension($cur); if (-not $ext) { $ext = '.jpg' }
  $bf = Join-Path $destDir ('base' + $ext)
  Copy-Item -LiteralPath $cur -Destination $bf -Force
  Set-Content -LiteralPath $baseInfo -Value $bf -Encoding UTF8
  $styleNow = (Get-ItemProperty $desk).WallpaperStyle
  Set-Content -LiteralPath (Join-Path $destDir 'base-style.txt') -Value $styleNow -Encoding UTF8
}
$baseFile = if (Test-Path -LiteralPath $baseInfo) { (Get-Content -LiteralPath $baseInfo -Encoding UTF8 | Select-Object -First 1) } else { '' }

if ($Restore) {
  if ($baseFile -and (Test-Path -LiteralPath $baseFile)) {
    $st = Join-Path $destDir 'base-style.txt'
    $s = if (Test-Path $st) { (Get-Content $st | Select-Object -First 1) } else { '10' }
    Set-Wall $baseFile $s; Write-Host "已還原原本的桌布：$baseFile"
  } else { Write-Host '沒有記錄到原本的桌布。' }
  exit 0
}

# ---- 找最新的看板 PNG（支援自訂下載資料夾）----
if (-not (Test-Path $Source)) {
  try {
    $dl = (Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\User Shell Folders').'{374DE290-123F-4565-9164-39C4925E467B}'
    if ($dl) { $Source = [Environment]::ExpandEnvironmentVariables($dl) }
  } catch {}
}
$files = Get-ChildItem -Path $Source -Filter '工程看板桌布*.png' -File -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending
if (-not $files) { Write-Host "找不到 $Source\工程看板桌布*.png，請先在看板按「桌布 PNG」。"; exit 1 }

# ---- 合成：原桌布(填滿) + 便利貼 ----
$ov = [System.Drawing.Image]::FromFile($files[0].FullName)
$W = $ov.Width; $H = $ov.Height
$bmp = New-Object System.Drawing.Bitmap $W, $H
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
$drawn = $false
if ($baseFile -and (Test-Path -LiteralPath $baseFile)) {
  try {
    $bi = [System.Drawing.Image]::FromFile($baseFile)
    $s = [Math]::Max($W / $bi.Width, $H / $bi.Height)
    $dw = $bi.Width * $s; $dh = $bi.Height * $s
    $g.DrawImage($bi, [single](($W - $dw) / 2), [single](($H - $dh) / 2), [single]$dw, [single]$dh)
    $bi.Dispose(); $drawn = $true
  } catch { Write-Host "原桌布無法讀取，改用純色背景：$($_.Exception.Message)" }
}
if (-not $drawn) {
  $rgb = ((Get-ItemProperty 'HKCU:\Control Panel\Colors').Background -split ' ') | ForEach-Object { [int]$_ }
  if ($rgb.Count -lt 3) { $rgb = @(30, 41, 59) }
  $g.Clear([System.Drawing.Color]::FromArgb($rgb[0], $rgb[1], $rgb[2]))
}
$g.DrawImage($ov, 0, 0, $W, $H)
$g.Dispose(); $ov.Dispose()

# 輪流使用兩個檔名，確保 Windows 一定重新載入
$name = if ($cur -like '*wallpaper_a.png') { 'wallpaper_b.png' } else { 'wallpaper_a.png' }
$dest = Join-Path $destDir $name
$bmp.Save($dest, [System.Drawing.Imaging.ImageFormat]::Png); $bmp.Dispose()

# 只清理本工具產生的舊檔（工程看板桌布*.png），保留最新一張
$files | Select-Object -Skip 1 | Remove-Item -Force -ErrorAction SilentlyContinue

Set-Wall $dest '10'
Write-Host "已設定桌布：$dest（原桌布：$(if($drawn){$baseFile}else{'純色'})）"
