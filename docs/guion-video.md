# Guion del Video Demostrativo Obligatorio

- **Nombre de archivo obligatorio:** `Cortes_Jose_SenalVial_Demo.mp4`
- **Duración recomendada:** 4 a 7 minutos
- **Resolución mínima:** 720p (MP4)
- **Dispositivo:** Android físico o emulador con cámara funcional (sin mockups ni pantallas simuladas).
- **Seguridad:** No mostrar contraseñas, tokens, claves API ni `key.properties` durante la grabación.

## Escaleta paso a paso

| Tiempo | Sección | Qué mostrar y explicar |
|---|---|---|
| `0:00 – 0:30` | **Presentación** | Nombre del proyecto (*Señal Vial*), módulo CS-430-0, tu nombre (*José Cortés*) y resumen de la solución. |
| `0:30 – 1:10` | **Login (`RF-28`)** | Mostrar intento fallido (opcional breve) con error claro y luego login exitoso ocultando la contraseña. Mostrar menú técnico. |
| `1:10 – 2:00` | **Crear señalética (`RF-30`)** | Pulsar "Nueva Señal", completar datos reales (ej. `SIG-0001` o siguiente correlativo), guardar y evidenciar el documento creado en Cloud Firestore (consola o listado). |
| `2:00 – 2:40` | **Generar y descargar/compartir QR (`RF-41`, `RF-42`)** | Abrir la vista QR de la señalética recién creada, explicar que no contiene datos personales, ejecutar "Descargar / Compartir PNG" o "Imprimir / Guardar PDF". |
| `2:40 – 3:30` | **Escanear QR real (`RF-33`, `RF-43`, `RF-44`)** | Volver al menú, abrir el escáner QR, apuntar con la cámara real al QR generado (impreso o en otra pantalla) y mostrar cómo se abre la Ficha exacta del activo. |
| `3:30 – 4:40` | **Registrar inspección + foto real (`RF-31/32/34/35/37`)** | Pulsar "Inspeccionar", cambiar estado de conservación (`Bueno`/`Regular`/`Malo`), escribir observación técnica y recomendación, capturar fotografía real con la cámara, mostrar vista previa y pulsar "Guardar inspección". |
| `4:40 – 5:20` | **Evidencia en nube + historial (`RF-45`)** | Mostrar pantalla de confirmación, volver a la ficha y verificar el historial descendente (estado actualizado y foto visible). Mostrar documento en Firestore y archivo en Firebase Storage (sin exponer credenciales). |
| `5:20 – 6:10` | **GitHub, Release y AAB firmado** | Mostrar repositorio GitHub con carpetas `/specs`, `/docs`, `/lib` y commits incrementales; mostrar el GitHub Release `v1.0.0` con el APK adjunto y la evidencia local del AAB firmado + `keytool -printcert` (sin revelar claves). |
| `6:10 – 6:30` | **Cierre** | Resumen final de aprendizajes y cierre. |
