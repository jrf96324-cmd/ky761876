# 安裝為 PWA（Edge「應用程式」）：暫時在本機 localhost 提供檔案，讓 Edge 顯示「安裝」
# 安裝後即使關閉此視窗，App 也能離線開啟。更新程式檔時再執行一次即可。
param([int]$Port = 8765)
$ErrorActionPreference = 'Stop'
$root = [IO.Path]::GetFullPath((Split-Path -Parent $PSScriptRoot)).TrimEnd('\') + '\'
$l = New-Object System.Net.HttpListener
$l.Prefixes.Add("http://localhost:$Port/")
try { $l.Start() } catch { Write-Host "無法使用連接埠 $Port：$($_.Exception.Message)"; exit 1 }
$mime = @{ '.html'='text/html; charset=utf-8'; '.js'='text/javascript; charset=utf-8'; '.webmanifest'='application/manifest+json';
           '.json'='application/json'; '.png'='image/png'; '.ico'='image/x-icon'; '.css'='text/css; charset=utf-8'; '.svg'='image/svg+xml' }
Start-Process 'msedge' "http://localhost:$Port/index.html"
Write-Host "已在 http://localhost:$Port/ 提供工程進度管理。"
Write-Host '1. 在 Edge 網址列右側按「安裝應用程式」圖示（或程式右上角「⊕ 安裝 App」）。'
Write-Host '2. 第一次使用 App：在原本的版本按「存檔 JSON」，再到 App 內按「匯入」搬移資料。'
Write-Host '3. 完成後直接關閉此視窗即可。'
while ($l.IsListening) {
  $ctx = $l.GetContext()
  try {
    $p = [Uri]::UnescapeDataString($ctx.Request.Url.AbsolutePath.TrimStart('/'))
    if (-not $p) { $p = 'index.html' }
    $f = [IO.Path]::GetFullPath((Join-Path $root $p))
    if ($f.StartsWith($root, 'OrdinalIgnoreCase') -and (Test-Path -LiteralPath $f -PathType Leaf)) {
      $b = [IO.File]::ReadAllBytes($f)
      $ct = $mime[[IO.Path]::GetExtension($f).ToLower()]; if (-not $ct) { $ct = 'application/octet-stream' }
      $ctx.Response.ContentType = $ct
      $ctx.Response.Headers.Add('Cache-Control', 'no-cache')
      $ctx.Response.OutputStream.Write($b, 0, $b.Length)
    } else { $ctx.Response.StatusCode = 404 }
  } catch { $ctx.Response.StatusCode = 500 }
  finally { $ctx.Response.Close() }
}
