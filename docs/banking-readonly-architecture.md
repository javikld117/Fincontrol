# Arquitectura bancaria de solo lectura

Estado: preparación para una fase futura. No hay integración activa, claves, URLs bancarias ni conexiones a CaixaBank, Revolut o Enable Banking en este cambio.

## Límite de dominio

El dominio financiero web debe consumir una interfaz interna de proveedor que solo exponga lectura de cuentas y movimientos. No se deben incluir métodos de transferencias, pagos, beneficiarios ni modificación de cuentas. Un adaptador Enable Banking futuro implementaría esa interfaz, manteniendo el SDK y las credenciales en el backend.

## Flujo futuro

1. El usuario inicia consentimiento para CaixaBank o Revolut mediante una sesión de autorización de Enable Banking.
2. El backend guarda los tokens cifrados en un gestor de secretos, con acceso limitado al adaptador y caducidad registrada.
3. El adaptador consulta cuentas, saldos y movimientos, normaliza moneda, fechas e identificadores y entrega solo lectura al dominio.
4. El usuario puede revocar el consentimiento; el backend elimina tokens y detiene la sincronización.
5. La UI presenta conexión, fecha de última sincronización y errores sin exponer tokens.

## Controles de implementación posterior

- Permisos OAuth mínimos y solo lectura; no solicitar scopes de pago.
- Secretos y callback OAuth solo en backend HTTPS; nunca en JavaScript, localStorage ni el cliente móvil.
- Separar datos bancarios importados de los movimientos manuales y evitar duplicados mediante identificadores estables del proveedor.
- Auditar accesos y respetar los límites de retención y consentimiento.
- Mantener la demo con almacenamiento local aislado y sin solicitudes de red.
