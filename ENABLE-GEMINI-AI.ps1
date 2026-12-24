$ErrorActionPreference = 'Stop'
$backend = Join-Path $PSScriptRoot 'backend'
if (-not (Test-Path (Join-Path $backend 'wrangler.toml'))) { throw 'backend/wrangler.toml not found. Extract the complete project ZIP first.' }
Push-Location $backend
try {
  Write-Host 'This stores the Gemini key as a Cloudflare Worker secret. It is NOT written to frontend files.' -ForegroundColor Cyan
  wrangler secret put GEMINI_API_KEY
  if ($LASTEXITCODE -ne 0) { throw 'Could not save GEMINI_API_KEY. Check wrangler login and retry.' }
  Write-Host 'Deploying backend with Gemini enabled...' -ForegroundColor Cyan
  wrangler deploy
  if ($LASTEXITCODE -ne 0) { throw 'Worker deploy failed. Review the Wrangler error above.' }
  Write-Host 'Gemini secret saved and Worker deploy command completed. Test the assistant from your live storefront.' -ForegroundColor Green
} finally { Pop-Location }
