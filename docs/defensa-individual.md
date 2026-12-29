# Guía de Defensa Individual (10 a 12 minutos)

## Distribución sugerida
| Tiempo | Actividad | Puntos clave a mencionar |
|---|---|---|
| 2 min | Presentación del producto, usuarios, alcance y requerimientos | Problema real de señaléticas viales, RF-28 a RF-45 y exclusiones (sin offline completo). |
| 3 min | Demostración de login, listado y persistencia Firebase | Firebase Auth, guard de rutas (`AppRouter`), colecciones `senaleticas`/`inspecciones` y `firestore.rules`. |
| 3 min | Demostración QR, inspección y cámara real | Generación sin datos personales (`SIG-XXXX`), debounce en `QrScannerScreen`, `image_picker` con cámara real y `WriteBatch` atómico + Storage. |
| 2 min | Explicación de SDD, trazabilidad, Git y arquitectura | Carpeta `specs/` (00–08), separación `app/data/features/shared`, commits incrementales. |
| 2 min | Demostración APK, GitHub Release, AAB y material Play | Tag `v1.0.0`, `app-release.apk`, `app-release.aab` firmado fuera de Git, `app_icon_512.png` y `feature_graphic_1024x500.png`. |

## Posibles cambios breves en vivo solicitados por el docente
Para verificar comprensión real del código, ubica de antemano estos archivos:
1. **Cambiar validación mínima de observación o código QR:**
   `lib/shared/utils/validators.dart` (`codigoQrRegex`, `observacion()`).
2. **Agregar o renombrar un estado de conservación o tipo de señalética:**
   `lib/data/models/estado_conservacion.dart` o `lib/data/models/tipo_senaletica.dart` (y recordar actualizar `firestore.rules`).
3. **Ajustar cooldown anti-lectura repetida del QR:**
   `lib/features/qr_scanner/qr_scanner_screen.dart` (`Duration(seconds: 3)`).
4. **Cambiar calidad/tamaño máximo de la foto capturada:**
   `lib/features/inspecciones/presentation/crear_inspeccion_screen.dart` (`maxWidth`, `imageQuality`).
5. **Agregar un campo adicional al formulario de señalética:**
   `lib/data/models/senaletica.dart` + `lib/features/senaleticas/presentation/crear_senaletica_screen.dart` + `senaletica_repository.dart`.
