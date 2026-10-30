param(
    [string]$EnvFile = (Join-Path $PSScriptRoot '..\.env'),
    [string]$OutputDir = (Join-Path $PSScriptRoot '..\backups')
)

$ErrorActionPreference = 'Stop'

& (Join-Path $PSScriptRoot 'validate-env.ps1') -EnvFile $EnvFile
New-Item -ItemType Directory -Force -Path $OutputDir | Out-Null
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$output = Join-Path $OutputDir "n8n-workflows-$stamp.json"

Push-Location (Split-Path -Parent $PSScriptRoot)
try {
    docker compose --env-file $EnvFile exec -T n8n n8n export:workflow --all --pretty | Set-Content -LiteralPath $output -Encoding utf8
    if ($LASTEXITCODE -ne 0) { throw 'Falló el backup de workflows n8n.' }
    Write-Host "Backup creado: $output"
    Write-Warning 'El backup puede contener referencias sensibles. Protegerlo fuera de Git.'
}
finally {
    Pop-Location
}
