# Señal Vial — Aplicación Móvil Android (Flutter + Firebase)

Aplicación móvil Android desarrollada para el examen práctico del módulo **CS-430-0 — Desarrollo de Aplicaciones Móviles** en **CEDUC UCN** (TNS en Computación e Informática Mención Ciberseguridad).

- **Estudiante:** José Cortés (`josecortes17ke@gmail.com`)
- **Docente:** Iván Estrada Ríos
- **Fecha:** 29-12-2026
- **Versión:** `1.0.0+1`
- **Repositorio GitHub:** https://github.com/fanetoitgnaccio/senal-vial-mobile
- **GitHub Release:** https://github.com/fanetoitgnaccio/senal-vial-mobile/releases/tag/v1.0.0

---

## 1. Descripción y objetivo
**Señal Vial** centraliza la gestión en terreno de señaléticas viales. Permite a un técnico autenticado consultar activos en Cloud Firestore, crear nuevas señaléticas con código QR único (`SIG-XXXX`, sin datos personales), exportar o imprimir etiquetas QR, escanear códigos QR con la cámara real para abrir la ficha del activo, registrar inspecciones con estado de conservación controlado (`Bueno`, `Regular`, `Malo`), observaciones, recomendaciones y evidencia fotográfica real almacenada en Firebase Storage, y consultar el historial ordenado descendente.

## 2. Alcance implementado y no implementado

### Implementado (MVP obligatorio)
- **RF-28:** Autenticación con Firebase Auth (inicio/cierre de sesión, validaciones, mensajes claros y guard de rutas privadas).
- **RF-29:** Listado de señaléticas desde Cloud Firestore con estados de carga, vacío, error con reintento, búsqueda y filtros por estado.
- **RF-30:** Creación de señalética desde terreno con validación de campos y código QR único sugerido automáticamente.
- **RF-31 / RF-32:** Captura fotográfica real con cámara (`image_picker`), vista previa y carga a Firebase Storage con metadatos.
- **RF-33 / RF-43:** Escáner QR con cámara real (`mobile_scanner`), control anti-duplicado, linterna, cambio de cámara y manejo de permisos.
- **RF-34:** Registro de inspecciones vinculadas a una señalética y al técnico autenticado (`tecnicoUid` y `tecnicoEmail`).
- **RF-35:** Selector controlado del estado de conservación (`Bueno`, `Regular`, `Malo`) con actualización atómica en `senaleticas` (`WriteBatch`).
- **RF-37:** Observaciones técnicas obligatorias y recomendaciones opcionales.
- **RF-41:** Generación de QR único técnico (`SIG-XXXX`) sin datos personales.
- **RF-42:** Descarga/compartido de etiqueta QR en PNG (`share_plus`) e impresión/guardado PDF (`pdf` + `printing`).
- **RF-44:** Apertura automática de la Ficha de señalética al escanear un QR válido.
- **RF-45:** Historial de inspecciones por señalética ordenado de más reciente a más antigua con vista ampliable de fotografías.

### No implementado (fuera de alcance del MVP)
- Modo offline completo / cola de sincronización en segundo plano.
- Panel web administrativo ni reportería BI.
- Publicación pagada en Google Play Store (se prepara APK release y AAB firmado).
- Captura simulada desde galería como sustituto de la cámara real.

## 3. Tecnologías, versiones y dependencias principales
- **Flutter:** `3.47.7` (canal `stable`)
- **Dart:** `3.13.5`
- **Android SDK:** `minSdk 23`, JDK 17/25 (Android Studio JBR)

