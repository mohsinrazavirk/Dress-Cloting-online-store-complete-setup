param(
  [switch]$NoBrowser,
  [switch]$KeepStoreClosed,
  [int]$ReadyTimeoutSec = 120,
  [string]$LocalOwnerEmail = 'mohsinraza88764@gmail.com',
  [string]$LocalOwnerPassword = 'DressMe@Local2026'
)
# ============================================================================
#  ONLINE STORE - one-command local launcher
#  Prepares the backend (Cloudflare Worker + local D1 SQLite), starts both the
#  Worker API (port 8787) and the storefront (port 8000), waits until both
#  answer, then opens the website. Safe to run again and again.
# ============================================================================
$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
$Backend = Join-Path $Root 'backend'
$Frontend = Join-Path $Root 'frontend'
$Scripts = Join-Path $Root 'scripts'
$PidFile = Join-Path $Root '.local-server-pids.json'
# Use 127.0.0.1 for checks/browser: on some Windows PCs "localhost" resolves to IPv6
# first and the IPv4-only local frontend server would appear slow.
$WebUrl = 'http://127.0.0.1:8000'
$ApiHealth = 'http://127.0.0.1:8787/api/health'
$Migration = 'sql/migrations/2026-12-20-platform-upgrade.sql'
$CatalogueMigration = 'sql/migrations/2026-12-21-catalogue-v2.sql'
$AbayaMigration = 'sql/migrations/2026-12-23-abaya-collection.sql'

function Say([string]$Text, [string]$Color = 'Gray') { Write-Host $Text -ForegroundColor $Color }
function Fail([string]$Text) { Write-Host ''; Write-Host 'STARTUP FAILED: ' $Text -ForegroundColor Red; exit 1 }

function Invoke-Tool {
  # Runs an external command safely on Windows PowerShell 5 (wrangler writes its
  # banner to stderr, which must not be treated as a fatal PowerShell error).
  param([string]$File, [string[]]$Arguments, [string]$WorkDir = $Root, [switch]$Quiet)
  $prev = $ErrorActionPreference
  $ErrorActionPreference = 'Continue'
  $lines = @()
  $code = 1
  Push-Location -LiteralPath $WorkDir
  try {
    if ($Quiet) {
      $lines = & $File @Arguments 2>&1 | ForEach-Object { "$_" }
      $code = $LASTEXITCODE
    } else {
      & $File @Arguments 2>&1 | ForEach-Object { Write-Host "$_" }
      $code = $LASTEXITCODE
    }
  } catch {
    $lines += $_.Exception.Message
    $code = 1
  } finally {
    Pop-Location
    $ErrorActionPreference = $prev
  }
  return @{ Code = [int]$code; Output = @($lines) }
}

function Test-Http([string]$Url, [int]$TimeoutSec = 3) {
  try {
    $r = Invoke-WebRequest -UseBasicParsing -Uri $Url -TimeoutSec $TimeoutSec -ErrorAction Stop
    return ($r.StatusCode -ge 200 -and $r.StatusCode -lt 400)
  } catch { return $false }
}

function Get-Health([string]$Url) {
  try {
    $r = Invoke-WebRequest -UseBasicParsing -Uri $Url -TimeoutSec 5 -ErrorAction Stop
    return ($r.Content | ConvertFrom-Json)
  } catch { return $null }
}

function Test-PortBusy([int]$Port) {
  $client = New-Object System.Net.Sockets.TcpClient
  try {
    $ar = $client.BeginConnect('127.0.0.1', $Port, $null, $null)
    $ok = $ar.AsyncWaitHandle.WaitOne(350, $false)
    if ($ok) { $client.EndConnect($ar) }
    return $ok
  } catch { return $false } finally { $client.Close() }
}

function New-RandomHex([int]$Bytes) {
  $buf = New-Object byte[] $Bytes
  $rng = [System.Security.Cryptography.RandomNumberGenerator]::Create()
  $rng.GetBytes($buf)
  return ([BitConverter]::ToString($buf)).Replace('-', '').ToLowerInvariant()
}

Say ''
Say '============================================================' 'DarkGreen'
Say '  ONLINE STORE - starting local website + API' 'Green'
Say '============================================================' 'DarkGreen'
Say ''

