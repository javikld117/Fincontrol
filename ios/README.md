# FinControl para iPhone

Aplicación nativa en SwiftUI que se conecta al backend FastAPI existente.

## Abrir

1. Abre `FinControl.xcodeproj` con Xcode 15 o posterior.
2. Selecciona un simulador o iPhone con iOS 17 o posterior.
3. Ejecuta el esquema **FinControl**.
4. En la pantalla inicial, configura la URL HTTPS del servidor FinControl.

## Funciones incluidas

- Inicio de sesión con contraseña y código TOTP.
- Resumen anual de ingresos, gastos y saldo.
- Consulta, creación y eliminación de movimientos.
- Guardado de cambios a través de la API actual.

La sesión usa la cookie HttpOnly emitida por el backend. El inicio de sesión depende de que el servidor esté accesible por HTTPS desde el dispositivo.
