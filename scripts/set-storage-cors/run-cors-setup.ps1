# Run after downloading a service account key from Firebase Console.
# Usage: .\run-cors-setup.ps1 [path-to-key.json]
# Example: .\run-cors-setup.ps1 ..\..\storage-key.json

$keyPath = $args[0]
if (-not $keyPath) {
  Write-Host "Usage: .\run-cors-setup.ps1 <path-to-service-account-key.json>" -ForegroundColor Yellow
  Write-Host ""
  Write-Host "1. Firebase Console -> Project settings -> Service accounts -> Generate new private key"
  Write-Host "2. Save the JSON file, then run: .\run-cors-setup.ps1 path\to\key.json"
  exit 1
}
if (-not (Test-Path $keyPath)) {
  Write-Host "Key file not found: $keyPath" -ForegroundColor Red
  exit 1
}
if (-not (Test-Path "node_modules")) {
  Write-Host "Installing dependencies..." -ForegroundColor Cyan
  npm install --silent
}
node set-storage-cors.js (Resolve-Path $keyPath).Path
