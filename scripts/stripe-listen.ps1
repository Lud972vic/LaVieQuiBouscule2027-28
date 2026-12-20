# Relance stripe listen et synchronise le secret webhook.
#
#   powershell -ExecutionPolicy Bypass -File scripts/stripe-listen.ps1
#
# Le whsec_ change à chaque session de stripe listen : ce script le récupère,
# met à jour supabase/functions/.env, puis redémarre les Edge Functions.
# Deux fenêtres s'ouvrent : « stripe listen » (événements en direct) et
# « supabase functions serve » (logs des fonctions, réduite dans la barre).

param(
  [string]$ForwardTo = "http://127.0.0.1:55321/functions/v1/stripe-webhook",
  [string]$Events = "checkout.session.completed,customer.subscription.created,customer.subscription.updated,customer.subscription.deleted,invoice.payment_failed"
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

$envFile = Join-Path $root "supabase/functions/.env"
$log = Join-Path $env:TEMP "stripe_listen.log"

$stripe = (Get-Command stripe -ErrorAction SilentlyContinue).Source
if (-not $stripe) {
  $stripe = @(
    (Join-Path $env:USERPROFILE "bin\stripe.exe"),
    (Join-Path $env:LOCALAPPDATA "Microsoft\WinGet\Links\stripe.exe"),
    "C:\Program Files\Stripe\stripe.exe"
  ) | Where-Object { Test-Path $_ } | Select-Object -First 1
}
if (-not $stripe) { throw "Stripe CLI introuvable : installe-le ou ajoute-le au PATH." }
$supabaseCmd = if (Get-Command supabase -ErrorAction SilentlyContinue) {
  "supabase"
} else {
  # Le CLI n'est pas toujours dans le PATH (FlyEnv) : repli sur npx.
  "npx --yes supabase@latest"
}
if (-not (Test-Path $envFile)) { throw "Fichier introuvable : $envFile" }

$apiKey = (Get-Content $envFile | Where-Object { $_ -match "^STRIPE_SECRET_KEY=" }) -replace "^STRIPE_SECRET_KEY=", ""
if (-not $apiKey) { throw "STRIPE_SECRET_KEY absente de $envFile" }

Write-Host "> Arret des anciennes instances"
Get-CimInstance Win32_Process |
  Where-Object { $_.Name -eq "stripe.exe" -and $_.CommandLine -match "listen" } |
  ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }

Get-CimInstance Win32_Process |
  Where-Object { $_.CommandLine -match "functions\s+serve" -and $_.Name -ne "powershell.exe" } |
  ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }

Start-Sleep -Seconds 2
Remove-Item $log -ErrorAction SilentlyContinue

Write-Host "> Demarrage de stripe listen"
$listen = "& '$stripe' listen --api-key '$apiKey' --forward-to '$ForwardTo' --events '$Events' 2>&1 | Tee-Object -FilePath '$log'"
Start-Process -FilePath "powershell.exe" `
  -ArgumentList "-NoExit -NoProfile -Command `"$listen`"" | Out-Null

Write-Host "> Attente du secret webhook"
$secret = $null
for ($i = 0; $i -lt 60; $i++) {
  Start-Sleep -Seconds 1
  if (Test-Path $log) {
    $found = Select-String -Path $log -Pattern "whsec_[A-Za-z0-9]+" -ErrorAction SilentlyContinue |
      Select-Object -First 1
    if ($found) { $secret = $found.Matches[0].Value; break }
  }
}
if (-not $secret) {
  if (Test-Path $log) { Get-Content $log -Tail 10 | Write-Host }
  throw "whsec_ introuvable apres 60 s : verifie la cle Stripe et le reseau."
}

Write-Host "> Mise a jour de .env (secret $($secret.Substring(0, 12))...)"
$lines = [System.IO.File]::ReadAllLines($envFile)
if ($lines -match "^STRIPE_WEBHOOK_SECRET=") {
  $lines = $lines | ForEach-Object {
    if ($_ -match "^STRIPE_WEBHOOK_SECRET=") { "STRIPE_WEBHOOK_SECRET=$secret" } else { $_ }
  }
} else {
  $lines += "STRIPE_WEBHOOK_SECRET=$secret"
}
[System.IO.File]::WriteAllLines($envFile, $lines)

Write-Host "> Redemarrage des Edge Functions"
Start-Process -FilePath "powershell.exe" `
  -ArgumentList "-NoExit -NoProfile -Command `"Set-Location '$root'; $supabaseCmd functions serve --env-file 'supabase/functions/.env'`"" `
  -WindowStyle Minimized | Out-Null

Start-Sleep -Seconds 5
$code = $null
try {
  $code = (Invoke-WebRequest -Uri $ForwardTo -Method Post -ContentType "application/json" -Body "{}" -UseBasicParsing -TimeoutSec 10).StatusCode
} catch {
  $code = $_.Exception.Response.StatusCode.value__
}
Write-Host ""
Write-Host "Termine. Webhook : $ForwardTo (reponse sans signature = 400, normal)"
Write-Host "Secret actif : $($secret.Substring(0, 12))..."
Write-Host "Logs stripe : $log"
if ($code -and $code -ne 400) { Write-Warning "Le webhook a repondu $code au lieu de 400 : verifie les logs." }
