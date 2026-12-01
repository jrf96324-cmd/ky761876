# 工程看板桌布：取「下載」資料夾中最新的 工程看板桌布*.png，設為 Windows 桌布
# 用法：powershell -ExecutionPolicy Bypass -File set-wallpaper.ps1 [-Source 資料夾] [-Style Fill|Fit|Stretch|Center]
param(
  [string]$Source = (Join-Path $env:USERPROFILE 'Downloads'),
  [ValidateSet('Fill','Fit','Stretch','Center')][string]$Style = 'Fill'
)
$ErrorActionPreference = 'Stop'

# 支援 OneDrive 或自訂的下載資料夾位置
if (-not (Test-Path $Source)) {
  try {
    $reg = Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\User Shell Folders'
    $dl = $reg.'{374DE290-123F-4565-9164-39C4925E467B}'
    if ($dl) { $Source = [Environment]::ExpandEnvironmentVariables($dl) }
  } catch {}
}

$files = Get-ChildItem -Path $Source -Filter '工程看板桌布*.png' -File -ErrorAction SilentlyContinue |
         Sort-Object LastWriteTime -Descending
if (-not $files) {
  Write-Host "找不到 $Source\工程看板桌布*.png，請先在看板按「下載桌布 PNG」。"
  exit 1
}

$destDir = Join-Path $env:USERPROFILE 'Pictures\工程看板'
New-Item -ItemType Directory -Force -Path $destDir | Out-Null
# 輪流使用兩個檔名，確保 Windows 一定會重新載入圖片
$cur = (Get-ItemProperty 'HKCU:\Control Panel\Desktop').Wallpaper
$name = if ($cur -like '*wallpaper_a.png') { 'wallpaper_b.png' } else { 'wallpaper_a.png' }
$dest = Join-Path $destDir $name
Copy-Item -LiteralPath $files[0].FullName -Destination $dest -Force

# 只清理本工具產生的舊檔（工程看板桌布*.png），保留最新一張
$files | Select-Object -Skip 1 | Remove-Item -Force -ErrorAction SilentlyContinue

$map = @{ Fill = @('10','0'); Fit = @('6','0'); Stretch = @('2','0'); Center = @('0','0') }
Set-ItemProperty 'HKCU:\Control Panel\Desktop' -Name WallpaperStyle -Value $map[$Style][0]
Set-ItemProperty 'HKCU:\Control Panel\Desktop' -Name TileWallpaper  -Value $map[$Style][1]

if (-not ('EngBoardWP' -as [type])) {
  Add-Type -TypeDefinition @"
using System.Runtime.InteropServices;
public class EngBoardWP {
  [DllImport("user32.dll", CharSet = CharSet.Unicode, SetLastError = true)]
  public static extern int SystemParametersInfo(int uAction, int uParam, string lpvParam, int fuWinIni);
}
"@
}
# SPI_SETDESKWALLPAPER = 20, SPIF_UPDATEINIFILE | SPIF_SENDCHANGE = 3
[void][EngBoardWP]::SystemParametersInfo(20, 0, $dest, 3)
Write-Host "已設定桌布：$dest（來源 $($files[0].Name)）"
