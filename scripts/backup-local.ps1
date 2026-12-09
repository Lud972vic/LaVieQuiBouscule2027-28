# Sauvegarde locale Supabase + Storage.
#
# Exemple de planification (PowerShell, en admin) :
#   schtasks /Create /SC DAILY /ST 03:30 /TN "LaVieQuiBouscule-Backup" `
#     /TR "powershell -ExecutionPolicy Bypass -File C:\...\scripts\backup-local.ps1"
#
# Ce script ne remplace pas les backups/PITR de production.

param(
  [string]$OutDir = "backups",
  [int]$KeepDays = 7
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$work = Join-Path $OutDir $stamp
New-Item -ItemType Directory -Force -Path $work | Out-Null

Write-Host "> Dump Postgres"
supabase db dump -f (Join-Path $work "database.sql")

$storage = docker ps --format "{{.Names}}" |
  Where-Object { $_ -like "supabase_storage_*" } |
  Select-Object -First 1

if ($storage) {
  Write-Host "> Copie Storage ($storage)"
  try {
    docker cp "${storage}:/mnt" (Join-Path $work "storage")
  } catch {
    Write-Warning "Copie Storage impossible : $_"
  }
} else {
  Write-Warning "Conteneur Storage introuvable ; sauvegarde DB seule."
}

$zip = "$work.zip"
Compress-Archive -Path (Join-Path $work "*") -DestinationPath $zip
Remove-Item -Recurse -Force $work

Get-ChildItem $OutDir -Filter "*.zip" |
  Where-Object { $_.LastWriteTime -lt (Get-Date).AddDays(-$KeepDays) } |
  Remove-Item -Force

# Trace la sauvegarde pour l'alerte admin « sauvegarde manquée ».
try {
  $db = docker ps --format "{{.Names}}" |
    Where-Object { $_ -like "supabase_db_*" } |
    Select-Object -First 1
  if ($db) {
    $size = (Get-Item $zip).Length
    $path = $zip.Replace("\", "/").Replace("'", "''")
    docker exec -i $db psql -U postgres -d postgres -c `
      "insert into public.backup_runs (status, archive_path, size_bytes, finished_at) values ('success', '$path', $size, now());" | Out-Null
  }
} catch {
  Write-Warning "Trace backup_runs impossible : $_"
}

Write-Host "OK Sauvegarde : $zip"
