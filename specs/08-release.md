# 08 — Release, Compilación, Firma y Publicación

## 1. Información de la Versión
- **Aplicación:** Señal Vial (`cl.ceduc.senalvial.senal_vial_mobile`)
- **Versión:** `1.0.0+1`
- **Tag Git recomendado:** `v1.0.0`
- **Fecha:** 29-12-2026
- **Autor:** José Cortés (`josecortes17ke@gmail.com`)
- **Repositorio GitHub:** https://github.com/fanetoitgnaccio/senal-vial-mobile
- **GitHub Release:** https://github.com/fanetoitgnaccio/senal-vial-mobile/releases/tag/v1.0.0

## 2. Notas de Versión (`v1.0.0`)
- Autenticación de técnicos con Firebase Auth y protección de rutas privadas (`RF-28`).
- Gestión de señaléticas en Cloud Firestore: listado con búsqueda/filtros, alta validada desde terreno y ficha detallada (`RF-29`, `RF-30`, `RF-44`).
- Generación de QR único sin datos personales (`SIG-XXXX`), exportación PNG y PDF imprimible (`RF-41`, `RF-42`).
- Escáner QR con cámara real, prevención de lecturas duplicadas y manejo de permisos (`RF-33`, `RF-43`).
- Registro de inspecciones con estado de conservación controlado, observaciones, recomendaciones y fotografía real en Firebase Storage (`RF-31`, `RF-32`, `RF-34`, `RF-35`, `RF-37`).
- Historial de inspecciones por señalética ordenado descendente (`RF-45`).
- Documentación SDD completa, reglas de seguridad Firestore/Storage y material gráfico Google Play.

## 3. Configuración Previa de Firebase (local, fuera de Git)
1. Crear un proyecto en Firebase Console y registrar la app Android `cl.ceduc.senalvial.senal_vial_mobile`.
2. Habilitar:
   - **Authentication** → Correo electrónico / Contraseña.
   - **Cloud Firestore** → desplegar `firestore.rules` y `firestore.indexes.json`.
   - **Firebase Storage** → desplegar `storage.rules`.
3. Descargar `google-services.json` y ubicarlo en `android/app/google-services.json` *(ignorado por `.gitignore`)*.
4. Generar `lib/firebase_options.dart` con `flutterfire configure` (o copiar desde `lib/firebase_options.example.dart`).

## 4. Configuración de Firma Release (sin subir secretos)
1. Generar un keystore propio **fuera del repositorio**:
   ```powershell
   & "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe" -genkey -v `
     -keystore "$env:USERPROFILE\senal-vial-upload.jks" `
     -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```
2. Copiar `android/key.properties.example` a `android/key.properties` *(ignorado por `.gitignore`)* y completar con rutas y claves ficticias/locales:
   ```properties
   storePassword=TU_CLAVE_STORE
   keyPassword=TU_CLAVE_KEY
   keyAlias=upload
   storeFile=C:/ruta/fuera/del/repo/senal-vial-upload.jks
   ```
3. **Nunca** subir `*.jks`, `*.keystore` ni `android/key.properties` al repositorio.

## 5. Comandos de Compilación
```powershell
flutter pub get
flutter analyze
flutter test

# APK release (distribución en GitHub Release)
flutter build apk --release
# Salida: build/app/outputs/flutter-apk/app-release.apk

# Android App Bundle firmado (entrega institucional)
flutter build appbundle --release
# Salida: build/app/outputs/bundle/release/app-release.aab
```

## 6. Verificación de Firma (sin revelar secretos)
```powershell
& "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe" -printcert -jarfile build\app\outputs\bundle\release\app-release.aab
```
*(O con `jarsigner -verify -verbose -certs build\app\outputs\bundle\release\app-release.aab`)*

## 7. Checklist de Publicación GitHub Release
- [ ] Repositorio GitHub creado con historial incremental de commits.
- [ ] Tag `v1.0.0` creado y enviado (`git push origin main --tags`).
- [ ] GitHub Release publicado con `app-release.apk` adjunto como asset.
- [ ] `app-release.aab` firmado verificado y entregado por la plataforma indicada (Moodle).
- [ ] Sin credenciales, tokens, `key.properties` ni `*.jks` en el repositorio.
