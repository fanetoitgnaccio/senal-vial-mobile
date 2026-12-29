# 03 — Arquitectura y Decisiones Técnicas

## 1. Visión general
La aplicación **Señal Vial** sigue una **arquitectura por capas orientada a features** (Feature-first Clean Architecture simplificada), adecuada para mantenimiento, trazabilidad SDD y pruebas unitarias/widgets.

```mermaid
flowchart TD
    UI["Presentacion (Screens & Widgets)\nfeatures/auth, home, senaleticas, qr_scanner, inspecciones"]
    STATE["Gestion de Estado (ChangeNotifier / Provider)"]
    REPO["Repositorios (data/repositories)\nAuthRepo | SenaleticaRepo | InspeccionRepo | StorageRepo"]
    SVC["Servicios (data/services)\nFirebaseBootstrap | QrExportService"]
    FB_AUTH["Firebase Authentication"]
    FB_DB["Cloud Firestore"]
    FB_ST["Firebase Storage"]
    HW["Hardware del Dispositivo\nCamara (mobile_scanner / image_picker)"]

    UI --> STATE
    STATE --> REPO
    UI --> SVC
    UI --> HW
    REPO --> FB_AUTH
    REPO --> FB_DB
    REPO --> FB_ST
```

## 2. Stack Tecnológico y Dependencias
| Tecnología / Paquete | Rol en el sistema | Justificación |
|---|---|---|
| **Flutter 3.47.7 / Dart 3.13.5** | UI y lógica de negocio Android | Requisito del módulo CS-430-0; compilación nativa ARM y null-safety estricto. |
| `provider` | Gestión de estado desacoplada | Liviano, estándar en Flutter, permite centralizar autenticación y carga de señaléticas/inspecciones fuera de los widgets. |
| `firebase_core` | Inicialización de Firebase | Base requerida por Auth, Firestore y Storage. |
| `firebase_auth` | Autenticación de técnicos (`RF-28`) | Sesiones persistentes, correo/contraseña y cierre seguro. |
| `cloud_firestore` | Base de datos NoSQL (`RF-29/30/34/35/37/44/45`) | Colecciones `senaleticas`, `inspecciones`, `usuarios`; consultas filtradas e índices compuestos. |
| `firebase_storage` | Almacenamiento de evidencias fotográficas (`RF-32`) | Rutas predecibles `inspecciones/{senaleticaId}/{inspeccionId}.jpg` y URL de descarga controlada. |
| `mobile_scanner` | Escáner QR con cámara real (`RF-33/43`) | Rendimiento nativo CameraX/MLKit en Android, control de permisos y eventos en streaming. |
| `image_picker` | Captura fotográfica real (`RF-31`) | Abre la cámara nativa Android, permite compresión directa (`maxWidth: 1600`, `imageQuality: 80`). |
| `qr_flutter` | Generación de QR vectorial (`RF-41`) | Renderizado nítido en pantalla y exportación a imagen PNG (`QrPainter`). |
| `share_plus` | Compartir/guardar PNG de etiqueta QR (`RF-42`) | Integración nativa con el menú de compartir/guardar del sistema Android. |
| `pdf` + `printing` | Exportación e impresión PDF del QR (`RF-42`) | Permite imprimir directamente la etiqueta de la señalética o guardarla como PDF. |
| `permission_handler` | Gestión explícita de permisos de cámara | Permite detectar `denied` y `permanentlyDenied` y ofrecer acceso directo a Ajustes (`openAppSettings`). |
| `path_provider` | Almacenamiento temporal de PNG exportado | Necesario para escribir la etiqueta QR antes de compartirla. |
| `intl` | Formateo de fechas en español | Presentación legible (`dd/MM/yyyy HH:mm`). |

