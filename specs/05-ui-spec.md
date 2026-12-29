# 05 — Especificación de Interfaz y Experiencia de Usuario (UI/UX)

## 1. Identidad Corporativa: Señal Vial
Diseño inspirado en señalética vial profesional: alto contraste, legibilidad inmediata en terreno (luz solar) y áreas táctiles mínimas de **48 dp**.

| Token | Color | Uso |
|---|---|---|
| **Primary (Asfalto / Azul Seguridad)** | `#0F2A44` | AppBar, encabezados, navegación principal |
| **Secondary (Ámbar Vial)** | `#F5A623` | CTAs destacados, acento de marca, botón escáner QR |
| **Background (Gris Claro)** | `#F4F6F9` | Fondo general de pantallas |
| **Surface (Blanco)** | `#FFFFFF` | Tarjetas, formularios, contenedores |
| **Estado Bueno** | `#1B873F` (fondo `#E6F4EA`) | Badge e indicador de conservación `Bueno` |
| **Estado Regular** | `#B26A00` (fondo `#FFF4E5`) | Badge e indicador de conservación `Regular` |
| **Estado Malo** | `#C62828` (fondo `#FDECEA`) | Badge e indicador de conservación `Malo` |
| **Texto Principal** | `#17212B` | Títulos y contenido |
| **Texto Secundario** | `#5A6776` | Subtítulos, metadatos, fechas |

## 2. Flujo de Navegación

```mermaid
flowchart LR
    LOGIN["Login\n(/login)"] -->|Auth OK| HOME["Inicio / Menu Tecnico\n(/home)"]
    HOME --> LIST["Listado Señaleticas\n(/senaleticas)"]
    HOME --> CREATE["Crear Señaletica\n(/senaleticas/crear)"]
    HOME --> SCAN["Escaner QR\n(/scanner)"]
    HOME -->|Logout| LOGIN
    LIST --> DETAIL["Ficha Señaletica\n(/senaleticas/detalle)"]
    CREATE -->|Guardado OK| DETAIL
    SCAN -->|QR Valido| DETAIL
    DETAIL --> QR["Generar / Descargar QR\n(/senaleticas/qr)"]
    DETAIL --> INSP["Registrar Inspeccion\n(/inspecciones/crear)"]
    INSP -->|Guardado OK| CONF["Confirmacion\n(/inspecciones/confirmacion)"]
    CONF --> DETAIL
```

## 3. Wireframes de Referencia

### 3.1 Login (`/login`)
```text
+----------------------------------+
|         [Logo Señal Vial]        |
|           SEÑAL VIAL             |
|   Control de Activos en Terreno  |
|----------------------------------|
|  Correo electrónico              |
|  [ tecnico@empresa.cl          ] |
|  Contraseña                      |
|  [ •••••••••••••••         (o) ] |
|                                  |
|  [  ! Error si credenciales OK ] |
|                                  |
|  [       INICIAR SESIÓN        ] |
|                                  |
|   Acceso exclusivo técnicos      |
+----------------------------------+
```

### 3.2 Inicio / Menú Técnico (`/home`)
```text
+----------------------------------+
| [=] Señal Vial          [Salir]  |
|----------------------------------|
| Hola, tecnico@empresa.cl         |
| Listo para inspección en terreno |
|----------------------------------|
| [   (QR)  ESCANEAR CÓDIGO QR   ] |
|      Identificación inmediata    |
|----------------------------------|
| [  (=) Listado de Señaléticas  ] |
| [  (+) Nueva Señalética        ] |
|----------------------------------|
|  Resumen rápido (desde Firestore)|
|  [Total] [Bueno] [Regular][Malo] |
+----------------------------------+
```

### 3.3 Listado de Señaléticas (`/senaleticas`)
```text
+----------------------------------+
| [<] Señaléticas            [+]   |
|----------------------------------|
| [ Buscar por código o nombre.. ] |
| (Todas) (Bueno) (Regular) (Malo) |
|----------------------------------|
| +------------------------------+ |
| | SIG-0001             [BUENO] | |
| | Pare Intersección Norte      | |
| | Reglamentaria · Av. Norte    | |
| +------------------------------+ |
| +------------------------------+ |
| | SIG-0002           [REGULAR] | |
| | Curva Peligrosa Km 12        | |
| | Preventiva · Ruta 41         | |
| +------------------------------+ |
+----------------------------------+
```

### 3.4 Ficha de Señalética (`/senaleticas/detalle`)
```text
+----------------------------------+
| [<] Ficha SIG-0001       [QR]    |
|----------------------------------|
| Pare Intersección Norte  [BUENO] |
| Tipo: Reglamentaria              |
| Ubicación: Av. Norte esq. 3      |
| Instalación: 15/03/2026          |
| Descripción: Señal octogonal...  |
|----------------------------------|
| [  Ver / Descargar QR  ]         |
| [  Registrar Inspección ]        |
|----------------------------------|
| Historial de inspecciones (DESC) |
| +------------------------------+ |
| | 29/12/2026 14:20   [BUENO]   | |
| | [Foto miniatura] tecnico@... | |
| | Obs: Reflectante en buen...  | |
| +------------------------------+ |
+----------------------------------+
```

### 3.5 Escáner QR (`/scanner`)
- Vista de cámara real a pantalla completa con marco guía ámbar.
- Botón superior para linterna (`toggleTorch`) y cambiar cámara si está disponible.
- Control anti-duplicado: indicador "Buscando señalética..." mientras consulta Firestore.
- Si el QR es desconocido: tarjeta inferior clara con botón "Escanear otro".
- Si el permiso de cámara fue denegado: pantalla dedicada con explicación, botón "Reintentar" y "Abrir Ajustes".

### 3.6 Formulario de Inspección (`/inspecciones/crear`)
- Encabezado con código y nombre de la señalética (no editable).
- Selector segmentado / chips controlados: `Bueno` | `Regular` | `Malo`.
- Campo multilínea **Observaciones técnicas** (obligatorio, mín. 5 caracteres).
- Campo multilínea **Recomendaciones** (opcional).
- Sección **Evidencia fotográfica** con vista previa, botón **Tomar fotografía (cámara real)** y opción **Repetir foto**.
- Botón primario **Guardar inspección** deshabilitado mientras sube foto y escribe batch.

## 4. Estados de Interfaz Obligatorios
- **Cargando:** `LoadingView` con `CircularProgressIndicator` y texto contextual.
- **Vacío:** `EmptyView` con ícono, mensaje y CTA útil (ej. "Crear señalética" / "Registrar inspección").
- **Error:** `ErrorView` con causa comprensible y botón "Reintentar".
- **Permiso denegado:** `PermissionDeniedView` con explicación clara y acción "Abrir Ajustes".
- **Accesibilidad:** Etiquetas `Semantics` en botones icónicos, contraste ≥ 4.5:1 en textos y áreas táctiles mínimas de 48×48 dp.
