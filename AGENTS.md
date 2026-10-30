# OF1 Automation project

- Mantener este proyecto desacoplado de FacturaOF1.
- Consumir únicamente contratos HTTP autenticados del API central.
- No compartir base de datos, volúmenes ni secretos con el ERP.
- No versionar `.env`, sesiones de WhatsApp, tokens ni credenciales.
- Revisar y documentar cada workflow antes de activarlo.
- Usar imágenes Docker con versión fijada en producción.
