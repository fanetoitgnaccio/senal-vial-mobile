# 04 — Modelo de Datos, Índices y Reglas de Seguridad

## 1. Colecciones en Cloud Firestore

### 1.1 Colección `senaleticas`
Documento identificado por su ID de Firestore (ej. `SIG-0001` o autogenerado consistente con `id`).

| Campo | Tipo | Obligatorio | Descripción / Validación |
|---|---|---|---|
| `id` | `string` | Sí | Identificador único del documento (ej. `SIG-0001`). |
| `codigoQR` | `string` | Sí | Valor exacto codificado en el QR (formato `^SIG-[A-Z0-9]{4,8}$`, sin datos personales). |
| `nombre` | `string` | Sí | Nombre descriptivo corto (ej. "Pare Intersección Norte"). |
| `tipo` | `string` | Sí | Taxonomía controlada: `Reglamentaria`, `Preventiva`, `Informativa`, `Transitoria`, `Otra`. |
| `descripcion` | `string` | Sí | Detalle técnico de la señalética (tamaño, material, sentido). |
| `ubicacionTexto` | `string` | Sí | Referencia de ubicación en terreno (ej. "Av. Principal esq. Calle 3"). |
| `estadoActual` | `string` | Sí | Estado controlado: `Bueno`, `Regular`, `Malo`. |
| `fechaInstalacion` | `Timestamp` \| `null` | No | Fecha estimada o exacta de instalación. |
| `activa` | `bool` | Sí | `true` si la señalética está vigente en operación. |
| `createdByUid` | `string` | Sí | UID del técnico en Firebase Auth que creó el registro. |
| `createdByEmail` | `string` | No | Correo del técnico creador (auditoría básica). |
| `createdAt` | `Timestamp` | Sí | Fecha/hora de creación (`FieldValue.serverTimestamp()`). |
| `updatedAt` | `Timestamp` | Sí | Última actualización (ej. al registrar inspección). |

### 1.2 Colección `inspecciones`
Cada inspección pertenece a **una única** señalética mediante `senaleticaId`.

| Campo | Tipo | Obligatorio | Descripción / Validación |
|---|---|---|---|
| `id` | `string` | Sí | Identificador único de la inspección (UUID/ID Firestore). |
| `senaleticaId` | `string` | Sí | Referencia lógica al documento `senaleticas/{id}`. |
| `tecnicoUid` | `string` | Sí | UID del técnico autenticado en Firebase Auth. |
| `tecnicoEmail` | `string` | Sí | Correo del técnico autenticado (para trazabilidad). |
| `fechaHora` | `Timestamp` | Sí | Fecha y hora de realización de la inspección. |
| `estadoConservacion` | `string` | Sí | Enum controlado: `Bueno`, `Regular`, `Malo`. |
| `observacion` | `string` | Sí | Observaciones técnicas (mín. 5 caracteres). |
| `recomendacion` | `string` | No | Recomendación de mantención o reposición. |
| `fotoPath` | `string` \| `null` | Condicional | Ruta en Firebase Storage: `inspecciones/{senaleticaId}/{inspeccionId}.jpg`. |
| `fotoUrl` | `string` \| `null` | Condicional | URL de descarga HTTPS obtenida desde Storage. |
| `latitud` | `double` \| `null` | No | Coordenada opcional. |
| `longitud` | `double` \| `null` | No | Coordenada opcional. |

### 1.3 Colección `usuarios` (opcional)
*Nota: Nunca se almacenan contraseñas aquí; Firebase Authentication administra credenciales.*

| Campo | Tipo | Descripción |
|---|---|---|
| `uid` | `string` | UID coincidente con Firebase Auth. |
| `nombre` | `string` | Nombre visible del técnico. |
| `rol` | `string` | Rol operativo (ej. `tecnico`, `admin`). |
| `activo` | `bool` | Estado de habilitación. |

## 2. Diagrama Entidad-Relación

```mermaid
erDiagram
    SENALETICAS ||--o{ INSPECCIONES : "tiene"
    USUARIOS ||--o{ INSPECCIONES : "registra"

    SENALETICAS {
        string id PK
        string codigoQR UK
        string nombre
        string tipo
        string descripcion
        string ubicacionTexto
        string estadoActual
        timestamp fechaInstalacion
        bool activa
        timestamp updatedAt
    }

    INSPECCIONES {
        string id PK
        string senaleticaId FK
        string tecnicoUid FK
        string tecnicoEmail
        timestamp fechaHora
        string estadoConservacion
        string observacion
        string recomendacion
        string fotoPath
        string fotoUrl
    }

    USUARIOS {
        string uid PK
        string nombre
        string rol
        bool activo
    }
```

## 3. Estructura en Firebase Storage
```text
inspecciones/
  └── {senaleticaId}/
      └── {inspeccionId}.jpg
```
Metadatos personalizados por archivo:
- `contentType`: `image/jpeg`
- `customMetadata`: `{ senaleticaId, inspeccionId, tecnicoUid }`

## 4. Índices Compuestos (`firestore.indexes.json`)
Necesario para la consulta de historial ordenada descendente (**RF-45**):
- Colección: `inspecciones`
  - `senaleticaId` (`ASCENDING`)
  - `fechaHora` (`DESCENDING`)

## 5. Reglas de Seguridad (Resumen)
- **Firestore (`firestore.rules`):**
  - Denegar todo por defecto.
  - Exigir `request.auth != null` en `senaleticas`, `inspecciones` y `usuarios`.
  - Validar estados permitidos (`Bueno`, `Regular`, `Malo`) en escritura.
  - Prohibir eliminación destructiva desde cliente en `senaleticas` e `inspecciones` (`allow delete: if false`).
  - Validar que `inspecciones.tecnicoUid == request.auth.uid` en creación.
- **Storage (`storage.rules`):**
  - Exigir `request.auth != null`.
  - Limitar tamaño máximo a 5 MB y `contentType.matches('image/.*')`.
  - Denegar borrado desde cliente en evidencias.
