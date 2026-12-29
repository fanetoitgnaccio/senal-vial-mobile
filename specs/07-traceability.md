# 07 — Matriz de Trazabilidad (RF → HU → Spec → Implementación → Prueba → Evidencia)

| RF | Historia | Especificación | Implementación principal | Prueba | Evidencia |
|---|---|---|---|---|---|
| **RF-28** | HU-01 | `01-requirements.md`, `03-architecture.md` | `lib/features/auth/`, `lib/data/repositories/auth_repository.dart`, `lib/app/routes.dart` | TC-01, TC-02, TC-03 | `test/`, captura login / `docs/matriz-pruebas.md` |
| **RF-29** | HU-02 | `01-requirements.md`, `04-data-model.md`, `05-ui-spec.md` | `lib/features/senaleticas/presentation/senaleticas_list_screen.dart`, `lib/data/repositories/senaletica_repository.dart` | TC-04a | `test/`, captura listado Firestore |
| **RF-30** | HU-03 | `01-requirements.md`, `04-data-model.md`, `05-ui-spec.md` | `lib/features/senaleticas/presentation/crear_senaletica_screen.dart`, `lib/shared/utils/validators.dart` | TC-04a, TC-11 | `test/validators_test.dart`, captura alta |
| **RF-31** | HU-06 | `01-requirements.md`, `05-ui-spec.md` | `lib/features/inspecciones/presentation/crear_inspeccion_screen.dart` (`image_picker`) | TC-07, TC-08 | Captura vista previa cámara real |
| **RF-32** | HU-06 | `01-requirements.md`, `04-data-model.md`, `storage.rules` | `lib/data/repositories/storage_repository.dart`, `lib/features/inspecciones/inspeccion_controller.dart` | TC-09, TC-11 | Evidencia ruta Storage + documento Firestore |
| **RF-33** | HU-05 | `01-requirements.md`, `05-ui-spec.md` | `lib/features/qr_scanner/qr_scanner_screen.dart` (`mobile_scanner`) | TC-05, TC-06, TC-07 | Video demo / captura escáner |
| **RF-34** | HU-06 | `01-requirements.md`, `04-data-model.md`, `firestore.rules` | `lib/data/repositories/inspeccion_repository.dart`, `lib/data/models/inspeccion.dart` | TC-09, TC-11 | `test/models_test.dart`, documento Firestore |
| **RF-35** | HU-06 | `01-requirements.md`, `04-data-model.md` | `lib/data/models/estado_conservacion.dart`, `WriteBatch` en `inspeccion_repository.dart` | TC-09 | `test/models_test.dart`, cambio estado en ficha |
| **RF-37** | HU-06 | `01-requirements.md`, `05-ui-spec.md` | `crear_inspeccion_screen.dart`, `validators.dart` | TC-09 | `test/validators_test.dart`, captura formulario |
| **RF-41** | HU-04 | `01-requirements.md`, `04-data-model.md` | `lib/features/senaleticas/presentation/senaletica_qr_screen.dart` (`qr_flutter`) | TC-04b | Captura QR generado (`SIG-XXXX`) |
| **RF-42** | HU-04 | `01-requirements.md`, `03-architecture.md` | `lib/data/services/qr_export_service.dart` (`share_plus`, `pdf`, `printing`) | TC-04b | Exportación PNG / PDF |
| **RF-43** | HU-05 | `01-requirements.md`, `05-ui-spec.md` | `lib/features/qr_scanner/qr_scanner_screen.dart` | TC-05, TC-06 | Lectura real QR en video demo |
| **RF-44** | HU-05 | `01-requirements.md`, `05-ui-spec.md` | `lib/features/senaleticas/presentation/senaletica_detail_screen.dart` | TC-05 | Navegación automática a ficha |
| **RF-45** | HU-07 | `01-requirements.md`, `04-data-model.md`, `firestore.indexes.json` | `lib/features/inspecciones/presentation/historial_inspecciones_widget.dart` | TC-10 | Captura historial descendente |