| Paquete | Uso principal | Justificación |
|---|---|---|
| `provider` | Gestión de estado | Centraliza `AuthController`, `SenaleticaController` e `InspeccionController` fuera de las vistas. |
| `firebase_core` | Inicialización Firebase | Base requerida por los servicios de nube. |
| `firebase_auth` | Autenticación (`RF-28`) | Sesiones seguras por correo/contraseña. |
| `cloud_firestore` | Persistencia NoSQL | Colecciones `senaleticas`, `inspecciones`, `usuarios` y batches atómicos. |
| `firebase_storage` | Evidencia fotográfica (`RF-32`) | Almacenamiento seguro de imágenes comprimidas en la nube. |
| `mobile_scanner` | Escáner QR (`RF-33/43`) | Lectura QR en vivo con cámara real Android (CameraX/MLKit). |
| `image_picker` | Cámara fotográfica (`RF-31`) | Captura real con compresión (`maxWidth: 1600`, `imageQuality: 80`). |
| `qr_flutter` | Generación QR (`RF-41`) | Renderizado vectorial de QR de alta corrección de errores (`H`). |
| `share_plus` | Exportación PNG (`RF-42`) | Compartir o guardar etiqueta QR como imagen. |
| `pdf` + `printing` | Exportación PDF (`RF-42`) | Generación e impresión física de etiquetas QR. |
| `permission_handler` | Permisos Android | Gestión explícita de cámara y enlace a Ajustes si se deniega. |
| `path_provider` | Archivos temporales | Almacenamiento temporal del PNG generado antes de compartir. |
| `intl` | Formateo de fechas | Presentación legible `dd/MM/yyyy HH:mm`. |

## 4. Requisitos previos, configuración de Firebase y ejecución

