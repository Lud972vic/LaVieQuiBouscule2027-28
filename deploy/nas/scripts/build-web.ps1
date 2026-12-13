# =====================================================================
# Construit l'application Flutter web pour la production et copie le
# résultat dans deploy/nas/web (servi par le nginx du NAS).
#
# Exemple :
#   powershell -ExecutionPolicy Bypass -File deploy/nas/scripts/build-web.ps1 `
#     -SupabaseUrl "https://NAS.synology.me/sb" `
#     -SupabaseAnonKey "sb_publishable_..." `
#     -StripePublishableKey "pk_live_..."
#
# La clé passée ici est PUBLIQUE (anon / publishable). Ne jamais passer
# la clé service_role ni une clé sb_secret_.
# =====================================================================

param(
    [Parameter(Mandatory = $true)]
    [string]$SupabaseUrl,

    [Parameter(Mandatory = $true)]
    [string]$SupabaseAnonKey,

    [string]$StripePublishableKey = "",

    [string]$BaseHref = "/",

    [string]$OutDir = "deploy/nas/web"
)

$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

function Test-ServiceRoleJwt([string]$Key) {
    $parts = $Key.Split(".")
    if ($parts.Count -ne 3) { return $false }
    $payload = $parts[1].Replace("-", "+").Replace("_", "/")
    switch ($payload.Length % 4) {
        2 { $payload += "==" }
        3 { $payload += "=" }
    }
    try {
        $json = [System.Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($payload))
        return $json -match '"role"\s*:\s*"service_role"'
    }
    catch { return $false }
}

$repoRoot = Resolve-Path (Join-Path $PSScriptRoot "..\..\..")
$appDir = Join-Path $repoRoot "app"

if (-not $SupabaseUrl.StartsWith("https://")) {
    Write-Warning "SUPABASE_URL n'est pas en HTTPS : le micro et les messages vocaux ne fonctionneront pas dans le navigateur."
}

if ($SupabaseAnonKey -match "service_role" -or
    $SupabaseAnonKey.StartsWith("sb_secret_") -or
    (Test-ServiceRoleJwt $SupabaseAnonKey)) {
    throw "Refus : la clé fournie ressemble à une clé service_role/secret. Utiliser la clé publique (anon/publishable)."
}

if (-not $BaseHref.StartsWith("/") -or -not $BaseHref.EndsWith("/")) {
    throw "BaseHref doit commencer et finir par '/' (ex. '/')."
}

Write-Host "==> flutter pub get" -ForegroundColor Cyan
Push-Location $appDir
try {
    flutter pub get
    if ($LASTEXITCODE -ne 0) { throw "flutter pub get a échoué." }

    $defines = @(
        "--dart-define=SUPABASE_URL=$SupabaseUrl",
        "--dart-define=SUPABASE_ANON_KEY=$SupabaseAnonKey"
    )
    if ($StripePublishableKey -ne "") {
        $defines += "--dart-define=STRIPE_PUBLISHABLE_KEY=$StripePublishableKey"
    }

    Write-Host "==> flutter build web --release" -ForegroundColor Cyan
    flutter build web --release --base-href $BaseHref @defines
    if ($LASTEXITCODE -ne 0) { throw "flutter build web a échoué." }
}
finally {
    Pop-Location
}

$source = Join-Path $appDir "build\web"
if (-not (Test-Path $source)) {
    throw "Build introuvable : $source"
}

$target = Join-Path $repoRoot $OutDir
if (-not $target.EndsWith("web")) {
    throw "Par sécurité, OutDir doit se terminer par 'web'."
}

if (Test-Path $target) {
    Remove-Item $target -Recurse -Force
}
New-Item -ItemType Directory -Path $target -Force | Out-Null
Copy-Item (Join-Path $source "*") $target -Recurse -Force

$size = (Get-ChildItem $target -Recurse -File | Measure-Object -Property Length -Sum).Sum / 1MB
Write-Host ""
Write-Host "Build prêt : $target" -ForegroundColor Green
Write-Host ("Taille    : {0:N1} Mo" -f $size)
Write-Host "URL API   : $SupabaseUrl"
Write-Host ""
Write-Host "Étape suivante :" -ForegroundColor Yellow
Write-Host "  powershell -ExecutionPolicy Bypass -File deploy/nas/scripts/deploy-nas.ps1 -NasHost NAS.synology.me -NasUser admin -SshPort 22"
