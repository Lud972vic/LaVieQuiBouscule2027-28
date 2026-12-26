# Génère un code d'invitation beta et son empreinte SHA-256.
#
# Usage :
#   powershell -ExecutionPolicy Bypass -File scripts/beta-code.ps1
#   powershell -ExecutionPolicy Bypass -File scripts/beta-code.ps1 -Length 32
#
# Le code est affiché une seule fois : copiez-le dans un canal privé.
# Le hash est à coller dans app_settings.beta_access_code_hash.

param(
    [int]$Length = 24
)

if ($Length -lt 12 -or $Length -gt 64) {
    throw "La longueur doit être comprise entre 12 et 64 caractères."
}

$bytes = New-Object byte[] 48
[System.Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($bytes)
$raw = [Convert]::ToBase64String($bytes)
$code = ($raw -replace '[^A-Za-z0-9]', '').Substring(0, $Length)

$sha = [System.Security.Cryptography.SHA256]::Create()
$hashBytes = $sha.ComputeHash([System.Text.Encoding]::UTF8.GetBytes($code))
$hash = ($hashBytes | ForEach-Object { $_.ToString('x2') }) -join ''

Write-Host ""
Write-Host "Code beta (à envoyer) :" -ForegroundColor Green
Write-Host "  $code"
Write-Host ""
Write-Host "Hash SHA-256 (à stocker) :" -ForegroundColor Yellow
Write-Host "  $hash"
Write-Host ""
Write-Host "SQL :" -ForegroundColor Cyan
Write-Host "  insert into public.app_settings (key, value)"
Write-Host "  values ('beta_access_code_hash', '$hash')"
Write-Host "  on conflict (key) do update set value = excluded.value;"
Write-Host ""
Write-Host "Fermer la beta :"
Write-Host "  delete from public.app_settings where key = 'beta_access_code_hash';"
