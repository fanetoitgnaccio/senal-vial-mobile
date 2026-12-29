# 00 — Contexto del Proyecto: Señal Vial

- **Institución:** CEDUC UCN — TNS en Computación e Informática Mención Ciberseguridad
- **Módulo:** CS-430-0 — Desarrollo de Aplicaciones Móviles
- **Docente:** Iván Estrada Ríos
- **Estudiante:** José Cortés (`josecortes17ke@gmail.com`)
- **Fecha:** 29-12-2026
- **Versión:** 1.0.0

## 1. Problema
Una empresa dedicada a la fabricación e instalación de señaléticas viales necesita que sus técnicos en terreno consulten el inventario de activos, los identifiquen rápidamente mediante código QR y registren inspecciones con evidencia fotográfica. Actualmente, esta información queda dispersa en formularios en papel, fotografías aisladas en teléfonos y registros manuales sin trazabilidad, lo que dificulta auditar el estado de conservación de cada señalética y planificar mantenciones.

## 2. Objetivo
Desarrollar una aplicación móvil Android en **Flutter / Dart** (`senal-vial-mobile`) que permita a un técnico autenticado:
1. Iniciar y cerrar sesión de forma segura con **Firebase Authentication**.
2. Consultar y crear señaléticas viales almacenadas en **Cloud Firestore**.
3. Generar, visualizar y descargar/compartir/imprimir códigos QR únicos por señalética (sin datos personales).
4. Escanear códigos QR con la cámara real para abrir inmediatamente la ficha del activo.
5. Registrar inspecciones técnicas con estado de conservación controlado (`Bueno`, `Regular`, `Malo`), observaciones, recomendaciones y fotografía real capturada con la cámara y almacenada en **Firebase Storage**.
6. Consultar el historial de inspecciones de cada señalética ordenado de más reciente a más antigua.

## 3. Usuarios / Actores
| Actor | Descripción | Permisos |
|---|---|---|
| **Técnico de terreno** | Personal operativo autenticado con correo/contraseña en Firebase Auth. | Consultar señaléticas, crear señaléticas desde terreno, generar/descargar/escanear QR, registrar inspecciones y fotografías, ver historial. |
| **Administrador (fuera del MVP móvil)** | Gestión avanzada de usuarios y reportes gerenciales (consola Firebase). | Administración de cuentas, desactivación lógica de activos y supervisión de reglas. |

## 4. Alcance (MVP)
- Autenticación por correo/contraseña y protección de rutas privadas (**RF-28**).
- Listado y ficha de señaléticas desde Cloud Firestore (**RF-29**).
- Creación de señaléticas desde terreno con validación y generación automática de identificador/QR (**RF-30**).
- Captura real de fotografía con cámara, vista previa y subida a Firebase Storage (**RF-31 / RF-32**).
- Escáner QR con cámara real, anti-duplicado de lecturas y manejo de permisos (**RF-33 / RF-43**).
- Registro de inspecciones vinculadas a una señalética y al técnico autenticado (**RF-34**).
- Selector controlado del estado de conservación (`Bueno`, `Regular`, `Malo`) con actualización atómica en la señalética (**RF-35**).
- Registro de observaciones técnicas y recomendaciones (**RF-37**).
- Generación de QR único por señalética sin datos personales (**RF-41**).
- Descarga/exportación/impresión y uso compartido del QR (**RF-42**).
- Visualización de la ficha de señalética desde QR o listado (**RF-44**).
- Consulta del historial de inspecciones ordenado descendente por fecha (**RF-45**).

## 5. Exclusiones
- No se implementa modo offline completo ni cola de sincronización en segundo plano.
- No se incluye panel web administrativo, analítica BI ni rutas GPS en tiempo real.
- No se realiza publicación pagada en Google Play Store (solo APK release y AAB firmado).
- No se permite el almacenamiento de contraseñas ni datos personales dentro del código QR ni en Firestore.
- No se implementa captura de galería simulada como sustituto de la cámara real en el flujo principal.

## 6. Restricciones
- **Plataforma:** Android (dispositivo físico o emulador con cámara funcional).
- **Tecnología:** Flutter 3.47.7 (stable), Dart 3.13.5, Firebase (`firebase_core`, `firebase_auth`, `cloud_firestore`, `firebase_storage`).
- **Seguridad:** Prohibido subir archivos de credenciales privadas (`google-services.json` real si es privado, `key.properties`, `*.jks`, `*.keystore`, tokens o contraseñas) al repositorio público.
- **Autenticidad:** Código trazable mediante SDD y commits incrementales descriptivos.

## 7. Supuestos
- El dispositivo cuenta con conexión a Internet al consultar o persistir en Firebase.
- Las cuentas de técnicos se crean previamente en Firebase Authentication (o mediante registro controlado por consola/administrador).
- El estudiante configura su propio proyecto Firebase y reemplaza `android/app/google-services.json` y `lib/firebase_options.dart` antes de ejecutar en producción.
- Los códigos QR siguen el formato alfanumérico único `SIG-XXXX` (ej. `SIG-0001`), evitando cualquier dato personal.
