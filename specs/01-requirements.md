# 01 — Requerimientos Funcionales y No Funcionales

## 1. Requerimientos Funcionales (RF)

| ID | Requerimiento | Prioridad | Criterio de aceptación verificable |
|---|---|---|---|
| **RF-28** | Autenticar técnicos | Alta (Obligatorio) | El usuario puede iniciar y cerrar sesión con Firebase Auth (correo/contraseña). Las credenciales inválidas muestran un mensaje claro sin iniciar sesión. Todas las pantallas privadas redirigen al Login si no existe sesión activa. |
| **RF-29** | Consultar señaléticas | Alta (Obligatorio) | La pantalla de listado carga documentos reales desde la colección `senaleticas` de Cloud Firestore, muestra estado de carga, estado vacío y error con reintento, permite filtrar/buscar y abre la ficha de detalle al tocar un ítem. |
| **RF-30** | Crear señalética desde terreno | Alta (Obligatorio) | Formulario validado (código único opcional/autogenerado `SIG-XXXX`, nombre, tipo, descripción, ubicación textual, estado inicial controlado, fecha de instalación). Persiste en `senaleticas` en Firestore e impide envíos duplicados o campos obligatorios vacíos. |
| **RF-31** | Capturar fotografías | Alta (Obligatorio) | Permite abrir la cámara real del dispositivo (`ImageSource.camera`), capturar una fotografía, mostrar vista previa y permitir repetir o descartar antes de guardar. Si el permiso es denegado, informa cómo recuperarse sin bloquear la app. |
| **RF-32** | Asociar fotografías | Alta (Obligatorio) | Al guardar la inspección, la imagen se sube a Firebase Storage en `inspecciones/{senaleticaId}/{inspeccionId}.jpg` y su `fotoPath` y `fotoUrl` se guardan en el documento de la inspección en Firestore. |
| **RF-33** | Escanear QR (flujo general) | Alta (Obligatorio) | Abre vista de cámara real para detectar códigos QR con control anti-lectura repetida (cooldown/lock). Resuelve el identificador en Firestore y maneja códigos desconocidos o inactivos con error claro. |
| **RF-34** | Registrar inspecciones | Alta (Obligatorio) | Guarda un documento en `inspecciones` vinculado a una única señalética (`senaleticaId`), con `id`, `tecnicoUid`, `tecnicoEmail`, `fechaHora`, `estadoConservacion`, `observacion`, `recomendacion` y evidencia fotográfica. |
| **RF-35** | Actualizar conservación | Alta (Obligatorio) | El estado de conservación se selecciona desde opciones controladas (`Bueno`, `Regular`, `Malo`) — nunca solo texto libre — y al guardar la inspección se actualiza también `estadoActual` en la señalética correspondiente mediante operación atómica (`WriteBatch`). |
| **RF-37** | Registrar observaciones | Alta (Obligatorio) | Permite ingresar observaciones técnicas obligatorias (longitud mínima validada) y recomendaciones opcionales asociadas a la inspección. |
| **RF-41** | Generar QR | Alta (Obligatorio) | Cada señalética posee un código QR único (`codigoQR`, ej. `SIG-0001`) renderizado vectorialmente desde la app sin incluir datos personales. |
| **RF-42** | Descargar / imprimir QR | Alta (Obligatorio) | Desde la ficha o vista QR el técnico puede exportar la etiqueta QR en PNG (compartir/guardar) o generar PDF imprimible con el código e identificación de la señalética. |
| **RF-43** | Escanear QR de identificación | Alta (Obligatorio) | El escáner QR identifica una señalética existente leyendo su `codigoQR` (o `id` exacto) en Firestore, ignorando lecturas consecutivas del mismo frame. |
| **RF-44** | Mostrar Ficha por QR | Alta (Obligatorio) | Al leer un QR válido y activo, la app navega automáticamente a la Ficha de la señalética correspondiente mostrando todos sus datos, estado actual, QR y acciones. |
| **RF-45** | Consultar historial | Alta (Obligatorio) | En la Ficha y pantalla de historial se muestran las inspecciones anteriores de esa señalética ordenadas de más reciente a más antigua (`fechaHora DESC`), incluyendo estado, fecha, técnico, observación, recomendación y miniatura de foto. |

## 2. Requerimientos No Funcionales (RNF)

| ID | Categoría | Requerimiento | Criterio de verificación |
|---|---|---|---|
| **RNF-01** | Seguridad | No exponer credenciales, tokens, `google-services.json` privado ni keystores en Git. | `.gitignore` actualizado y auditoría sin secretos en commits. |
| **RNF-02** | Seguridad | Reglas de seguridad mínimas en Firestore y Storage que exijan autenticación. | Archivos `firestore.rules` y `storage.rules` presentes y validados. |
| **RNF-03** | Usabilidad / Accesibilidad | Interfaz consistente con identidad corporativa **Señal Vial**, áreas táctiles ≥ 48 dp, buen contraste y sin overflow en pantallas estándar. | Verificación visual en múltiples resoluciones y pruebas de widgets. |
| **RNF-04** | Confiabilidad | Todos los flujos remotos muestran estados de carga, éxito, error comprensible y vacío; los botones de envío se bloquean durante la operación para evitar duplicados. | Revisión de código y pruebas TC-01 a TC-12. |
| **RNF-05** | Mantenibilidad | Separación por capas (`app/`, `features/`, `data/`, `shared/`) con modelos tipados null-safe y código legible. | `flutter analyze` sin errores y estructura conforme al punto 17. |
| **RNF-06** | Compatibilidad | Android SDK mínimo compatible con plugins Firebase y cámara (`minSdkVersion >= 23`, target actualizado). | Build release APK y AAB exitosos. |
| **RNF-07** | Desempeño | Imágenes capturadas comprimidas antes de subir (`maxWidth: 1600`, `imageQuality: 80`) para optimizar consumo de datos y almacenamiento. | Revisión de `image_picker` config y peso del archivo subido. |
| **RNF-08** | Privacidad | El contenido del QR nunca contiene datos personales (solo identificador técnico tipo `SIG-0001`). | Inspección del payload generado por `QrImageView` y `QrExportService`. |
| **RNF-09** | Portabilidad / Configuración | README reproducible que permita clonar, configurar Firebase, ejecutar y compilar APK/AAB sin exponer secretos. | Verificación del `README.md` y archivos `.example`. |