### Requisitos previos
- Flutter `3.47.x` o compatible.
- Android Studio / Android SDK con `platform-tools` y emulador o dispositivo físico con cámara real.
- Cuenta y proyecto en [Firebase Console](https://console.firebase.google.com/).

### Configuración local de Firebase (sin exponer secretos en Git)
1. Clonar el repositorio:
   ```powershell
   git clone <URL_DE_TU_REPOSITORIO>
   cd senal-vial-mobile
   ```
2. Instalar dependencias:
   ```powershell
   flutter pub get
   ```
3. En Firebase Console, registrar la app Android con package name:
   `cl.ceduc.senalvial.senal_vial_mobile`
4. Habilitar los servicios:
   - **Authentication** → Método *Correo electrónico/Contraseña* (crear al menos una cuenta de técnico).
   - **Cloud Firestore** → Crear base de datos y desplegar `firestore.rules` e índices de `firestore.indexes.json`.
   - **Firebase Storage** → Activar bucket y desplegar `storage.rules`.
5. Descargar `google-services.json` y colocarlo en:
   `android/app/google-services.json` *(ignorado por `.gitignore`)*.
   Para referencia de estructura ver `android/app/google-services.json.example`.
6. En `android/settings.gradle.kts`, si aplicas el plugin `com.google.gms.google-services`, agrega:
   `id("com.google.gms.google-services") version "4.4.4" apply false`
7. Ejecutar pruebas y app en dispositivo físico o emulador con cámara funcional:
   ```powershell
   flutter analyze
   flutter test
   flutter run
   ```

## 5. Modelo de datos en Firestore y estructura de Storage

### Colecciones Cloud Firestore
- `senaleticas`: `id`, `codigoQR`, `nombre`, `tipo`, `descripcion`, `ubicacionTexto`, `estadoActual` (`Bueno`/`Regular`/`Malo`), `fechaInstalacion`, `activa`, `createdByUid`, `createdByEmail`, `createdAt`, `updatedAt`.
- `inspecciones`: `id`, `senaleticaId`, `tecnicoUid`, `tecnicoEmail`, `fechaHora`, `estadoConservacion`, `observacion`, `recomendacion`, `fotoPath`, `fotoUrl`, `latitud`, `longitud`.
- `usuarios` *(opcional)*: `uid`, `nombre`, `rol`, `activo` *(nunca almacena contraseñas)*.

### Ruta en Firebase Storage
```text
inspecciones/{senaleticaId}/{inspeccionId}.jpg
```

## 6. Reglas de seguridad y permisos requeridos
- **Reglas Firebase:** Versionadas en [`firestore.rules`](firestore.rules), [`storage.rules`](storage.rules) y [`firestore.indexes.json`](firestore.indexes.json). Exigen usuario autenticado (`request.auth != null`), validan taxonomías controladas, limitan fotos a ≤ 5 MB y bloquean borrado destructivo desde cliente.
- **Permisos Android (`AndroidManifest.xml`):**
  - `INTERNET` y `ACCESS_NETWORK_STATE` (Firebase).
  - `CAMERA` (escáner QR y captura fotográfica real).
- **Higiene de secretos:** `.gitignore` bloquea `android/key.properties`, `*.jks`, `*.keystore`, `android/app/google-services.json`, `lib/firebase_options.dart`, `.env`, `*.apk` y `*.aab`.

## 7. Capturas de pantalla y flujo de uso
**Flujo:** Login → Menú técnico → (Escanear QR | Listado | Nueva señalética) → Ficha de señalética → (Ver/Bajar/Imprimir QR | Registrar inspección con cámara real) → Confirmación → Historial descendente.

> **Nota de autenticidad:** Los activos gráficos de tienda (`app_icon_512.png`, `feature_graphic_1024x500.png`) están en `assets/store_listing/`. Las **capturas de pantalla reales** deben tomarse directamente desde el dispositivo Android o emulador ejecutando la app conectada a Firebase (ver `docs/store-listing.md`).

## 8. Instrucciones de compilación APK y AAB firmado (sin revelar secretos)

1. Crear tu keystore local **fuera del repositorio**:
   ```powershell
   keytool -genkey -v -keystore "$env:USERPROFILE\senal-vial-upload.jks" `
     -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```
2. Copiar `android/key.properties.example` como `android/key.properties` *(ignorado por Git)* y completar:
   ```properties
   storePassword=TU_PASSWORD_STORE
   keyPassword=TU_PASSWORD_KEY
   keyAlias=upload
   storeFile=C:/ruta/fuera/del/repo/senal-vial-upload.jks
   ```
3. Compilar:
   ```powershell
   # APK Release (para GitHub Release)
   flutter build apk --release
   # Salida: build/app/outputs/flutter-apk/app-release.apk

   # AAB Firmado (entrega institucional)
   flutter build appbundle --release
   # Salida: build/app/outputs/bundle/release/app-release.aab
   ```
4. Verificar firma del AAB (sin mostrar contraseñas):
   ```powershell
   keytool -printcert -jarfile build\app\outputs\bundle\release\app-release.aab
   ```

## 9. Documentación SDD y evidencias
- [`specs/`](specs/) — Artefactos SDD `00-context.md` a `08-release.md`.
- [`docs/declaracion-autoria.md`](docs/declaracion-autoria.md) — Declaración de autoría y uso de herramientas de IA.
- [`docs/fichas-hitos.md`](docs/fichas-hitos.md) — Fichas de evidencia Hito 1 a Hito 5.
- [`docs/matriz-pruebas.md`](docs/matriz-pruebas.md) — Matriz de pruebas TC-01 a TC-12.
- [`docs/store-listing.md`](docs/store-listing.md) — Textos y guía de material comercial Google Play.
- [`docs/guion-video.md`](docs/guion-video.md) — Guion del video demostrativo obligatorio (4–7 min).
- [`docs/defensa-individual.md`](docs/defensa-individual.md) — Guía de defensa individual (10–12 min).
- [`docs/checklist-final.md`](docs/checklist-final.md) — Lista de cotejo final del estudiante.
- [`CHANGELOG.md`](CHANGELOG.md) — Historial de versiones.

## 10. Declaración de recursos externos y herramientas de IA
El detalle completo se encuentra en [`docs/declaracion-autoria.md`](docs/declaracion-autoria.md). Se utilizaron exclusivamente paquetes open-source de `pub.dev` (licencias MIT/BSD/Apache-2.0) y asistencia de IA declarada y revisada integralmente por el estudiante.
