param(
    [string]$EnvFile = (Join-Path $PSScriptRoot '..\.env')
)

$ErrorActionPreference = 'Stop'

if (-not (Test-Path -LiteralPath $EnvFile)) {
    throw "No existe el archivo de entorno: $EnvFile"
}

$required = @(
    'N8N_IMAGE', 'N8N_HOST', 'N8N_EDITOR_BASE_URL', 'N8N_WEBHOOK_URL',
    'N8N_ENCRYPTION_KEY', 'POSTGRES_USER', 'POSTGRES_PASSWORD', 'POSTGRES_DB',
    'FACTURAOF1_API_URL', 'FACTURAOF1_API_TOKEN', 'AUTOMATION_API_TOKEN',
    'WHATSAPP_GATEWAY_TOKEN'
)

$values = @{}
foreach ($line in Get-Content -LiteralPath $EnvFile) {
    if ($line -match '^\s*([A-Za-z_][A-Za-z0-9_]*)=(.*)$') {
        $values[$Matches[1]] = $Matches[2].Trim().Trim('"')
    }
}

$missing = @($required | Where-Object { -not $values.ContainsKey($_) -or [string]::IsNullOrWhiteSpace($values[$_]) })
if ($missing.Count -gt 0) {
    throw "Faltan variables requeridas: $($missing -join ', ')"
}

if ($values['N8N_IMAGE'] -match ':latest$') {
    Write-Warning 'N8N_IMAGE usa latest. Para producción debe fijarse una versión exacta.'
}

if ($values['N8N_ENCRYPTION_KEY'].Length -lt 32) {
    throw 'N8N_ENCRYPTION_KEY debe tener al menos 32 caracteres y mantenerse persistente.'
}

Write-Host "Configuración válida: $EnvFile"
Write-Host "Imagen n8n: $($values['N8N_IMAGE'])"
Write-Host 'Secretos presentes: sí (valores no mostrados).'
