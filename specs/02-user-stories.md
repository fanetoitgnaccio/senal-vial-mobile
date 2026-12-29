# 02 — Historias de Usuario y Criterios de Aceptación

## HU-01: Autenticación de técnicos (`RF-28`)
- **Como** técnico de terreno,
- **Quiero** iniciar y cerrar sesión con mi correo y contraseña corporativos,
- **Para** proteger el acceso a la información de señaléticas e inspecciones.

**Criterios de aceptación (Given/When/Then):**
- *Given* que no tengo sesión activa, *When* intento abrir cualquier ruta privada (`/home`, `/senaleticas`, `/scanner`), *Then* el sistema me redirige a `/login`.
- *Given* credenciales válidas registradas en Firebase Auth, *When* pulso "Iniciar sesión", *Then* ingreso al Menú Técnico y se muestra mi correo activo.
- *Given* una contraseña incorrecta o correo mal formado, *When* intento ingresar, *Then* recibo un mensaje de error claro en español y no se inicia sesión.
- *Given* que estoy autenticado, *When* pulso "Cerrar sesión" y confirmo, *Then* mi sesión se cierra en Firebase Auth y vuelvo a `/login`.

## HU-02: Consulta y listado de señaléticas (`RF-29`)
- **Como** técnico de terreno,
- **Quiero** visualizar el listado de señaléticas registradas en Firestore y filtrarlas por estado o texto,
- **Para** encontrar rápidamente el activo que necesito inspeccionar.

**Criterios de aceptación:**
- *Given* una sesión activa y conexión a Firestore, *When* ingreso al listado, *Then* veo un indicador de carga seguido de las tarjetas con código, nombre, tipo, ubicación y badge de estado (`Bueno`, `Regular`, `Malo`).
- *Given* que no existen registros o el filtro no coincide, *When* finaliza la carga, *Then* veo un estado vacío amigable con acción para crear o limpiar filtros.
- *Given* un error de red, *When* falla la lectura, *Then* veo un mensaje de error descriptivo con botón "Reintentar".

## HU-03: Alta de nueva señalética desde terreno (`RF-30`, `RF-41`)
- **Como** técnico de terreno,
- **Quiero** registrar una nueva señalética con sus datos básicos y obtener su código QR único,
- **Para** incorporar activos recién instalados al sistema desde el lugar.

**Criterios de aceptación:**
- *Given* el formulario de creación, *When* intento guardar con campos obligatorios vacíos o un código QR con formato inválido, *Then* se muestran errores de validación en tiempo real y no se envía.
- *Given* datos válidos y un `codigoQR` aún no registrado, *When* pulso "Guardar señalética", *Then* el botón se deshabilita mientras guarda, se crea el documento en `senaleticas` y se navega a la ficha con su QR generado.
- *Given* un `codigoQR` duplicado, *When* intento registrar, *Then* la app informa que el código ya existe y evita sobrescribir.

## HU-04: Generación y descarga/impresión de código QR (`RF-41`, `RF-42`)
- **Como** técnico de terreno,
- **Quiero** visualizar, compartir/descargar como imagen PNG o imprimir en PDF la etiqueta QR de una señalética,
- **Para** adherirla físicamente al poste o enviarla a impresión.

**Criterios de aceptación:**
- *Given* una señalética abierta en su ficha, *When* ingreso a la vista de código QR, *Then* se renderiza un QR único cuyo contenido es exclusivamente el `codigoQR` (ej. `SIG-0001`), sin datos personales.
- *Given* el QR visible, *When* pulso "Compartir / Guardar PNG", *Then* se genera una imagen nítida con la etiqueta y se abre el diálogo nativo para guardar o compartir.
- *Given* el QR visible, *When* pulso "Imprimir / PDF", *Then* se genera un PDF de etiqueta listo para impresión física.

## HU-05: Escaneo de QR con cámara real (`RF-33`, `RF-43`, `RF-44`)
- **Como** técnico de terreno,
- **Quiero** escanear el código QR de una señalética usando la cámara de mi dispositivo,
- **Para** abrir instantáneamente su ficha sin buscar manualmente.

**Criterios de aceptación:**
- *Given* que el usuario concede permiso de cámara, *When* apunta a un QR válido registrado en Firestore, *Then* el escáner bloquea lecturas repetidas, busca el documento por `codigoQR`/`id` y abre la Ficha de la señalética.
- *Given* un QR desconocido o no perteneciente a un activo activo, *When* se lee, *Then* se muestra un mensaje claro indicando que no existe o no está activo y permite volver a escanear.
- *Given* permiso de cámara denegado, *When* se abre el escáner, *Then* la app muestra una pantalla informativa con botón para reintentar o abrir Ajustes del sistema sin cerrarse.

## HU-06: Registro de inspección con foto y estado de conservación (`RF-31`, `RF-32`, `RF-34`, `RF-35`, `RF-37`)
- **Como** técnico de terreno,
- **Quiero** registrar una inspección seleccionando el estado de conservación, escribiendo observaciones/recomendaciones y adjuntando una fotografía tomada con la cámara real,
- **Para** dejar evidencia verificable del estado actual del activo.

**Criterios de aceptación:**
- *Given* que estoy en el formulario de inspección, *When* pulso "Tomar fotografía", *Then* se abre la cámara real (`ImageSource.camera`), se muestra vista previa y opción para repetir la toma.
- *Given* campos válidos y foto capturada, *When* pulso "Guardar inspección", *Then* se deshabilita el botón, se sube la foto a Storage (`inspecciones/{senaleticaId}/{inspeccionId}.jpg`), se guarda la inspección en Firestore y se actualiza `estadoActual` en `senaleticas` en un batch atómico.
- *Given* una falla de red durante el guardado, *When* ocurre la excepción, *Then* no se informa éxito falso, se muestra un mensaje de error claro y el usuario puede reintentar.

## HU-07: Consulta de historial de inspecciones (`RF-45`)
- **Como** técnico de terreno,
- **Quiero** consultar las inspecciones anteriores de una señalética ordenadas de más reciente a más antigua,
- **Para** evaluar su evolución antes de tomar decisiones de mantención.

**Criterios de aceptación:**
- *Given* una señalética con inspecciones registradas, *When* abro su ficha o historial, *Then* se listan ordenadas por `fechaHora` descendente mostrando estado, fecha/hora, correo del técnico, observación, recomendación y fotografía asociada (ampliable al tocar).
- *Given* una señalética sin inspecciones previas, *When* consulto el historial, *Then* se muestra un estado vacío con botón directo para registrar la primera inspección.