# ---------------------------------------------------------------------------
# 1. Required tools
# ---------------------------------------------------------------------------
if (-not (Get-Command node -ErrorAction SilentlyContinue)) { Fail 'Node.js was not found. Install Node.js LTS from https://nodejs.org and run this file again.' }
if (-not (Get-Command npm.cmd -ErrorAction SilentlyContinue)) { Fail 'npm was not found. Reinstall Node.js (LTS) with npm included.' }
if (-not (Get-Command npx.cmd -ErrorAction SilentlyContinue)) { Fail 'npx was not found. Reinstall Node.js (LTS) with npm included.' }
if (-not (Test-Path (Join-Path $Scripts 'serve-frontend.mjs'))) { Fail 'scripts\serve-frontend.mjs is missing. Restore the project files first.' }
Say ("Node.js " + (& node --version) + " | npm " + (& npm.cmd --version)) 'DarkGray'

# ---------------------------------------------------------------------------
# 2. Already running? Port conflicts?
# ---------------------------------------------------------------------------
$workerHealthy = Test-Http $ApiHealth
$frontHealthy = Test-Http ($WebUrl + '/')
if ($workerHealthy -and $frontHealthy) {
  Say 'The local API and website are already running.' 'Green'
  Say ("Website : " + $WebUrl) 'Green'
  Say ("Admin   : " + $WebUrl + '/admin.html') 'Green'
  Say ("API     : " + $ApiHealth) 'Green'
  if (-not $NoBrowser) { Start-Process $WebUrl }
  exit 0
}
if (-not $workerHealthy -and (Test-PortBusy 8787)) {
  Fail 'Port 8787 is busy but the store API is not answering. Close the old API/Worker window (or run STOP-LOCAL-SERVER.ps1 for this folder) and start again.'
}
if (-not $frontHealthy -and (Test-PortBusy 8000)) {
  Fail 'Port 8000 is busy but the storefront is not answering. Close the old website window (or run STOP-LOCAL-SERVER.ps1 for this folder) and start again.'
}

# ---------------------------------------------------------------------------
# 3. Backend dependencies
# ---------------------------------------------------------------------------
$wranglerOk = Test-Path (Join-Path $Backend 'node_modules\wrangler\bin\wrangler.js')
if (-not $wranglerOk) {
  Say 'Step 1/6 - Installing backend packages (first run only, may take a minute)...' 'Cyan'
  $res = Invoke-Tool -File 'npm.cmd' -Arguments @('install', '--no-audit', '--no-fund') -WorkDir $Backend
  if ($res.Code -ne 0 -or -not (Test-Path (Join-Path $Backend 'node_modules\wrangler\bin\wrangler.js'))) {
    Fail 'npm install did not finish correctly. Check your internet connection and run "npm.cmd install" inside the backend folder.'
  }
} else {
  Say 'Step 1/6 - Backend packages already installed.' 'DarkGray'
}

