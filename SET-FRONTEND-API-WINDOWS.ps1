param([string]$WorkerUrl)
$ErrorActionPreference='Stop'
if(-not $WorkerUrl){$WorkerUrl = Read-Host 'Paste your actual deployed Worker URL (https://...workers.dev)'}
$WorkerUrl=$WorkerUrl.Trim().TrimEnd('/')
if($WorkerUrl -notmatch '^https://[A-Za-z0-9.-]+(?::443)?$') {throw 'Only an HTTPS Worker/domain URL is allowed; do not include /api or a path'}
Write-Host 'Checking Worker health before changing frontend configuration...'
$health=Invoke-RestMethod -Uri "$WorkerUrl/api/health" -TimeoutSec 20
if(-not $health.ok -or $health.database -ne 'D1 SQL'){throw 'Worker health check failed; frontend config was not changed.'}
$catalog=Invoke-RestMethod -Uri "$WorkerUrl/api/products" -TimeoutSec 30
if($catalog.total -lt 1){throw 'Worker product API returned no catalogue records; frontend config was not changed.'}
$file=Join-Path $PSScriptRoot 'frontend\config.js'
[IO.File]::WriteAllText($file,"window.ONLINE_STORE_API_BASE='$WorkerUrl';`n",(New-Object Text.UTF8Encoding $false))
Write-Host "[PASS] Worker health and catalogue ($($catalog.total) products)." -ForegroundColor Green
Write-Host "[OK] Frontend API URL configured: $WorkerUrl" -ForegroundColor Green
Write-Host 'Redeploy frontend/ to Cloudflare Pages. Keep backend FRONTEND_ORIGINS aligned with the exact Pages origin(s).'