## 3. Estructura de Carpetas
```text
senal-vial-mobile/
├── lib/
│   ├── main.dart                     # Entry point, Firebase init y Provider tree
│   ├── firebase_options.example.dart # Plantilla sin credenciales reales
│   ├── app/
│   │   ├── app.dart                  # MaterialApp, rutas y guard de autenticacion
│   │   ├── routes.dart               # Constantes de rutas y generador
│   │   └── theme.dart                # Identidad corporativa Señal Vial (Material 3)
│   ├── data/
│   │   ├── models/                   # Senaletica, Inspeccion, EstadoConservacion, TipoSenaletica
│   │   ├── repositories/             # AuthRepository, SenaleticaRepository, InspeccionRepository, StorageRepository
│   │   └── services/                 # FirebaseBootstrap, QrExportService
│   ├── features/
│   │   ├── auth/                     # AuthController, LoginScreen
│   │   ├── home/                     # HomeScreen (menu tecnico)
│   │   ├── senaleticas/              # SenaleticaController, List, Create, Detail, QrView
│   │   ├── qr_scanner/               # QrScannerScreen (camara real + debounce)
│   │   └── inspecciones/             # InspeccionController, FormScreen, ConfirmacionScreen, HistorialWidget
│   └── shared/
│       ├── utils/                    # Validators, ErrorMapper, DateFormatter
│       └── widgets/                  # BrandLogo, StatusBadge, StateViews, PrimaryButton
├── android/                          # Configuracion Android, permisos y firma release
├── specs/                            # Documentacion SDD (00 a 08)
├── docs/                             # Evidencias, matriz, hitos, autoria IA, store listing
├── assets/
│   ├── branding/                     # Logotipo Señal Vial
│   └── store_listing/                # Icono 512x512, Feature Graphic 1024x500
├── test/                             # Pruebas unitarias y de widgets
├── firestore.rules                   # Reglas de seguridad Firestore
├── firestore.indexes.json            # Indices compuestos
├── storage.rules                     # Reglas de seguridad Storage
├── firebase.json                     # Configuracion Firebase
├── README.md
└── CHANGELOG.md
```

## 4. Navegación y Protección de Rutas
| Ruta | Acceso | Pantalla |
|---|---|---|
| `/login` | Pública | `LoginScreen` |
| `/home` | Protegida | `HomeScreen` (Menú técnico) |
| `/senaleticas` | Protegida | `SenaleticasListScreen` |
| `/senaleticas/crear` | Protegida | `CrearSenaleticaScreen` |
| `/senaleticas/detalle` | Protegida | `SenaleticaDetailScreen` (recibe `senaleticaId` o `Senaletica`) |
| `/senaleticas/qr` | Protegida | `SenaleticaQrScreen` |
| `/scanner` | Protegida | `QrScannerScreen` |
| `/inspecciones/crear` | Protegida | `CrearInspeccionScreen` (recibe `Senaletica`) |
| `/inspecciones/confirmacion` | Protegida | `InspeccionConfirmacionScreen` |

**Estrategia de protección (`RF-28`):**
- `AppRouter` valida `authController.isAuthenticated` en cada ruta protegida; si el usuario no tiene sesión, retorna `LoginScreen`.
- Además, la raíz de `SenalVialApp` escucha `authStateChanges()`: al cerrar sesión o expirar el token, limpia el stack de navegación y muestra `/login`.

## 5. Decisiones Técnicas Clave
1. **Atomicidad en inspecciones (`RF-34` + `RF-35`):** Se utiliza `WriteBatch` en Firestore para crear el documento en `inspecciones` y actualizar `estadoActual` + `updatedAt` en `senaleticas` dentro de una misma transacción lógica.
2. **Prevención de duplicados:** Todos los formularios mantienen un flag `isSubmitting` que deshabilita botones mientras el request está activo. El escáner QR usa `_isProcessing` + cooldown de 2 segundos para evitar disparos repetidos.
3. **Resolución de Firebase sin secretos en Git:** `FirebaseBootstrap` intenta inicializar Firebase usando `DefaultFirebaseOptions` o el `google-services.json` local del entorno; si no está configurado aún, muestra una pantalla informativa de configuración en lugar de crashear silenciosamente. No se incluye ninguna credencial real en el repositorio público.
4. **Identificador QR limpio (`RNF-08`):** El QR almacena únicamente `SIG-XXXX` (sin nombres, correos, RUT ni UID).
5. **Compresión de fotografías (`RNF-07`):** `image_picker` captura a `maxWidth: 1600`, `maxHeight: 1600`, `imageQuality: 80` y sube con `metadata` (`contentType: 'image/jpeg'`, `senaleticaId`, `inspeccionId`, `tecnicoUid`).
