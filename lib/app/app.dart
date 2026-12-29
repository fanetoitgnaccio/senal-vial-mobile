import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/models/inspeccion.dart';
import '../data/models/senaletica.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/inspeccion_repository.dart';
import '../data/repositories/senaletica_repository.dart';
import '../features/auth/auth_controller.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/home/home_screen.dart';
import '../features/inspecciones/inspeccion_controller.dart';
import '../features/inspecciones/presentation/crear_inspeccion_screen.dart';
import '../features/inspecciones/presentation/inspeccion_confirmacion_screen.dart';
import '../features/qr_scanner/qr_scanner_screen.dart';
import '../features/senaleticas/presentation/crear_senaletica_screen.dart';
import '../features/senaleticas/presentation/senaletica_detail_screen.dart';
import '../features/senaleticas/presentation/senaletica_qr_screen.dart';
import '../features/senaleticas/presentation/senaleticas_list_screen.dart';
import '../features/senaleticas/senaletica_controller.dart';
import 'routes.dart';
import 'theme.dart';

/// Raíz de la aplicación Señal Vial con inyección de dependencias y rutas protegidas (RF-28).
class SenalVialApp extends StatelessWidget {
  const SenalVialApp({
    super.key,
    this.authControllerOverride,
  });

  final AuthController? authControllerOverride;

  @override
  Widget build(BuildContext context) {
    final senaleticaRepo = SenaleticaRepository();
    final inspeccionRepo = InspeccionRepository();

    return MultiProvider(
      providers: [
        Provider<SenaleticaRepository>.value(value: senaleticaRepo),
        Provider<InspeccionRepository>.value(value: inspeccionRepo),
        if (authControllerOverride != null)
          ChangeNotifierProvider<AuthController>.value(
            value: authControllerOverride!,
          )
        else
          ChangeNotifierProvider<AuthController>(
            create: (_) => AuthController(repository: AuthRepository()),
          ),
        ChangeNotifierProvider<SenaleticaController>(
          create: (_) => SenaleticaController(repository: senaleticaRepo),
        ),
        ChangeNotifierProvider<InspeccionController>(
          create: (_) => InspeccionController(repository: inspeccionRepo),
        ),
      ],
      child: Builder(
        builder: (context) {
          final auth = context.watch<AuthController>();
          return MaterialApp(
            title: 'Señal Vial',
            debugShowCheckedModeBanner: false,
            theme: SenalVialTheme.lightTheme,
            home: auth.isAuthenticated
                ? const HomeScreen()
                : const LoginScreen(),
            onGenerateRoute: (settings) {
              final isAuthed = context.read<AuthController>().isAuthenticated;
              final name = settings.name ?? AppRoutes.login;

              // Guard de seguridad: ninguna pantalla privada es accesible sin sesión (RF-28).
              if (!isAuthed && name != AppRoutes.login) {
                return MaterialPageRoute<void>(
                  builder: (_) => const LoginScreen(),
                  settings: const RouteSettings(name: AppRoutes.login),
                );
              }

              switch (name) {
                case AppRoutes.login:
                  return MaterialPageRoute<void>(
                    builder: (_) => const LoginScreen(),
                    settings: settings,
                  );
                case AppRoutes.home:
                  return MaterialPageRoute<void>(
                    builder: (_) => const HomeScreen(),
                    settings: settings,
                  );
                case AppRoutes.senaleticas:
                  return MaterialPageRoute<void>(
                    builder: (_) => const SenaleticasListScreen(),
                    settings: settings,
                  );
                case AppRoutes.crearSenaletica:
                  return MaterialPageRoute<void>(
                    builder: (_) => const CrearSenaleticaScreen(),
                    settings: settings,
                  );
                case AppRoutes.scanner:
                  return MaterialPageRoute<void>(
                    builder: (_) => const QrScannerScreen(),
                    settings: settings,
                  );
                case AppRoutes.senaleticaDetalle:
                  final arg = settings.arguments;
                  if (arg is Senaletica) {
                    return MaterialPageRoute<void>(
                      builder: (_) => SenaleticaDetailScreen(
                        initialSenaletica: arg,
                      ),
                      settings: settings,
                    );
                  }
                  return MaterialPageRoute<void>(
                    builder: (_) => const SenaleticasListScreen(),
                  );
                case AppRoutes.senaleticaQr:
                  final arg = settings.arguments;
                  if (arg is Senaletica) {
                    return MaterialPageRoute<void>(
                      builder: (_) => SenaleticaQrScreen(senaletica: arg),
                      settings: settings,
                    );
                  }
                  return MaterialPageRoute<void>(
                    builder: (_) => const SenaleticasListScreen(),
                  );
                case AppRoutes.crearInspeccion:
                  final arg = settings.arguments;
                  if (arg is Senaletica) {
                    return MaterialPageRoute<void>(
                      builder: (_) => CrearInspeccionScreen(senaletica: arg),
                      settings: settings,
                    );
                  }
                  return MaterialPageRoute<void>(
                    builder: (_) => const SenaleticasListScreen(),
                  );
                case AppRoutes.confirmacionInspeccion:
                  final arg = settings.arguments;
                  if (arg is Map<String, dynamic> &&
                      arg['senaletica'] is Senaletica &&
                      arg['inspeccion'] is Inspeccion) {
                    return MaterialPageRoute<void>(
                      builder: (_) => InspeccionConfirmacionScreen(
                        senaletica: arg['senaletica'] as Senaletica,
                        inspeccion: arg['inspeccion'] as Inspeccion,
                      ),
                      settings: settings,
                    );
                  }
                  return MaterialPageRoute<void>(
                    builder: (_) => const HomeScreen(),
                  );
                default:
                  return MaterialPageRoute<void>(
                    builder: (_) => const HomeScreen(),
                  );
              }
            },
          );
        },
      ),
    );
  }
}
