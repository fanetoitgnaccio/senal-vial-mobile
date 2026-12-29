# Changelog — Señal Vial

Todos los cambios relevantes de este proyecto se documentan en este archivo siguiendo [Keep a Changelog](https://keepachangelog.com/es-ES/1.0.0/) y versionado semántico.

## [1.0.0] - 2026-12-29
### Added
- Estructura modular por capas y features (`app/`, `data/`, `features/`, `shared/`).
- Documentación SDD completa en `specs/00-context.md` a `specs/08-release.md`.
- Reglas de seguridad `firestore.rules`, `storage.rules` e índices compuestos `firestore.indexes.json`.
- **RF-28:** Autenticación de técnicos con Firebase Auth y guard de rutas protegidas.
- **RF-29:** Listado de señaléticas desde Firestore con búsqueda, filtros por estado y manejo de carga/vacío/error.
- **RF-30:** Formulario validado de alta de señalética desde terreno con sugerencia correlativa `SIG-XXXX`.
- **RF-41 / RF-42:** Generación de QR único sin datos personales, exportación PNG (`share_plus`) e impresión/PDF (`pdf` + `printing`).
- **RF-33 / RF-43 / RF-44:** Escáner QR con cámara real (`mobile_scanner`), control anti-duplicado, linterna y manejo de permiso denegado.
- **RF-31 / RF-32 / RF-34 / RF-35 / RF-37:** Formulario de inspección con cámara real (`image_picker`), carga a Firebase Storage, selector controlado (`Bueno`, `Regular`, `Malo`) y actualización atómica (`WriteBatch`).
- **RF-45:** Historial de inspecciones por señalética ordenado de más reciente a más antigua con vista ampliable de fotografías.
- Identidad visual corporativa **Señal Vial** (`app_icon_512.png`, `feature_graphic_1024x500.png` y launcher icons mipmap).
- Pruebas unitarias y de widgets en `test/`.
- Documentación de entrega: autoría IA, fichas de hitos, matriz de pruebas, store listing, guion de video, defensa individual y checklist final.

### Security
- Configuración de `.gitignore` para bloquear `key.properties`, `*.jks`, `*.keystore`, `google-services.json`, `firebase_options.dart`, `*.apk` y `*.aab`.
- Plantillas sin secretos: `android/key.properties.example`, `android/app/google-services.json.example` y `lib/firebase_options.example.dart`.
