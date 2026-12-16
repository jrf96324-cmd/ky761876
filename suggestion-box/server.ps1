# 友善職場 - 建議/反映專區（內網網頁版：PowerShell 伺服器）
# 使用 Windows 內建 PowerShell 5.1，不需安裝任何軟體、不需系統管理員權限、不需連外。
# 啟動：雙擊「啟動-免安裝.bat」
# 與 server.js（Node.js 版）功能、資料檔完全相同，可互換使用。

param(
  [int]$Port = $(if ($env:PORT) { [int]$env:PORT } else { 8080 }),
  [string]$AdminPassword = $(if ($env:ADMIN_PASSWORD) { $env:ADMIN_PASSWORD } else { '123' }),
  [string]$DataDir = $(if ($env:DATA_DIR) { $env:DATA_DIR } else { '' })
)

$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
if (-not $DataDir) { $DataDir = Join-Path $Root 'data' }
$DbFile = Join-Path $DataDir 'proposals.json'
$BackupDir = Join-Path $DataDir 'backup'
$PublicDir = Join-Path $Root 'public'
$Utf8 = New-Object System.Text.UTF8Encoding $false

$CATS = @('職場類', '工作類', '管理類', '制度類', '福利類')
$JUDGES = @('部可改善', '向上反映')
$EMP_FIELDS = @('id', 'no', 'date', 'author', 'content', 'reply', 'closeDate')
$ALL_FIELDS = @('id', 'no', 'date', 'author', 'content', 'category', 'responsibility', 'reply', 'replyDate', 'replier', 'closeDate')
$Tokens = @{}

New-Item -ItemType Directory -Force -Path $BackupDir | Out-Null

# ---------- 資料庫（JSON 檔，與 Node.js 版相同格式） ----------
function Load-Rows {
  $list = New-Object System.Collections.Generic.List[object]
  if (Test-Path $DbFile) {
    $t = [IO.File]::ReadAllText($DbFile, $Utf8).Trim()
    if ($t) {
      $parsed = ConvertFrom-Json $t
      foreach ($r in ($parsed | ForEach-Object { $_ })) { $list.Add((Norm $r)) }
    }
  }
  return ,$list
}
function Norm($r) {
  $o = [ordered]@{}
  foreach ($k in $ALL_FIELDS) { $v = $r.$k; if ($null -eq $v) { $v = '' }; $o[$k] = [string]$v }
  if (-not $o.id) { $o.id = $o.no }
  return [pscustomobject]$o
}
function Save-Rows {
  $json = ConvertTo-Json -InputObject @($Rows.ToArray()) -Depth 5
  $tmp = "$DbFile.tmp"
  [IO.File]::WriteAllText($tmp, $json, $Utf8)
  [IO.File]::Copy($tmp, $DbFile, $true)
  Remove-Item $tmp -Force
  [IO.File]::Copy($DbFile, (Join-Path $BackupDir ("proposals-" + (Today) + ".json")), $true)
}
function Today { (Get-Date).ToString('yyyy-MM-dd') }

$Rows = Load-Rows

function Fail([int]$code, [string]$msg) { throw "$code|$msg" }
function Str($v, [int]$max) { if ($null -eq $v) { return '' }; $s = ([string]$v).Trim(); if ($s.Length -gt $max) { $s = $s.Substring(0, $max) }; return $s }
function IsDate($v) { return ($v -eq '' -or $v -match '^\d{4}-\d{2}-\d{2}$') }
function Find-Row($no) {
  foreach ($r in $Rows) { if ($r.no -eq $no -or $r.id -eq $no) { return $r } }
  Fail 404 '找不到此提案'
}
function Next-No {
  $yy = (Get-Date).ToString('yy'); $max = 0
  foreach ($r in $Rows) {
    if ($r.no.Length -eq 4 -and $r.no.StartsWith($yy)) { $n = [int]$r.no.Substring(2); if ($n -gt $max) { $max = $n } }
  }
  if ($max -ge 99) { Fail 400 '本年度流水號已達 99，請聯絡管理員' }
  return $yy + ('{0:D2}' -f ($max + 1))
}
function Pick($r, $keys) { $o = [ordered]@{}; foreach ($k in $keys) { $o[$k] = $r.$k }; return [pscustomobject]$o }
function Is-Admin($headers) {
  $t = $headers['x-admin-token']
  if ($t -and $Tokens.ContainsKey($t) -and $Tokens[$t] -gt (Get-Date)) { return $true }
  return $false
}

