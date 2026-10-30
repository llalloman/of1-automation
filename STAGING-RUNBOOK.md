# Automation staging runbook

Este procedimiento valida Automation sin habilitar entrega contra producción.

## Preparación

1. Copiar `.env.example` a `.env`.
2. Usar `N8N_HOST` y `N8N_WEBHOOK_URL` del ambiente de staging.
3. Usar tokens del API de staging, nunca tokens productivos.
4. Ejecutar `scripts/validate-env.ps1`.
5. Ejecutar `docker compose --env-file .env config --quiet`.

## Ejecución

```powershell
docker compose --env-file .env up -d --build
docker compose --env-file .env ps
docker compose --env-file .env logs --tail=100 n8n whatsapp-gateway
```

Crear el usuario propietario de n8n desde la interfaz y configurar la
credencial HTTP Header Auth para `X-Automation-Token` sin guardar el valor en
los JSON versionados.

Importar un workflow solamente después de revisarlo:

```powershell
.\scripts\import-workflow.ps1 -Workflow 01_whatsapp_inbound_hardened.template.json -DryRun
.\scripts\import-workflow.ps1 -Workflow 01_whatsapp_inbound_hardened.template.json
```

## Criterios de aprobación

- `/health` del gateway responde correctamente.
- El gateway recibe la sesión WhatsApp y conserva el QR en el volumen.
- Un webhook de prueba llega a n8n.
- n8n registra un evento idempotente en el API de staging.
- Un reintento con la misma clave no duplica el evento.
- Un fallo produce retry y luego dead-letter según el contrato.
- No se ejecutan cambios fiscales, pagos ni estados críticos automáticamente.

## Backup y apagado

```powershell
.\scripts\backup-n8n.ps1
docker compose --env-file .env down
```

No usar `down -v` durante pruebas o diagnóstico.
