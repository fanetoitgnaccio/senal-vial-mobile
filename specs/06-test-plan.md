# 06 — Plan de Pruebas y Matriz Mínima

## 1. Estrategia de Pruebas
1. **Pruebas unitarias y de widgets automatizadas (`test/`):**
   - Serialización/deserialización null-safe de `Senaletica` e `Inspeccion`.
   - Validadores de formularios (email, contraseña, código QR `SIG-XXXX`, observaciones, estados).
   - `ErrorMapper` para mensajes comprensibles de Firebase Auth/Firestore/Storage.
   - Pruebas de widgets clave (`StatusBadge`, `BrandLogo`, `LoginScreen` validación, `EmptyView` / `ErrorView`).
2. **Pruebas funcionales en dispositivo Android / emulador con cámara real:**
   - Autenticación real contra Firebase Auth.
   - Lectura/escritura real en Cloud Firestore y Storage.
   - Captura fotográfica real y lectura QR real con cámara física.
   - Instalación y prueba del APK release (`app-release.apk`).

## 2. Datos de Prueba Sugeridos
- **Usuario técnico:** `tecnico.pruebas@senalvial.cl` (creado en Firebase Auth; contraseña solo local, nunca en Git).
- **Señalética 1:** `SIG-0001` — "Pare Intersección Norte", tipo `Reglamentaria`, ubicación "Av. Principal esq. Calle 3", estado `Bueno`.
- **Señalética 2:** `SIG-0002` — "Curva Peligrosa Km 12", tipo `Preventiva`, ubicación "Ruta 41 Km 12", estado `Regular`.
- **QR desconocido:** `QR-INEXISTENTE-999` (para validar TC-06).

## 3. Casos de Prueba (TC-01 a TC-12)

| ID | Escenario | Resultado esperado | Estado | Evidencia / Notas |
|---|---|---|---|---|
| **TC-01** | Login con credenciales válidas | Acceso a `/home` y sesión activa en Firebase Auth. | Pendiente de ejecución en dispositivo con Firebase | Validado flujo en `AuthController` y `LoginScreen`. |
| **TC-02** | Login con contraseña incorrecta | Mensaje de error claro en español; no se inicia sesión. | Pendiente de ejecución en dispositivo con Firebase | `ErrorMapper` mapea `invalid-credential` / `wrong-password`. |
| **TC-03** | Abrir pantalla privada sin sesión | Redirección automática a `/login` o bloqueo de acceso. | Implementado y cubierto en test | `AppRouter` valida `isAuthenticated`. |
| **TC-04a** | Consultar señaléticas | Listado de documentos reales desde Firestore con estado carga/vacío/error. | Pendiente de ejecución en dispositivo con Firebase | `SenaleticasListScreen` + `SenaleticaRepository`. |
| **TC-04b** | Generar QR | Generación de QR único (`SIG-XXXX`) desde la app sin datos personales. | Implementado y listo para prueba | `SenaleticaQrScreen` con `QrImageView` y `QrExportService`. |
| **TC-05** | Escanear QR registrado | Se abre la ficha del activo correcto y se evita lectura repetida. | Pendiente de prueba con cámara real | `QrScannerScreen` con `mobile_scanner` + debounce. |
| **TC-06** | Escanear QR desconocido | Se informa claramente que no existe o no está activo. | Pendiente de prueba con cámara real | Mensaje en overlay inferior + botón reintentar. |
| **TC-07** | Denegar permiso de cámara | La app informa el motivo y permite reintentar o abrir Ajustes sin bloquearse. | Pendiente de prueba en dispositivo | `permission_handler` en escáner e inspección. |
| **TC-08** | Capturar fotografía | Se abre cámara real, se captura imagen y se muestra vista previa. | Pendiente de prueba con cámara real | `image_picker` con `ImageSource.camera`. |
| **TC-09** | Guardar inspección y fotografía | Documento en `inspecciones`, actualización de `estadoActual` en `senaleticas` y archivo en Storage. | Pendiente de prueba con Firebase real | `WriteBatch` + `StorageRepository`. |
| **TC-10** | Consultar historial | Se muestran inspecciones del activo seleccionado ordenadas descendente. | Pendiente de prueba con Firebase real | Query filtrada por `senaleticaId` ordenada por `fechaHora DESC`. |
| **TC-11** | Fallo de red al guardar | Se informa error comprensible; no se comunica éxito falso; permite reintentar. | Pendiente de prueba (modo avión) | `try/catch` en repositorios + `ErrorMapper`. |
| **TC-12** | Instalar APK release | La app instala, inicia y ejecuta el flujo principal sin errores. | Pendiente de build y prueba física | Compilación verificada en `08-release.md`. |

## 4. Registro de Defectos Resueltos
*Se actualizará durante las pruebas en dispositivo físico o emulador.*
