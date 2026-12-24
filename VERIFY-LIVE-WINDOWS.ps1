param([string]$PagesUrl,[string]$WorkerUrl)
$ErrorActionPreference='Stop'
if(-not $PagesUrl){$PagesUrl=Read-Host 'Paste real Pages URL'}
if(-not $WorkerUrl){$WorkerUrl=Read-Host 'Paste real Worker URL'}
$PagesUrl=$PagesUrl.TrimEnd('/');$WorkerUrl=$WorkerUrl.TrimEnd('/')
if($PagesUrl -notmatch '^https://[A-Za-z0-9.-]+$' -or $WorkerUrl -notmatch '^https://[A-Za-z0-9.-]+$'){throw 'Use actual HTTPS URLs only'}
Write-Host 'Checking public API health...'
$health=Invoke-RestMethod -Uri "$WorkerUrl/api/health" -TimeoutSec 20
if(-not $health.ok -or $health.database -ne 'D1 SQL'){throw 'Backend not healthy or incorrect database'}
Write-Host 'Checking CORS for the live Pages origin...'
$preflight=Invoke-WebRequest -Method Options -Uri "$WorkerUrl/api/health" -Headers @{Origin=$PagesUrl; 'Access-Control-Request-Method'='GET'} -UseBasicParsing -TimeoutSec 20
if($preflight.Headers['Access-Control-Allow-Origin'] -ne $PagesUrl){throw 'CORS does not allow this Pages origin. Update FRONTEND_ORIGINS and redeploy Worker.'}
Write-Host 'Checking public product catalog...'
$products=Invoke-RestMethod -Uri "$WorkerUrl/api/products" -TimeoutSec 30
if($products.total -lt 86){throw "Product count incorrect: $($products.total)"}
Write-Host 'Checking public frontend and admin page...'
$front=Invoke-WebRequest -Uri $PagesUrl -UseBasicParsing -TimeoutSec 30
$admin=Invoke-WebRequest -Uri "$PagesUrl/admin.html" -UseBasicParsing -TimeoutSec 30
if($front.StatusCode -ne 200 -or $admin.StatusCode -ne 200){throw 'Frontend/admin not reachable'}
Write-Host "[PASS] Real public Pages URL: $PagesUrl" -ForegroundColor Green
Write-Host "[PASS] Real public Worker URL: $WorkerUrl" -ForegroundColor Green
Write-Host "[PASS] D1 SQL database, $($products.total) product records, CORS, frontend and admin page online" -ForegroundColor Green
Write-Host 'NOTE: Order acceptance and authenticated owner login still need their own verification.'
