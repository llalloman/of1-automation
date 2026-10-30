param(
    [Parameter(Mandatory = $true)]
    [string]$Workflow,
    [string]$EnvFile = (Join-Path $PSScriptRoot '..\.env'),
    [switch]$DryRun
)

$ErrorActionPreference = 'Stop'

$projectRoot = Split-Path -Parent $PSScriptRoot
$workflowPath = Join-Path $projectRoot "n8n\workflows\$Workflow"
if (-not (Test-Path -LiteralPath $workflowPath)) {
    throw "No existe el workflow: $workflowPath"
}

& (Join-Path $PSScriptRoot 'validate-env.ps1') -EnvFile $EnvFile
if ($DryRun) {
    Write-Host "Dry-run correcto. Se importaría: $Workflow"
    exit 0
}

Push-Location $projectRoot
try {
    docker compose --env-file $EnvFile exec -T n8n n8n import:workflow --input="/opt/of1/workflows/$Workflow"
    if ($LASTEXITCODE -ne 0) { throw "Falló la importación de $Workflow" }
}
finally {
    Pop-Location
}
