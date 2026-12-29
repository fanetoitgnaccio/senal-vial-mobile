# 20. Lista de Cotejo Final del Estudiante

- [x] Las especificaciones SDD (`00-context.md` a `08-release.md`) están versionadas en el repositorio.
- [x] Los requerimientos tienen criterios de aceptación y trazabilidad (`01-requirements.md`, `07-traceability.md`).
- [x] Firebase Authentication está integrado y protege todas las pantallas privadas (`lib/app/app.dart`, `test/widget_test.dart`).
- [x] El listado y la ficha consultan Cloud Firestore (`SenaleticaRepository`).
- [x] Se genera el QR único desde la App sin datos personales y se puede exportar PNG/PDF (`SenaleticaQrScreen`, `QrExportService`).
- [x] El escáner QR utiliza la cámara real (`mobile_scanner`) y resuelve el activo con anti-duplicado.
- [x] La cámara captura fotografías reales (`image_picker` con `ImageSource.camera`) y las sube a Firebase Storage.
- [x] Reglas de seguridad Firestore y Storage versionadas sin credenciales ni keystores en el repositorio.
- [x] Icono `512×512` (PNG 32 bits) y Feature Graphic `1024×500` (PNG 24 bits sin transparencia) generados en `assets/store_listing/`.
- [x] `README.md`, `CHANGELOG.md`, declaración de autoría, fichas de hitos, matriz de pruebas, store listing y guion de video creados.
- [ ] Agregar `android/app/google-services.json` local y probar contra proyecto Firebase real.
- [ ] Crear keystore propio fuera del repo y configurar `android/key.properties` local para firmar `app-release.aab`.
- [ ] Tomar mínimo 6 capturas reales desde el dispositivo Android / emulador.
- [ ] Grabar video demostrativo `Cortes_Jose_SenalVial_Demo.mp4` (4 a 7 min, 720p+).
- [ ] Subir repositorio a GitHub, crear tag `v1.0.0` y publicar GitHub Release con `app-release.apk` adjunto.
- [ ] Comprimir carpeta `lib/` del proyecto y entregar evidencias + AAB firmado en Moodle.