# ---------------------------------------------------------------------------
# 4. Local environment file (backend/.dev.vars) - secrets never leave this PC
# ---------------------------------------------------------------------------
Say 'Step 2/6 - Checking local backend/.dev.vars ...' 'Cyan'
$devVarsPath = Join-Path $Backend '.dev.vars'
$kv = [ordered]@{}
$createdVars = $false
if (Test-Path $devVarsPath) {
  foreach ($line in (Get-Content -LiteralPath $devVarsPath)) {
    if ($line -match '^\s*#' -or $line -notmatch '=') { continue }
    $idx = $line.IndexOf('=')
    $k = $line.Substring(0, $idx).Trim()
    $v = $line.Substring($idx + 1).Trim()
    if ($k) { $kv[$k] = $v }
  }
} else { $createdVars = $true }
$varsChanged = $createdVars
if (-not $kv['AUTH_SECRET'] -or $kv['AUTH_SECRET'].Length -lt 32) { $kv['AUTH_SECRET'] = New-RandomHex 32; $varsChanged = $true }
if (-not $kv['SETUP_KEY'] -or $kv['SETUP_KEY'].Length -lt 16) { $kv['SETUP_KEY'] = New-RandomHex 24; $varsChanged = $true }
if (-not $kv.Contains('FRONTEND_ORIGIN')) { $kv['FRONTEND_ORIGIN'] = 'http://localhost:8000'; $varsChanged = $true }
if (-not $kv.Contains('ENVIRONMENT')) { $kv['ENVIRONMENT'] = 'development'; $varsChanged = $true }
if (-not $kv['OWNER_EMAILS']) { $kv['OWNER_EMAILS'] = $LocalOwnerEmail; $varsChanged = $true }
$wantedReady = 'false'
if (-not $KeepStoreClosed) { $wantedReady = 'true' }
if (-not $kv.Contains('STORE_READY')) { $kv['STORE_READY'] = $wantedReady; $varsChanged = $true }
elseif (-not $KeepStoreClosed -and $kv['STORE_READY'] -ne 'true') { $kv['STORE_READY'] = 'true'; $varsChanged = $true }
if ($varsChanged) {
  $linesOut = @('# Local development secrets for the ONLINE STORE Worker. Never commit or share this file.')
  foreach ($k in $kv.Keys) { $linesOut += ($k + '=' + $kv[$k]) }
  Set-Content -LiteralPath $devVarsPath -Value $linesOut -Encoding ascii
  Say '  .dev.vars created/repaired with local-only secrets (values are not printed).' 'DarkGray'
} else {
  Say '  .dev.vars is ready.' 'DarkGray'
}
if ($kv['STORE_READY'] -eq 'true') { Say '  Local checkout: ENABLED (Cash on Delivery only; cards stay off).' 'DarkGray' }
else { Say '  Local checkout: CLOSED because STORE_READY=false in backend/.dev.vars.' 'Yellow' }
if (-not $kv['GEMINI_API_KEY']) { Say '  GEMINI_API_KEY not set locally - local dev uses the built-in stylist; the live Worker uses Gemini or Workers AI.' 'DarkGray' }
if (-not $kv['FASHN_API_KEY']) { Say '  FASHN_API_KEY not set locally - local photo preview falls back to a studio composite; the live Worker uses FASHN or Workers AI image generation.' 'DarkGray' }

# ---------------------------------------------------------------------------
# 5. Local D1 database: schema + seed + additive upgrade migration (idempotent)
# ---------------------------------------------------------------------------
Say 'Step 3/6 - Preparing local D1 database (schema, catalogue, AI tables)...' 'Cyan'
$dbSteps = @(
  @{ Name = 'schema'; Args = @('wrangler', 'd1', 'execute', 'online-store-db', '--local', '--file=sql/schema.sql') },
  @{ Name = 'seed catalogue'; Args = @('wrangler', 'd1', 'execute', 'online-store-db', '--local', '--file=sql/seed.sql') },
  @{ Name = 'upgrade migration'; Args = @('wrangler', 'd1', 'execute', 'online-store-db', '--local', ("--file=" + $Migration)) },
  @{ Name = 'catalogue v2 migration'; Args = @('wrangler', 'd1', 'execute', 'online-store-db', '--local', ("--file=" + $CatalogueMigration)) },
  @{ Name = 'abaya edit migration'; Args = @('wrangler', 'd1', 'execute', 'online-store-db', '--local', ("--file=" + $AbayaMigration)) }
)
foreach ($step in $dbSteps) {
  $res = Invoke-Tool -File 'npx.cmd' -Arguments (@('--yes') + $step.Args) -WorkDir $Backend -Quiet
  if ($res.Code -ne 0) {
    Say ('Wrangler output:') 'Yellow'
    $res.Output | Select-Object -Last 25 | ForEach-Object { Say ('  ' + $_) 'Yellow' }
    Fail ('Could not prepare the local database (' + $step.Name + '). Scroll up for the Wrangler error.')
  }
  Say ('  OK - ' + $step.Name) 'DarkGray'
}

