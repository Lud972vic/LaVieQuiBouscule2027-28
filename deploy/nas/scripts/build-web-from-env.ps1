$ErrorActionPreference = "Stop"
$repo = "C:\Users\Lud972vic\Documents\LaVieQuiBouscule"
$envFile = Join-Path $repo "deploy\nas\supabase\.env"
$line = Get-Content $envFile | Where-Object { $_ -match '^SUPABASE_PUBLISHABLE_KEY=' } | Select-Object -First 1
if (-not $line) { throw "SUPABASE_PUBLISHABLE_KEY introuvable dans .env" }
$key = ($line -split '=', 2)[1]
if (-not $key.StartsWith("sb_publishable_")) { throw "La clé lue n'est pas une clé publishable." }
& (Join-Path $repo "deploy\nas\scripts\build-web.ps1") `
    -SupabaseUrl "https://laviequibouscule.i234.me/sb" `
    -SupabaseAnonKey $key