# ---------- HTTP 回應 ----------
function Reply($stream, [int]$code, [string]$ctype, [byte[]]$bytes, $extra) {
  $reason = @{200 = 'OK'; 400 = 'Bad Request'; 401 = 'Unauthorized'; 404 = 'Not Found'; 409 = 'Conflict'; 413 = 'Too Large'; 500 = 'Server Error' }[$code]
  $h = "HTTP/1.1 $code $reason`r`nContent-Type: $ctype`r`nContent-Length: $($bytes.Length)`r`nCache-Control: no-store`r`nConnection: close`r`n"
  if ($extra) { $h += $extra }
  $hb = [Text.Encoding]::ASCII.GetBytes($h + "`r`n")
  $stream.Write($hb, 0, $hb.Length)
  if ($bytes.Length) { $stream.Write($bytes, 0, $bytes.Length) }
}
function Json($stream, [int]$code, $obj) {
  $s = ConvertTo-Json -InputObject $obj -Depth 5 -Compress
  Reply $stream $code 'application/json; charset=utf-8' ($Utf8.GetBytes($s)) $null
}
function JsonList($stream, $list) {
  $s = ConvertTo-Json -InputObject @($list) -Depth 5 -Compress
  if (-not $s) { $s = '[]' }
  Reply $stream 200 'application/json; charset=utf-8' ($Utf8.GetBytes($s)) $null
}

