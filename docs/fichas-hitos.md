# Fichas de Evidencias por Hito (Hitos 1 al 5)

> Completa los campos marcados como `<COMPLETAR>` con tus enlaces de GitHub, capturas reales en dispositivo/emulador y resultados de la defensa antes de subir a Moodle.

---

## FICHA HITO 1 — ESPECIFICACIÓN
- **Nombre del estudiante:** José Cortés (`josecortes17ke@gmail.com`)
- **URL del repositorio:** https://github.com/fanetoitgnaccio/senal-vial-mobile
- **Versión/commit evaluado:** `<COMPLETAR_COMMIT_HASH>`
- **Problema, usuario y objetivo de la solución:** Centralizar consulta, identificación QR e inspecciones fotográficas de señaléticas viales en terreno para técnicos autenticados.
- **RF seleccionados y justificación:** RF-28, RF-29, RF-30, RF-31, RF-32, RF-33, RF-34, RF-35, RF-37, RF-41, RF-42, RF-43, RF-44, RF-45 (alcance obligatorio completo del examen).
- **Historias de usuario y criterios de aceptación incluidos:** HU-01 a HU-07 en `specs/02-user-stories.md` (formato Como/Quiero/Para + Given/When/Then).
- **Archivos SDD entregados (`/specs`):** `00-context.md` a `08-release.md`.
- **Arquitectura y modelo de datos:** Feature-first por capas (`specs/03-architecture.md`) y colecciones `senaleticas`, `inspecciones`, `usuarios` (`specs/04-data-model.md`).
- **Enlace/captura de wireframes:** `specs/05-ui-spec.md`.
- **Riesgos, supuestos y exclusiones:** Sin modo offline completo; dependencia de red para Firebase; cámara física requerida para QR/foto. Documentado en `specs/00-context.md`.
- **Evidencia adjunta:** Carpeta `/specs`, estructura inicial del repo y commits iniciales.
- **Retroalimentación docente / acuerdos:** `<COMPLETAR>`

---

## FICHA HITO 2 — FIREBASE Y AUTENTICACIÓN
- **URL del repositorio y commit:** `<COMPLETAR_URL_GITHUB_Y_COMMIT>`
- **Proyecto Firebase configurado (sí/no):** `<COMPLETAR: Sí tras agregar google-services.json local>`
- **Proveedor de autenticación utilizado:** Firebase Authentication (Correo electrónico / Contraseña).
- **Prueba de login exitoso (evidencia):** `<ADJUNTAR_CAPTURA_REAL>`
- **Prueba de credenciales inválidas (resultado):** Mensaje claro "Credenciales inválidas. Revisa tu correo y contraseña." sin iniciar sesión. `<ADJUNTAR_CAPTURA_REAL>`
- **Prueba de acceso sin sesión (resultado):** Redirección automática a `/login` verificada en `test/widget_test.dart` (`TC-03`).
- **Consulta de señaléticas desde Firestore (evidencia):** `<ADJUNTAR_CAPTURA_LISTADO_REAL>`
- **Reglas de seguridad revisadas (sí/no; ubicación):** Sí — `firestore.rules`, `storage.rules` y `firestore.indexes.json`.
- **Incidencias y correcciones realizadas:** `<COMPLETAR_SI_APLICA>`

---

## FICHA HITO 3 — QR, CÁMARA E INSPECCIÓN
- **URL del repositorio y commit:** `<COMPLETAR_URL_GITHUB_Y_COMMIT>`
- **Dispositivo/emulador utilizado:** `<COMPLETAR_MODELO_ANDROID>`
- **QR válido probado y resultado:** `<COMPLETAR: ej. SIG-0001 abrió ficha correcta>`
- **QR inválido/no registrado probado y resultado:** `<COMPLETAR: mensaje "No existe una señalética activa...">`
- **Captura con cámara real (evidencia):** `<ADJUNTAR_CAPTURA_VISTA_PREVIA>`
- **Fotografía cargada a Firebase Storage (ruta/evidencia):** `inspecciones/{senaleticaId}/{inspeccionId}.jpg` `<ADJUNTAR_CAPTURA_CONSOLA_STORAGE_SIN_SECRETOS>`
- **Inspección creada en Firestore (ID/evidencia):** `<ADJUNTAR_ID_Y_CAPTURA_FIRESTORE>`
- **Relación inspección-señalética-técnico verificada:** `senaleticaId`, `tecnicoUid` y `tecnicoEmail` persistidos.
- **Observaciones/estado guardados correctamente:** Selector controlado `Bueno`/`Regular`/`Malo` actualiza también `estadoActual` vía `WriteBatch`.
- **Defectos conocidos y plan de corrección:** `<COMPLETAR_SI_APLICA>`

---

## FICHA HITO 4 — PRUEBAS Y MATERIAL PLAY
- **URL del repositorio y commit:** `<COMPLETAR_URL_GITHUB_Y_COMMIT>`
- **Casos de prueba ejecutados / aprobados:** `<COMPLETAR: ej. 12/12>` (ver `docs/matriz-pruebas.md`).
- **Pruebas de permisos, errores y conectividad:** Permiso cámara denegado (`PermissionDeniedView`), fallo red (`ErrorMapper`).
- **Historial por señalética demostrado:** Ordenado por `fechaHora DESC` en `HistorialInspeccionesWidget`.
- **Icono 512×512 (archivo/ruta):** `assets/store_listing/app_icon_512.png` (PNG 32 bits verificado).
- **Feature graphic 1024×500 (archivo/ruta):** `assets/store_listing/feature_graphic_1024x500.png` (PNG 24 bits sin transparencia verificado).
- **Capturas reales (mínimo 4, recomendado 6):** `<ADJUNTAR_CAPTURAS_REALES_DE_LA_APP>`
- **Descripción breve y completa:** `docs/store-listing.md`.
- **Texto de privacidad y permisos:** `docs/store-listing.md`.
- **Mejoras realizadas tras pruebas:** `<COMPLETAR_SI_APLICA>`

---

## FICHA HITO 5 — RELEASE Y DEFENSA
- **URL del repositorio:** https://github.com/fanetoitgnaccio/senal-vial-mobile
- **Tag y GitHub Release:** `v1.0.0` — https://github.com/fanetoitgnaccio/senal-vial-mobile/releases/tag/v1.0.0
- **URL directa del APK en Release:** `<COMPLETAR_URL_APK>`
- **Ruta/nombre del AAB firmado entregado:** `build/app/outputs/bundle/release/app-release.aab` *(entregar por Moodle; NO subir a Git)*
- **Comando de compilación APK y resultado:** `flutter build apk --release` `<VERIFICAR_CON_BUILD_REAL>`
- **Comando de compilación AAB y resultado:** `flutter build appbundle --release` `<VERIFICAR_CON_KEYSTORE_PROPIO>`
- **Verificación de firma (evidencia sin revelar secretos):** `<ADJUNTAR_SALIDA_keytool_-printcert>`
- **README y guía de ejecución actualizados (sí/no):** Sí — `README.md`.
- **Demostración funcional realizada (sí/no):** `<COMPLETAR>`
- **Preguntas técnicas / observaciones de defensa:** `<COMPLETAR>`
- **Autoevaluación del estudiante:** `<COMPLETAR>`
