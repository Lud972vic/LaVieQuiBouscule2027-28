# =====================================================================
# Envoie le build web et la configuration nginx sur le NAS Synology.
#
# Prérequis :
#   - SSH activé sur le NAS (Panneau de configuration → Terminal & SNMP)
#   - compte administrateur (ex. admin)
#   - OpenSSH client sur Windows (ssh, scp, tar)
#
# Exemple :
#   powershell -ExecutionPolicy Bypass -File deploy/nas/scripts/deploy-nas.ps1 `
#     -NasHost NAS.synology.me -NasUser admin -SshPort 922
#
# Le script n'envoie JAMAIS le fichier supabase/.env (secrets).
# =====================================================================

param(
    [Parameter(Mandatory = $true)]
    [string]$NasHost,

    [Parameter(Mandatory = $true)]
    [string]$NasUser,

    [string]$NasPath = "/volume1/docker/laviequibouscule",

    [string]$WebDir = "deploy/nas/web",

    # Port SSH du NAS (DSM → Terminal & SNMP → Port). 22 par défaut.
    [int]$SshPort = 22,

    [switch]$Restart
)

$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

$repoRoot = Resolve-Path (Join-Path $PSScriptRoot "..\..\..")
$deployDir = Join-Path $repoRoot "deploy\nas"
$webPath = Join-Path $repoRoot $WebDir

if (-not (Test-Path $webPath)) {
    throw "Build introuvable : $webPath. Lancer d'abord build-web.ps1."
}

$archive = Join-Path $env:TEMP "lvqb-deploy.tgz"
if (Test-Path $archive) { Remove-Item $archive -Force }

Write-Host "==> Préparation de l'archive" -ForegroundColor Cyan
Push-Location $deployDir
try {
    # --exclude : ne jamais envoyer supabase/functions/.env (secrets).
    tar -czf $archive --exclude "functions/.env" `
        -C $deployDir web nginx docker-compose.app.yml sql `
        -C (Join-Path $repoRoot "supabase") functions
    if ($LASTEXITCODE -ne 0) { throw "tar a échoué." }
}
finally {
    Pop-Location
}

$sshTarget = "${NasUser}@${NasHost}"
$sshOpts = @("-p", "$SshPort")
$scpOpts = @("-P", "$SshPort")

Write-Host "==> Copie vers ${sshTarget}:/tmp/lvqb-deploy.tgz (port $SshPort)" -ForegroundColor Cyan
scp @scpOpts $archive "${sshTarget}:/tmp/lvqb-deploy.tgz"
if ($LASTEXITCODE -ne 0) { throw "scp a échoué (SSH activé ? port $SshPort ? mot de passe correct ?)." }

Write-Host "==> Extraction dans $NasPath" -ForegroundColor Cyan
$remote = "set -e; mkdir -p '$NasPath'; tar -xzf /tmp/lvqb-deploy.tgz -C '$NasPath'; rm -f /tmp/lvqb-deploy.tgz; mkdir -p '$NasPath/supabase/volumes/functions'; cp -r '$NasPath/functions/.' '$NasPath/supabase/volumes/functions/'; ls -la '$NasPath'"
ssh @sshOpts $sshTarget $remote
if ($LASTEXITCODE -ne 0) { throw "L'extraction distante a échoué." }

Remove-Item $archive -Force

if ($Restart) {
    Write-Host "==> Redémarrage du conteneur web" -ForegroundColor Cyan
    $restart = "cd '$NasPath/supabase' && sudo docker compose -f docker-compose.yml -f '$NasPath/docker-compose.app.yml' up -d web"
    ssh @sshOpts -t $sshTarget $restart
    if ($LASTEXITCODE -ne 0) { throw "Le redémarrage a échoué (sudo ? droits Docker ?)." }
}
else {
    Write-Host ""
    Write-Host "Fichiers envoyés. Redémarrer le conteneur lvqb-web :" -ForegroundColor Yellow
    Write-Host "  - Container Manager → Conteneur lvqb-web → Action → Redémarrer"
    Write-Host "  - ou : ssh -p $SshPort ${sshTarget} `"cd $NasPath/supabase && sudo docker compose -f docker-compose.yml -f $NasPath/docker-compose.app.yml up -d web`""
}
