# Lance l'application en mode release pour juger la fluidité réelle.
#
#   powershell -ExecutionPolicy Bypass -File scripts/run-web-release.ps1
#
# Le mode debug (`flutter run` classique) utilise le compilateur DDC et
# paraît nettement plus lent sur le web. Ce script construit et sert la
# version release sur http://localhost:8081.

param(
  [int]$Port = 8081
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
Set-Location (Join-Path $root "app")

flutter run -d web-server --release --web-port $Port --web-hostname localhost
