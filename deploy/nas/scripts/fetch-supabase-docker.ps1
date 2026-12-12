# =====================================================================
# Récupère le dossier docker/ officiel de Supabase à une version figée.
#
# Le dépôt supabase/supabase est un monorepo : on fait un clone « sparse »
# (sans les blobs inutiles) pour ne récupérer que docker/.
#
# Exemple :
#   powershell -ExecutionPolicy Bypass -File deploy/nas/scripts/fetch-supabase-docker.ps1
#   powershell -ExecutionPolicy Bypass -File deploy/nas/scripts/fetch-supabase-docker.ps1 -OutDir deploy/nas/supabase
#
# Puis envoyer le dossier sur le NAS (File Station ou scp) dans
# /volume1/docker/laviequibouscule/supabase.
# =====================================================================

param(
    [string]$Ref = "d65dacdb74d173f73839c98c09d74ddcc88a6502",
    [string]$OutDir = "deploy/nas/supabase"
)

$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

$repoRoot = Resolve-Path (Join-Path $PSScriptRoot "..\..\..")
$target = Join-Path $repoRoot $OutDir
$tmp = Join-Path $env:TEMP ("supabase-docker-" + [guid]::NewGuid().ToString("N"))

if (Test-Path (Join-Path $target ".env")) {
    throw "Un fichier .env existe déjà dans $target. Mise à jour manuelle requise (ne pas écraser les secrets)."
}

Write-Host "==> Clone sparse de supabase/supabase ($Ref)" -ForegroundColor Cyan
try {
    git clone --filter=blob:none --no-checkout https://github.com/supabase/supabase.git $tmp
    if ($LASTEXITCODE -ne 0) { throw "git clone a échoué." }

    git -C $tmp sparse-checkout init --cone
    git -C $tmp sparse-checkout set docker
    git -C $tmp checkout $Ref
    if ($LASTEXITCODE -ne 0) { throw "git checkout $Ref a échoué." }

    New-Item -ItemType Directory -Path $target -Force | Out-Null
    Get-ChildItem (Join-Path $tmp "docker") -Force |
        Copy-Item -Destination $target -Recurse -Force

    Write-Host ""
    Write-Host "Dossier Supabase prêt : $target" -ForegroundColor Green
    Write-Host "Contenu :" -ForegroundColor Cyan
    Get-ChildItem $target -Force | Select-Object Name, Length | Format-Table -AutoSize
}
finally {
    if (Test-Path $tmp) { Remove-Item $tmp -Recurse -Force }
}

Write-Host ""
Write-Host "Étape suivante : envoyer le dossier sur le NAS, puis" -ForegroundColor Yellow
Write-Host "  cd /volume1/docker/laviequibouscule/supabase"
Write-Host "  cp .env.example .env"
Write-Host "  sh utils/generate-keys.sh --update-env"
Write-Host "  sh utils/add-new-auth-keys.sh --update-env"
