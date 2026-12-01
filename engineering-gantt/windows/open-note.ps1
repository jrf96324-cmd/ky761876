# 開啟「便利貼」即時看板：螢幕中間一個小視窗（Edge App 模式，與主程式共用資料）
param([double]$WidthRatio = 0.48, [double]$HeightRatio = 0.62)
Add-Type -AssemblyName System.Windows.Forms
$area = [System.Windows.Forms.Screen]::PrimaryScreen.WorkingArea
$w = [int]($area.Width * $WidthRatio); $h = [int]($area.Height * $HeightRatio)
$x = [int]($area.X + ($area.Width - $w) / 2); $y = [int]($area.Y + ($area.Height - $h) / 2)
$html = Join-Path (Split-Path -Parent $PSScriptRoot) 'index.html'
$url = ([Uri](Resolve-Path -LiteralPath $html).Path).AbsoluteUri + '?note'
Start-Process 'msedge' -ArgumentList @("--app=$url", "--window-size=$w,$h", "--window-position=$x,$y")
