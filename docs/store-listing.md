# 12.3 Material Gráfico y Comercial para Google Play — Señal Vial

| Pieza | Especificación solicitada | Archivo / Contenido |
|---|---|---|
| **Nombre de la app** | Breve, claro y coherente | **Señal Vial** |
| **Tagline** | Propuesta de valor concisa | *Control QR e inspección fotográfica de señaléticas en terreno.* |
| **Icono** | `512 × 512 px`, PNG 32 bits, sin bordes ni texto pequeño | [`assets/store_listing/app_icon_512.png`](../assets/store_listing/app_icon_512.png) (`512x512`, `Format32bppArgb`) |
| **Feature graphic** | `1024 × 500 px`, PNG 24 bits sin transparencia | [`assets/store_listing/feature_graphic_1024x500.png`](../assets/store_listing/feature_graphic_1024x500.png) (`1024x500`, `Format24bppRgb`) |
| **Capturas de pantalla** | Mínimo 4 (recomendado 6) capturas **reales** en formato vertical | Ver guía inferior para tomarlas desde dispositivo/emulador |

## Descripción breve (máximo 80 caracteres)
`Inspecciona señaléticas con QR y evidencia fotográfica real en la nube.`
*(72 caracteres — verificado)*

## Descripción completa
**Señal Vial** es una herramienta móvil Android orientada a técnicos de mantención y operación vial en terreno. Permite centralizar el inventario de señaléticas, identificarlas al instante mediante código QR y registrar inspecciones con evidencia fotográfica real respaldada en Firebase.

**Funciones principales:**
- **Acceso protegido para técnicos:** Inicio y cierre de sesión con Firebase Authentication.
- **Inventario y alta desde terreno:** Consulta de señaléticas en Cloud Firestore con búsqueda y filtros por estado (`Bueno`, `Regular`, `Malo`) y registro de nuevos activos con validación.
- **Identificación por código QR:** Generación automática de códigos QR únicos sin datos personales (`SIG-XXXX`), exportación en imagen PNG o PDF imprimible y escaneo rápido con la cámara del dispositivo.
- **Inspecciones con evidencia fotográfica real:** Selector controlado de estado de conservación, observaciones técnicas, recomendaciones y captura de fotografías comprimidas enviadas a Firebase Storage.
- **Historial trazable:** Consulta de inspecciones anteriores por señalética ordenadas de más reciente a más antigua.

**Público objetivo:** Equipos técnicos y cuadrillas encargadas de la instalación, auditoría y conservación de señalización vial.

*Nota de transparencia:* La aplicación requiere conexión a Internet para autenticarse y sincronizar datos con Firebase; no promete modo offline completo.

## Categoría y etiquetas sugeridas
- **Categoría:** Productividad / Negocios (herramienta operativa de campo).
- **Etiquetas / palabras clave:** señalética vial, inspección técnica, código QR, mantenimiento, gestión de activos, evidencia fotográfica, terreno.

## Texto de privacidad y permisos
Señal Vial utiliza los siguientes permisos y datos únicamente para cumplir su función operativa:
- **Cámara (`CAMERA`):** Lectura de códigos QR de señaléticas y captura de fotografías reales como evidencia de inspección.
- **Cuenta y autenticación:** Correo electrónico y UID gestionados mediante Firebase Authentication para identificar al técnico responsable de cada inspección.
- **Almacenamiento en la nube:** Registros técnicos y fotografías asociados a la señalética en Cloud Firestore y Firebase Storage.
- **Privacidad en códigos QR:** Los códigos QR contienen exclusivamente un identificador técnico (por ejemplo `SIG-0001`) y nunca incluyen datos personales.

*Nota:* Este proyecto corresponde a una entrega académica; no cuenta con certificaciones externas ni políticas legales publicadas en un sitio corporativo externo.

## Guía para capturar las 6 pantallas reales requeridas
Guarda las capturas en `assets/store_listing/screenshots/` con nombres claros:
1. `01_login.png` — Pantalla de inicio de sesión (sin exponer contraseñas).
2. `02_home_menu.png` — Menú principal técnico con resumen desde Firestore.
3. `03_listado_senaleticas.png` — Listado real de señaléticas con filtros y badges de estado.
4. `04_escaner_qr.png` — Escáner QR usando la cámara real sobre un código válido.
5. `05_ficha_y_qr.png` — Ficha de la señalética o vista de generación/descarga de QR.
6. `06_inspeccion_historial.png` — Formulario de inspección con vista previa de foto real o historial descendente.
