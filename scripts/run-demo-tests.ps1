# Lance les tests automatiques de la démo.
#
#   powershell -ExecutionPolicy Bypass -File scripts/run-demo-tests.ps1
#   powershell -ExecutionPolicy Bypass -File scripts/run-demo-tests.ps1 -SkipBuild
#
# Les tests manuels restants sont listés dans Docs/TEST/AUTOMATED_TESTS.md.

param(
  [switch]$SkipBuild
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

Write-Host "=== flutter analyze ==="
Push-Location app
flutter analyze
if ($LASTEXITCODE -ne 0) { Pop-Location; throw "flutter analyze a echoue" }

Write-Host "=== flutter test ==="
flutter test
if ($LASTEXITCODE -ne 0) { Pop-Location; throw "flutter test a echoue" }

if (-not $SkipBuild) {
  Write-Host "=== flutter build web ==="
  flutter build web --release
  if ($LASTEXITCODE -ne 0) { Pop-Location; throw "flutter build web a echoue" }
}
Pop-Location

Write-Host "=== smoke SQL / RLS / Premium ==="
$container = docker ps --format "{{.Names}}" |
  Where-Object { $_ -like "supabase_db_*" } |
  Select-Object -First 1
if (-not $container) {
  throw "Conteneur Supabase introuvable. Lance 'supabase start'."
}

Get-Content supabase/tests/smoke.sql -Raw |
  docker exec -i $container psql -U postgres -d postgres -v ON_ERROR_STOP=1
if ($LASTEXITCODE -ne 0) { throw "smoke.sql a echoue" }

Write-Host ""
Write-Host "TOUS LES TESTS AUTOMATIQUES SONT PASSES"
Write-Host "Tests manuels : Docs/TEST/AUTOMATED_TESTS.md"
