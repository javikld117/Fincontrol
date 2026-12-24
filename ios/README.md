# FinControl para iPhone

Aplicación nativa en SwiftUI (iOS 17 o posterior) para los movimientos financieros de FinControl. Todos los importes se muestran en euros con formato `es-ES`.

## Ejecutar

1. Abre `ios/FinControl.xcodeproj` con Xcode 16 o posterior.
2. Elige un simulador iOS 17+ y ejecuta el esquema compartido **FinControl**.
3. En el inicio, elige **Probar la app en modo demo** o configura tu propio servidor HTTPS.
4. Para conectar una cuenta, inicia sesión con contraseña y confirma el código TOTP.

No hay una dirección de servidor predeterminada. La app solo acepta URLs HTTPS. El modo demo no hace solicitudes de red y guarda sus datos ficticios localmente en ese iPhone.

## Datos y guardado

- La autenticación usa `POST /api/auth/login/step1` con `username/password` y luego `POST /api/auth/login/step2` con `username/code`. El backend entrega la cookie de sesión HttpOnly; las solicitudes posteriores usan esa cookie.
- La sesión se restaura con `GET /api/auth/status`.
- El año se carga mediante `GET /api/transactions?ano=YYYY`; `ano` se codifica como parámetro de consulta.
- Los cambios se guardan mediante `POST /api/transactions/sync?ano=YYYY`, que compara el snapshot cargado y devuelve HTTP 409 si el servidor cambió desde entonces. Así la app conserva ediciones locales y evita sustituir un año con una copia obsoleta.
- Vaciar un año requiere confirmación explícita desde la app y del endpoint. La app no usa el antiguo guardado de reemplazo masivo.

## Pruebas y compilación

El esquema incluye pruebas XCTest de saldo, autenticación, formato HTTPS y solicitudes de movimientos. GitHub Actions compila y ejecuta las pruebas en un simulador iOS usando macOS y `CODE_SIGNING_ALLOWED=NO`. No se configura publicación en App Store ni se requieren credenciales de Apple.
