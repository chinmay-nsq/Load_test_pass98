# Starts the backend (..\backend, npm run dev) against the local load-test Postgres, using the
# JWT_SECRET from this folder's .env so it accepts the tokens in data\tokens.json.
# Both values are set for this process only; backend\.env and the hosted database are untouched.
#
#   powershell -ExecutionPolicy Bypass -File .\start-backend-local.ps1
$ErrorActionPreference = 'Stop'

$envFile = Join-Path $PSScriptRoot '.env'
$secretLine = Get-Content $envFile | Where-Object { $_ -match '^\s*JWT_SECRET\s*=' } | Select-Object -First 1
if (-not $secretLine) { throw "No active JWT_SECRET line in $envFile" }
$secret = ($secretLine -split '=', 2)[1].Trim()
if (-not $secret) { throw "JWT_SECRET is empty in $envFile" }

$env:DATABASE_URL = 'postgresql://postgres:postgres@localhost:5436/pass98_loadtest'
$env:JWT_SECRET = $secret

Write-Host "Backend -> local load-test database (localhost:5436), JWT_SECRET from loadtest\.env"
Set-Location (Join-Path $PSScriptRoot '..\backend')
npm run dev
