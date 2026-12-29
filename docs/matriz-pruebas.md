# 16. Matriz de Pruebas Mínima

| ID | Escenario | Resultado esperado | Estado / Evidencia |
|---|---|---|---|
| **TC-01** | Login con credenciales válidas | Acceso a la aplicación (`/home`) y sesión activa en Firebase Auth. | `<EJECUTAR_EN_DISPOSITIVO_CON_FIREBASE>` |
| **TC-02** | Login con contraseña incorrecta | Mensaje de error comprensible en español; no se inicia sesión. | `<EJECUTAR_EN_DISPOSITIVO_CON_FIREBASE>` |
| **TC-03** | Abrir pantalla privada sin sesión | Redirección automática a `/login` o bloqueo de acceso. | **APROBADO (automatizado)** — `test/widget_test.dart` |
| **TC-04** | Consultar señaléticas | Listado de documentos reales desde Cloud Firestore. | `<EJECUTAR_EN_DISPOSITIVO_CON_FIREBASE>` |
| **TC-04b** | Generar QR | Generación de QR único (`SIG-XXXX`) desde la app, exportación PNG y PDF. | Implementado (`SenaleticaQrScreen` / `QrExportService`). `<ADJUNTAR_CAPTURA>` |
| **TC-05** | Escanear QR registrado | Se abre la ficha del activo correcto sin lecturas repetidas. | `<EJECUTAR_CON_CAMARA_REAL>` |
| **TC-06** | Escanear QR desconocido | Se informa claramente que no existe o no está activo. | `<EJECUTAR_CON_CAMARA_REAL>` |
| **TC-07** | Denegar permiso de cámara | La app informa el motivo y permite reintentar o abrir Ajustes sin bloquearse. | `<EJECUTAR_EN_DISPOSITIVO>` |
| **TC-08** | Capturar fotografía | Se obtiene imagen real desde la cámara y se muestra vista previa. | `<EJECUTAR_CON_CAMARA_REAL>` |
| **TC-09** | Guardar inspección y fotografía | Documento en `inspecciones`, actualización `estadoActual` en `senaleticas` y archivo en Storage. | `<EJECUTAR_EN_DISPOSITIVO_CON_FIREBASE>` |
| **TC-10** | Consultar historial | Se muestran inspecciones del activo seleccionado ordenadas descendente. | `<EJECUTAR_EN_DISPOSITIVO_CON_FIREBASE>` |
| **TC-11** | Fallo de red al guardar | Se informa el error; no se comunica éxito falso. | `<EJECUTAR_EN_MODO_AVION>` |
| **TC-12** | Instalar APK release | La app instala, inicia y ejecuta el flujo principal. | `<PROBAR_APK_RELEASE_EN_ANDROID>` |
