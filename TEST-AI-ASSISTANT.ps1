$ErrorActionPreference = 'Stop'
$worker = (Read-Host 'Enter your deployed Worker URL (https://...workers.dev)').TrimEnd('/')
if ($worker -notmatch '^https://[a-zA-Z0-9.-]+\.workers\.dev$') { throw 'Enter the exact HTTPS workers.dev URL.' }
$payload = @{ message = 'mujhe women ki black dress 7000 tak chahiye'; history = @() } | ConvertTo-Json -Depth 5
try {
  $result = Invoke-RestMethod -Method Post -Uri "$worker/api/assistant" -ContentType 'application/json' -Body $payload
  Write-Host "Assistant mode: $($result.mode)" -ForegroundColor Green
  Write-Host "Reply: $($result.reply)"
  Write-Host 'Recommendations:'
  $result.recommendations | ForEach-Object { Write-Host " - Product ID $($_.id): $($_.reason)" }
} catch {
  Write-Host 'AI assistant request failed. Check the Worker URL, D1 DB binding, AUTH_SECRET, CORS and deployment.' -ForegroundColor Red
  throw
}