# ---------------------------------------------------------------------------
# 6. Ensure the local owner account exists (never overwrites an existing admin)
# ---------------------------------------------------------------------------
Say 'Step 4/6 - Checking the local owner account ...' 'Cyan'
$localOwnerCreated = $false
$adminEmail = ''
function Get-D1Rows([string]$Joined) {
  try {
    $start = $Joined.IndexOf('[')
    $end = $Joined.LastIndexOf(']')
    if ($start -lt 0 -or $end -le $start) { return @() }
    $parsed = @($Joined.Substring($start, $end - $start + 1) | ConvertFrom-Json)
    return @($parsed[0].results)
  } catch { return @() }
}
$q = Invoke-Tool -File 'npx.cmd' -Arguments @('--yes', 'wrangler', 'd1', 'execute', 'online-store-db', '--local', '--json', '--command', "SELECT email FROM users WHERE role='admin' LIMIT 1") -WorkDir $Backend -Quiet
$adminRows = @(Get-D1Rows ($q.Output -join "`n"))
if ($q.Code -eq 0 -and $adminRows.Count -gt 0 -and $adminRows[0].email) { $adminEmail = [string]$adminRows[0].email }
if ($adminEmail) {
  Say ('  Existing local admin kept: ' + $adminEmail) 'DarkGray'
  if ($adminEmail -ne $LocalOwnerEmail) {
    Say ('  Note: local sign-in uses ' + $adminEmail + ' (not ' + $LocalOwnerEmail + '). To reset the local database, delete backend\.wrangler\state and run this script again.') 'Yellow'
  }
} else {
  $hashRes = Invoke-Tool -File 'node' -Arguments @((Join-Path $Scripts 'pbkdf2.mjs'), $LocalOwnerPassword) -WorkDir $Root -Quiet
  $hash = (@($hashRes.Output) | Where-Object { $_ -match '^pbkdf2\$' } | Select-Object -First 1)
  if (-not $hash) { Fail 'Could not create the local owner password hash (scripts\pbkdf2.mjs failed).' }
  $emailSql = $LocalOwnerEmail.Replace("'", "''")
  $hashSql = ([string]$hash).Trim().Replace("'", "''")
  # If the owner email already exists locally as a customer, promote that account
  # (keeps its saved data) and reset its password to the temporary local one.
  $uq = Invoke-Tool -File 'npx.cmd' -Arguments @('--yes', 'wrangler', 'd1', 'execute', 'online-store-db', '--local', '--json', '--command', "SELECT id,role FROM users WHERE lower(email)=lower('$emailSql') LIMIT 1") -WorkDir $Backend -Quiet
  $uRows = @(Get-D1Rows ($uq.Output -join "`n"))
  $sql = ''
  $verb = 'created'
  if ($uq.Code -eq 0 -and $uRows.Count -gt 0 -and $uRows[0].id) {
    $sql = "UPDATE users SET role='admin', name='Store Owner', password_hash='$hashSql' WHERE email='$emailSql';"
    $verb = 'promoted to owner'
  } else {
    $sql = "INSERT INTO users(id,name,email,phone,password_hash,role,created_at) SELECT 'owner-local','Store Owner','$emailSql','','$hashSql','admin',CURRENT_TIMESTAMP WHERE NOT EXISTS (SELECT 1 FROM users WHERE role='admin');"
  }
  $ins = Invoke-Tool -File 'npx.cmd' -Arguments @('--yes', 'wrangler', 'd1', 'execute', 'online-store-db', '--local', '--command', $sql) -WorkDir $Backend -Quiet
  if ($ins.Code -ne 0) {
    $ins.Output | Select-Object -Last 15 | ForEach-Object { Say ('  ' + $_) 'Yellow' }
    Fail 'Could not create the local owner account in local D1.'
  }
  $adminEmail = $LocalOwnerEmail
  $localOwnerCreated = $true
  Say ('  Local owner account ' + $verb + ': ' + $LocalOwnerEmail) 'DarkGray'
}

# Make sure the owner allowlist (OWNER_EMAILS in .dev.vars) includes the admin
# account that actually exists locally, so owner-only admin access keeps working.
if ($adminEmail) {
  $ownerList = @(([string]$kv['OWNER_EMAILS']) -split ',' | ForEach-Object { $_.Trim().ToLower() } | Where-Object { $_ })
  if ($ownerList -notcontains $adminEmail.ToLower()) {
    $kv['OWNER_EMAILS'] = (@($ownerList) + @($adminEmail.ToLower())) -join ','
    $linesOut = @('# Local development secrets for the ONLINE STORE Worker. Never commit or share this file.')
    foreach ($k in $kv.Keys) { $linesOut += ($k + '=' + $kv[$k]) }
    Set-Content -LiteralPath $devVarsPath -Value $linesOut -Encoding ascii
    Say ('  Added ' + $adminEmail + ' to local OWNER_EMAILS allowlist.') 'DarkGray'
  }
}

