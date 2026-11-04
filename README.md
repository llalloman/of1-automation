# OF1 Automation

Proyecto independiente de automatización de OF1 Solutions.

Este stack coordina n8n, un PostgreSQL exclusivo de n8n y el gateway de
WhatsApp. No comparte la base de datos de FacturaOF1 y no debe leerla
directamente: toda información comercial, de firmas, clientes y auditoría se
consulta o registra mediante el API central.

El gateway usa `WHATSAPP_GATEWAY_TOKEN` para autenticar sus endpoints internos,
consulta al API antes de enviar mensajes del bot y usa Redis para distinguir
mensajes automáticos de mensajes escritos por un asesor.

## Servicios

- `redis`: marcadores temporales e idempotencia de mensajes.
- `postgres`: persistencia interna de n8n.
- `n8n`: workflows, webhooks y orquestación.
- `whatsapp-gateway`: sesión de WhatsApp y transporte de mensajes.

## Inicio local

```powershell
# Desde of1-automation/, con las variables de Automation en el .env principal:
docker compose --env-file ..\.env config --quiet
docker compose --env-file ..\.env up -d --build
docker compose --env-file ..\.env ps
```

El gateway queda limitado a `127.0.0.1`. En producción n8n debe publicarse
únicamente mediante un reverse proxy con HTTPS. La sesión QR se conserva en el
volumen `whatsapp_session`.
Si el volumen n8n ya existe, `N8N_ENCRYPTION_KEY` debe conservar su valor
original para mantener el acceso a las credenciales guardadas. El gateway
reporta `ready:false` hasta vincular la sesión WhatsApp por QR.

## Producción

1. Crear un `.env` fuera del control de versiones.
2. Usar una versión fijada de n8n, nunca `latest`.
3. Regenerar todos los tokens que hayan aparecido en backups históricos.
4. Configurar DNS, TLS y `N8N_WEBHOOK_URL` antes de activar workflows.
5. Levantar el stack y crear el usuario propietario de n8n desde su pantalla inicial.
6. Importar únicamente workflows revisados desde `n8n/workflows/`.
7. Vincular WhatsApp escaneando el QR y validar `/health`.
8. Probar inbound, clasificación, registro en FacturaOF1 y respuesta outbound.

## Límites

- n8n no es la fuente de verdad del ERP.
- No se permite acceso directo a la base de datos del ERP.
- No se deben almacenar secretos, sesiones ni payloads sensibles en Git.
- Las respuestas comerciales deben usar plantillas controladas.
