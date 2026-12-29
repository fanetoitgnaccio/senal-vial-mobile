import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:senal_vial_mobile/app/app.dart';
import 'package:senal_vial_mobile/app/routes.dart';
import 'package:senal_vial_mobile/data/models/estado_conservacion.dart';
import 'package:senal_vial_mobile/features/auth/auth_controller.dart';
import 'package:senal_vial_mobile/shared/widgets/brand_logo.dart';
import 'package:senal_vial_mobile/shared/widgets/status_badge.dart';

void main() {
  testWidgets('StatusBadge renders controlled state label', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: StatusBadge(estado: EstadoConservacion.bueno),
        ),
      ),
    );
    expect(find.text('BUENO'), findsOneWidget);
  });

  testWidgets('BrandLogo renders corporate title', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: BrandLogo(),
        ),
      ),
    );
    expect(find.text('SEÑAL VIAL'), findsOneWidget);
  });

  testWidgets('Unauthenticated user sees Login and cannot open private route', (
    tester,
  ) async {
    final auth = AuthController();
    await tester.pumpWidget(SenalVialApp(authControllerOverride: auth));
    await tester.pumpAndSettle();

    expect(find.text('Acceso Técnico'), findsOneWidget);
    expect(find.text('Iniciar sesión'), findsOneWidget);

    // Intento de navegar a una ruta privada sin sesión (RF-28 / TC-03)
    final navigatorState = tester.state<NavigatorState>(find.byType(Navigator));
    navigatorState.pushNamed(AppRoutes.home);
    await tester.pumpAndSettle();

    expect(find.text('Acceso Técnico'), findsOneWidget);
  });
}