# ---------------------------------------------------------------------------
# 7. Launch the Worker API (8787) and the static storefront (8000)
# ---------------------------------------------------------------------------
Say 'Step 5/6 - Starting the API and website windows ...' 'Cyan'
$apiCmd = 'title ONLINE STORE API (port 8787) & cd /d "' + $Backend + '" & set "WRANGLER_SEND_METRICS=false" & set "WRANGLER_HIDE_BANNER=true" & npx.cmd wrangler dev --local --port 8787'
$webCmd = 'title ONLINE STORE WEB (port 8000) & cd /d "' + $Root + '" & set "WRANGLER_HIDE_BANNER=true" & node scripts\serve-frontend.mjs 8000'
$apiProc = $null
$webProc = $null
if (-not $workerHealthy) { $apiProc = Start-Process -FilePath 'cmd.exe' -ArgumentList @('/k', $apiCmd) -PassThru }
if (-not $frontHealthy) { $webProc = Start-Process -FilePath 'cmd.exe' -ArgumentList @('/k', $webCmd) -PassThru }
$pidData = @{ api = $(if ($apiProc) { $apiProc.Id } else { $null }); web = $(if ($webProc) { $webProc.Id } else { $null }); startedAt = (Get-Date).ToString('s') }
try { $pidData | ConvertTo-Json | Set-Content -LiteralPath $PidFile -Encoding ascii } catch { }

Say 'Step 6/6 - Waiting for both servers to answer ...' 'Cyan'
$deadline = (Get-Date).AddSeconds($ReadyTimeoutSec)
$workerOk = $workerHealthy
$frontOk = $frontHealthy
while ((Get-Date) -lt $deadline -and (-not ($workerOk -and $frontOk))) {
  Start-Sleep -Milliseconds 900
  if (-not $workerOk) { $workerOk = Test-Http $ApiHealth 2 }
  if (-not $frontOk) { $frontOk = Test-Http ($WebUrl + '/') 2 }
  Write-Host '.' -NoNewline -ForegroundColor DarkGray
}
Write-Host ''
if (-not $workerOk) { Fail ('The API did not answer at ' + $ApiHealth + ' within ' + $ReadyTimeoutSec + ' seconds. Read the ONLINE STORE API window for the Wrangler error, then run this file again.') }
if (-not $frontOk) { Fail ('The website did not answer at ' + $WebUrl + ' within ' + $ReadyTimeoutSec + ' seconds. Read the ONLINE STORE WEB window for the error, then run this file again.') }

$health = Get-Health $ApiHealth
Say ''
Say '============================================================' 'DarkGreen'
Say '  ONLINE STORE is running' 'Green'
Say '============================================================' 'DarkGreen'
Say ('  Website      : ' + $WebUrl) 'Green'
Say ('  Admin panel  : ' + $WebUrl + '/admin.html') 'Green'
Say ('  API health   : ' + $ApiHealth) 'Green'
if ($health) {
  Say ('  Database     : ' + $health.database + ' | Checkout: ' + $health.checkout + ' | AI photo try-on: ' + $(if ($health.tryOnAvailable) { 'configured' } else { 'not configured locally' }) + ' | Gemini: ' + $(if ($health.geminiAvailable) { 'configured' } else { 'built-in fallback' })) 'DarkGray'
  if ($health.checkout -ne 'available') { Say '  Checkout is CLOSED locally. Enable it in Admin > Store settings (Allow checkout) and set STORE_READY=true in backend/.dev.vars, then restart.' 'Yellow' }
}
Say ''
Say '  Admin sign-in (local):' 'White'
Say ('    Email    : ' + $adminEmail) 'White'
if ($localOwnerCreated) { Say ('    Password : ' + $LocalOwnerPassword + '   (temporary - change it in Admin > Store settings after signing in)') 'White' }
else { Say '    Password : the password you already set for this local admin account' 'White' }
Say ''
Say '  Two server windows are now open (API + WEB). Keep them open while you use the site.' 'Gray'
Say '  To stop everything: close both server windows, or run STOP-LOCAL-SERVER.ps1.' 'Gray'
Say '  Local AI keys are read from backend/.dev.vars (never share that file). Live Cloudflare secrets are separate.' 'Gray'
Say ''
if (-not $NoBrowser) { Start-Process $WebUrl }
exit 0
