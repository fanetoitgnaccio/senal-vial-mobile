# 15. Declaración de Autoría y Uso de Herramientas

Declaro que el trabajo presentado corresponde al desarrollo realizado por mí. Si utilicé herramientas de inteligencia artificial, plantillas, bibliotecas, imágenes, tipografías o recursos de terceros, los identifiqué y puedo explicar cómo fueron utilizados. Comprendo que debo demostrar individualmente el funcionamiento y las decisiones técnicas de la aplicación.

| Declaración | Registro |
|---|---|
| **Nombre del estudiante** | José Cortés |
| **Correo electrónico** | josecortes17ke@gmail.com |
| **Herramientas de IA utilizadas** | Google Antigravity (asistente de programación e ingeniería para estructuración de artefactos SDD, generación inicial de código Flutter/Dart, reglas de seguridad Firebase, pruebas unitarias, activos gráficos de identidad visual y documentación técnica). Todo el código, reglas y arquitectura deben ser revisados, probados en dispositivo real con Firebase y defendidos individualmente por el estudiante. |
| **Recursos externos y licencias** | Flutter & Dart (BSD-3-Clause); `provider` (MIT); `firebase_core`, `firebase_auth`, `cloud_firestore`, `firebase_storage` (BSD-3-Clause); `mobile_scanner` (BSD-3-Clause); `image_picker` (Apache-2.0); `qr_flutter` (BSD-3-Clause); `share_plus` (BSD-3-Clause); `pdf` y `printing` (Apache-2.0); `permission_handler` (MIT); `path_provider` (BSD-3-Clause); `intl` (BSD-3-Clause). Gráficos de marca creados específicamente para Señal Vial con `System.Drawing` sin recursos con copyright de terceros. |
| **Firma** | José Cortés *(firmar manualmente en la copia entregada si se requiere)* |
| **Fecha** | 29-12-2026 |

## Prompts y guía de revisión para el estudiante
Antes de la defensa oral, se recomienda repasar:
1. Cómo funciona el guard de rutas en `lib/app/app.dart` (`RF-28`).
2. Cómo `WriteBatch` asegura consistencia entre `inspecciones` y `senaleticas.estadoActual` en `lib/data/repositories/inspeccion_repository.dart`.
3. Cómo el debounce/lock `_isProcessing` + `_lastScanAt` evita lecturas duplicadas en `lib/features/qr_scanner/qr_scanner_screen.dart`.
4. Por qué el QR solo codifica `SIG-XXXX` (`RNF-08`) y cómo `.gitignore` evita filtrar credenciales (`RNF-01`).
