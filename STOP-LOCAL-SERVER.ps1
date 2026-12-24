# Stops the local API (port 8787) and website (port 8000) started by START-LOCAL-SERVER.ps1.
$ErrorActionPreference = 'Continue'
$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
$PidFile = Join-Path $Root '.local-server-pids.json'

function Stop-Tree([int]$ProcessId, [string]$Label) {
  if ($ProcessId -le 0) { return }
  try {
    $p = Get-Process -Id $ProcessId -ErrorAction Stop
    & taskkill.exe /PID $ProcessId /T /F 2>&1 | Out-Null
    Write-Host ("Stopped " + $Label + " (PID " + $ProcessId + ", " + $p.ProcessName + ")") -ForegroundColor DarkGray
  } catch { }
}

function Get-ProcInfo([int]$ProcessId) {
  try { return Get-CimInstance Win32_Process -Filter ("ProcessId=" + $ProcessId) -ErrorAction Stop } catch { return $null }
}

# Find the top-most wrapper (the console window cmd.exe, or the wrangler/npx chain)
# that owns a dev listener, so no orphaned workerd / node child is left behind.
function Stop-DevListener([int]$ProcessId, [int]$Port) {
  $pattern = if ($Port -eq 8787) { 'wrangler|workerd|ONLINE STORE API|online-store-cloudflare-api' } else { 'serve-frontend|ONLINE STORE WEB' }
  $top = $ProcessId
  $topName = ''
  $seen = @{}
  $cur = $ProcessId
  for ($hop = 0; $hop -lt 8; $hop++) {
    if ($cur -le 4 -or $seen.ContainsKey($cur)) { break }
    $seen[$cur] = $true
    $info = Get-ProcInfo $cur
    if (-not $info) { break }
    $cmd = [string]$info.CommandLine
    if ($cmd -notmatch $pattern) { break }
    $top = [int]$info.ProcessId
    $topName = [string]$info.Name
    $cur = [int]$info.ParentProcessId
  }
  if ($top -ne $ProcessId) {
    Stop-Tree -ProcessId $top -Label ("port " + $Port + " dev window")
  }
  # Make sure the listener itself is really gone even if the tree kill missed it.
  $still = Get-Process -Id $ProcessId -ErrorAction SilentlyContinue
  if ($still) { Stop-Tree -ProcessId $ProcessId -Label ("port " + $Port + " listener") }
}

$stopped = @{}
if (Test-Path -LiteralPath $PidFile) {
  try {
    $data = Get-Content -LiteralPath $PidFile -Raw | ConvertFrom-Json
    if ($data.api) { Stop-Tree -ProcessId ([int]$data.api) -Label 'API window'; $stopped[[int]$data.api] = $true }
    if ($data.web) { Stop-Tree -ProcessId ([int]$data.web) -Label 'website window'; $stopped[[int]$data.web] = $true }
  } catch { }
  Remove-Item -LiteralPath $PidFile -Force -ErrorAction SilentlyContinue
}

# Fallback: any process still listening on the two dev ports.
foreach ($port in @(8787, 8000)) {
  try {
    $conns = Get-NetTCPConnection -State Listen -LocalPort $port -ErrorAction Stop
    foreach ($c in $conns) {
      $procId = [int]$c.OwningProcess
      if ($procId -le 4 -or $stopped.ContainsKey($procId)) { continue }
      $p = Get-Process -Id $procId -ErrorAction SilentlyContinue
      $info = Get-ProcInfo $procId
      $cmd = if ($info) { [string]$info.CommandLine } else { '' }
      $known = @('node', 'cmd', 'workerd', 'python', 'python3', 'powershell', 'pwsh') -contains $p.ProcessName.ToLowerInvariant()
      $ours = $cmd -match 'wrangler|workerd|serve-frontend|ONLINE STORE'
      if ($p -and ($known -and $ours -or $p.ProcessName.ToLowerInvariant() -eq 'workerd')) {
        Stop-DevListener -ProcessId $procId -Port $port
        $stopped[$procId] = $true
      } elseif ($p -and $known) {
        # Another node/cmd process on the port: stop only the listener itself.
        Stop-Tree -ProcessId $procId -Label ("port " + $port + " listener")
        $stopped[$procId] = $true
      } else {
        Write-Host ("Port " + $port + " is held by " + $(if ($p) { $p.ProcessName } else { 'another process' }) + " (PID " + $procId + ") - not touching it.") -ForegroundColor Yellow
      }
    }
  } catch { }
}
# Give Windows a moment to release the ports so a quick restart works.
for ($i = 0; $i -lt 10; $i++) {
  $busy = $false
  foreach ($port in @(8787, 8000)) {
    try { if (Get-NetTCPConnection -State Listen -LocalPort $port -ErrorAction Stop) { $busy = $true } } catch { }
  }
  if (-not $busy) { break }
  Start-Sleep -Milliseconds 300
}
Write-Host 'Local servers stopped.' -ForegroundColor Green
