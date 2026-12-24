$ErrorActionPreference = 'Stop'
$backend = Join-Path $PSScriptRoot 'backend'
$tomlPath = Join-Path $backend 'wrangler.toml'
if (-not (Test-Path $tomlPath)) { throw "Cannot find backend/wrangler.toml. Run this script from the extracted ONLINE STORE project folder." }
if (-not (Get-Command wrangler -ErrorAction SilentlyContinue)) { throw "Wrangler is not installed. Run: npm install -g wrangler" }

Push-Location $backend
try {
  Write-Host "[1/5] Checking Cloudflare login..." -ForegroundColor Cyan
  & wrangler whoami
  if ($LASTEXITCODE -ne 0) { throw "Cloudflare login is not active. Run: wrangler login" }

  Write-Host "`n[2/5] Listing your D1 databases..." -ForegroundColor Cyan
  & wrangler d1 list
  if ($LASTEXITCODE -ne 0) { throw "Could not list D1 databases. Check Cloudflare login and account permissions." }

  $databaseId = Read-Host "Paste the database_id UUID for the database named online-store-db"
  $databaseId = $databaseId.Trim()
  if ($databaseId -notmatch '^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$') {
    throw "That does not look like a D1 database UUID. Copy the UUID shown next to online-store-db in 'wrangler d1 list'."
  }

  Write-Host "`n[3/5] Checking and updating the binding in wrangler.toml..." -ForegroundColor Cyan
  $toml = Get-Content -Raw -Path $tomlPath
  if ($toml -notmatch '(?m)^\s*binding\s*=\s*"DB"\s*$') { throw 'wrangler.toml does not contain binding = "DB". Do not continue until the binding name is exactly DB.' }
  if ($toml -notmatch '(?m)^\s*database_name\s*=\s*"online-store-db"\s*$') { throw 'wrangler.toml does not contain database_name = "online-store-db". Confirm you are using the correct project folder.' }
  $backup = "$tomlPath.backup-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
  Copy-Item $tomlPath $backup
  $updated = [regex]::Replace($toml, '(?m)^\s*database_id\s*=\s*"[^"]*"\s*$', "database_id = `"$databaseId`"")
  if ($updated -eq $toml -and $toml -notmatch '(?m)^\s*database_id\s*=') { throw 'Could not find database_id line in wrangler.toml. Restore the original file and contact support.' }
  Set-Content -Path $tomlPath -Value $updated -Encoding utf8
  Write-Host "Updated D1 binding: DB -> online-store-db" -ForegroundColor Green
  Write-Host "Backup saved: $backup" -ForegroundColor DarkGray

  Write-Host "`n[4/5] Deploying the Worker with the D1 binding..." -ForegroundColor Cyan
  & wrangler deploy --config $tomlPath
  if ($LASTEXITCODE -ne 0) { throw 'Worker deployment failed. Read the Wrangler error above; do not run owner bootstrap yet.' }

  Write-Host "`n[5/5] Checking the deployed Worker health..." -ForegroundColor Cyan
  $workerUrl = Read-Host 'Paste the Worker URL printed by wrangler deploy (https://...workers.dev)'
  $workerUrl = $workerUrl.Trim().TrimEnd('/')
  if ($workerUrl -notmatch '^https://[A-Za-z0-9.-]+$') { throw 'Enter the real HTTPS Worker hostname only, without /api/health.' }
  try {
    $health = Invoke-RestMethod -Uri "$workerUrl/api/health" -TimeoutSec 25
    $health | ConvertTo-Json -Depth 5
    if ($health.ok -and $health.database -eq 'D1 SQL') {
      Write-Host "`nSUCCESS: The deployed Worker can see the D1 database binding." -ForegroundColor Green
      Write-Host 'Expected checkout value is "closed" until your real inventory and store policies are verified.' -ForegroundColor Yellow
    } else {
      Write-Warning 'The endpoint responded, but its health JSON was not the expected D1 SQL response.'
    }
  } catch {
    $message = $_.Exception.Message
    try {
      $response = $_.Exception.Response
      if ($response) {
        $stream = $response.GetResponseStream()
        if ($stream) { $reader = New-Object System.IO.StreamReader($stream); $body = $reader.ReadToEnd(); $reader.Dispose(); if ($body) { $message += "`nResponse body: $body" } }
      }
    } catch {}
    Write-Host $message -ForegroundColor Red
    Write-Warning 'If it says AUTH_SECRET is missing, the D1 binding is now present; configure AUTH_SECRET next. If it still says D1 database binding missing, the wrong Worker or wrong deployment config is being checked.'
  }
} finally {
  Pop-Location
}
