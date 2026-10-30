$ErrorActionPreference = 'Stop'

$projectRoot = Split-Path -Parent $PSScriptRoot
$gatewayRoot = Join-Path $projectRoot 'whatsapp-gateway'
$envExample = Join-Path $projectRoot '.env.example'

Write-Host '== Automation environment contract ==' -ForegroundColor Cyan
& (Join-Path $PSScriptRoot 'validate-env.ps1') -EnvFile $envExample

Write-Host '== Automation compose config ==' -ForegroundColor Cyan
Push-Location $projectRoot
try {
    docker compose --env-file $envExample config --quiet
    if ($LASTEXITCODE -ne 0) { throw 'Compose de Automation inválido.' }
}
finally {
    Pop-Location
}

Write-Host '== WhatsApp gateway tests ==' -ForegroundColor Cyan
Push-Location $gatewayRoot
try {
    npm ci --ignore-scripts
    if ($LASTEXITCODE -ne 0) { throw 'No se pudieron instalar las dependencias del gateway.' }
    npm test
    if ($LASTEXITCODE -ne 0) { throw 'Fallaron las pruebas del gateway.' }
}
finally {
    Pop-Location
}

Write-Host 'Automation verification completed.' -ForegroundColor Green