# ---------- 路由 ----------
function Handle($stream, $method, $path, $query, $headers, $bodyText) {
  $b = $null
  if ($bodyText) { try { $b = ConvertFrom-Json $bodyText } catch { Fail 400 '資料格式錯誤' } }

  if ($path -eq '/api/proposals' -and $method -eq 'GET') {
    $out = @(); foreach ($r in $Rows) { $out += (Pick $r $EMP_FIELDS) }
    return JsonList $stream $out
  }
  if ($path -eq '/api/proposals' -and $method -eq 'POST') {
    $author = Str $b.author 40; $content = Str $b.content 2000
    if (-not $author -or -not $content) { Fail 400 '請填寫提案者姓名與具體建議內容！' }
    $no = Next-No
    $r = Norm ([pscustomobject]@{ id = $no; no = $no; date = (Today); author = $author; content = $content; category = '職場類'; responsibility = '部可改善' })
    $Rows.Insert(0, $r); Save-Rows
    return Json $stream 200 @{ no = $no }
  }
  if ($path -match '^/api/proposals/(\d{4})$') {
    $r = Find-Row $Matches[1]
    if ($r.closeDate) { Fail 409 '此案件已結案，無法修改或刪除' }
    if ($method -eq 'PUT') {
      $c = Str $b.content 2000; if (-not $c) { Fail 400 '建議內容不能為空！' }
      $r.content = $c; Save-Rows; return Json $stream 200 @{ ok = $true }
    }
    if ($method -eq 'DELETE') { [void]$Rows.Remove($r); Save-Rows; return Json $stream 200 @{ ok = $true } }
  }
  if ($path -eq '/api/login' -and $method -eq 'POST') {
    if ([string]$b.password -cne $AdminPassword) { Fail 401 '密碼錯誤' }
    $t = [guid]::NewGuid().ToString('N') + [guid]::NewGuid().ToString('N')
    $Tokens[$t] = (Get-Date).AddHours(12)
    return Json $stream 200 @{ token = $t }
  }
  if ($path.StartsWith('/api/admin/')) {
    if (-not (Is-Admin $headers)) { Fail 401 '請重新登入管理員' }
    if ($path -eq '/api/admin/proposals' -and $method -eq 'GET') { return JsonList $stream $Rows.ToArray() }
    if ($path -eq '/api/admin/logout' -and $method -eq 'POST') { $Tokens.Remove($headers['x-admin-token']); return Json $stream 200 @{ ok = $true } }
    if ($path -match '^/api/admin/proposals/(\d{4})(/close)?$') {
      $r = Find-Row $Matches[1]; $isClose = [bool]$Matches[2]
      if ($isClose -and $method -eq 'POST') {
        $r.closeDate = (Today); if (-not $r.replyDate) { $r.replyDate = (Today) }
        Save-Rows; return Json $stream 200 @{ ok = $true }
      }
      if (-not $isClose -and $method -eq 'PUT') {
        $d = @{
          content = (Str $b.content 2000); category = (Str $b.category 10); responsibility = (Str $b.responsibility 10)
          reply = (Str $b.reply 2000); replyDate = (Str $b.replyDate 10); replier = (Str $b.replier 40); closeDate = (Str $b.closeDate 10)
        }
        if (-not $d.content) { Fail 400 '建議內容不能為空！' }
        if ($d.category -and $CATS -notcontains $d.category) { Fail 400 '類別不正確' }
        if ($d.responsibility -and $JUDGES -notcontains $d.responsibility) { Fail 400 '權責判定不正確' }
        if (-not (IsDate $d.replyDate) -or -not (IsDate $d.closeDate)) { Fail 400 '日期格式不正確' }
        foreach ($k in $d.Keys) { $r.$k = $d[$k] }
        Save-Rows; return Json $stream 200 @{ ok = $true }
      }
      if (-not $isClose -and $method -eq 'DELETE') { [void]$Rows.Remove($r); Save-Rows; return Json $stream 200 @{ ok = $true } }
    }
  }
  if ($path -eq '/export.csv') {
    $t = $query['token']
    if (-not ($t -and $Tokens.ContainsKey($t) -and $Tokens[$t] -gt (Get-Date))) { Fail 401 '請重新登入管理員' }
    $head = @('NO', '提案日期', '提案者', '建議/反映內容', '類別', '權責判定', '責任單位回覆', '回覆日', '填入者', '結案日期')
    $keys = @('no', 'date', 'author', 'content', 'category', 'responsibility', 'reply', 'replyDate', 'replier', 'closeDate')
    $q = { param($v) '"' + ([string]$v).Replace('"', '""') + '"' }
    $lines = @(($head | ForEach-Object { & $q $_ }) -join ',')
    foreach ($r in ($Rows | Sort-Object no -Descending)) { $lines += (($keys | ForEach-Object { & $q $r.$_ }) -join ',') }
    $bytes = [byte[]](@(0xEF, 0xBB, 0xBF) + $Utf8.GetBytes(($lines -join "`r`n")))
    return Reply $stream 200 'text/csv; charset=utf-8' $bytes ("Content-Disposition: attachment; filename=`"proposals-" + (Today) + ".csv`"`r`n")
  }
  if ($path.StartsWith('/api/')) { Fail 404 '找不到 API' }

  # 靜態網頁
  if ($path -eq '/') { $path = '/index.html' }
  $file = [IO.Path]::GetFullPath((Join-Path $PublicDir $path.TrimStart('/')))
  if (-not $file.StartsWith($PublicDir) -or -not (Test-Path $file -PathType Leaf)) {
    return Reply $stream 404 'text/plain; charset=utf-8' ($Utf8.GetBytes('找不到頁面')) $null
  }
  $ext = [IO.Path]::GetExtension($file).ToLower()
  $ct = @{ '.html' = 'text/html; charset=utf-8'; '.js' = 'text/javascript; charset=utf-8'; '.css' = 'text/css; charset=utf-8' }[$ext]
  if (-not $ct) { $ct = 'application/octet-stream' }
  Reply $stream 200 $ct ([IO.File]::ReadAllBytes($file)) $null
}

# ---------- 讀取 HTTP 請求 ----------
function Read-Request($stream) {
  $buf = New-Object byte[] 8192; $ms = New-Object IO.MemoryStream; $headerEnd = -1
  while ($headerEnd -lt 0) {
    $n = $stream.Read($buf, 0, $buf.Length); if ($n -le 0) { return $null }
    $ms.Write($buf, 0, $n)
    $all = $ms.ToArray()
    for ($i = [Math]::Max(0, $all.Length - $n - 3); $i -le $all.Length - 4; $i++) {
      if ($all[$i] -eq 13 -and $all[$i + 1] -eq 10 -and $all[$i + 2] -eq 13 -and $all[$i + 3] -eq 10) { $headerEnd = $i; break }
    }
    if ($ms.Length -gt 65536) { return $null }
  }
  $all = $ms.ToArray()
  $lines = [Text.Encoding]::ASCII.GetString($all, 0, $headerEnd) -split "`r`n"
  $parts = $lines[0] -split ' '
  $headers = @{}
  foreach ($l in $lines[1..($lines.Length - 1)]) { $i = $l.IndexOf(':'); if ($i -gt 0) { $headers[$l.Substring(0, $i).Trim().ToLower()] = $l.Substring($i + 1).Trim() } }
  $len = 0; if ($headers['content-length']) { $len = [int]$headers['content-length'] }
  if ($len -gt 100000) { Fail 413 '資料過大' }
  $body = New-Object IO.MemoryStream
  $start = $headerEnd + 4
  if ($all.Length -gt $start) { $body.Write($all, $start, $all.Length - $start) }
  while ($body.Length -lt $len) { $n = $stream.Read($buf, 0, $buf.Length); if ($n -le 0) { break }; $body.Write($buf, 0, $n) }
  $raw = $parts[1]; $qi = $raw.IndexOf('?'); $path = $raw; $query = @{}
  if ($qi -ge 0) {
    $path = $raw.Substring(0, $qi)
    foreach ($kv in $raw.Substring($qi + 1) -split '&') { $p = $kv -split '=', 2; if ($p.Length -eq 2) { $query[[Uri]::UnescapeDataString($p[0])] = [Uri]::UnescapeDataString($p[1]) } }
  }
  return @{ method = $parts[0]; path = [Uri]::UnescapeDataString($path); query = $query; headers = $headers; body = $Utf8.GetString($body.ToArray()) }
}

# ---------- 啟動 ----------
$listener = New-Object System.Net.Sockets.TcpListener ([Net.IPAddress]::Any), $Port
$listener.Start()
$host_ = [Environment]::MachineName
Write-Host "友善職場 - 建議/反映專區 已啟動（資料檔：$DbFile）"
Write-Host "本機：http://localhost:$Port"
Write-Host "內網同事請連：http://$($host_):$Port"
try {
  foreach ($ip in [Net.Dns]::GetHostAddresses([Net.Dns]::GetHostName())) {
    if ($ip.AddressFamily -eq 'InterNetwork' -and -not $ip.ToString().StartsWith('127.')) { Write-Host "             或：http://$($ip):$Port" }
  }
} catch {}
try {
  [IO.File]::WriteAllText((Join-Path $Root '友善職場建議專區.url'), "[InternetShortcut]`r`nURL=http://$($host_):$Port/`r`n", $Utf8)
  Write-Host "已產生網址捷徑：友善職場建議專區.url（http://$($host_):$Port/）"
} catch {}
Write-Host '關閉此視窗即停止服務。'

while ($true) {
  $client = $listener.AcceptTcpClient()
  try {
    $client.ReceiveTimeout = 5000; $client.SendTimeout = 5000
    $stream = $client.GetStream()
    try {
      $req = Read-Request $stream
      if ($req) { Handle $stream $req.method $req.path $req.query $req.headers $req.body }
    } catch {
      $m = $_.Exception.Message
      if ($m -match '^(\d{3})\|(.*)$') { Json $stream ([int]$Matches[1]) @{ error = $Matches[2] } }
      else { Json $stream 500 @{ error = $m } }
    }
    $stream.Flush()
  } catch {} finally { $client.Close() }
}
