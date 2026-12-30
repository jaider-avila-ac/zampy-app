import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zammpy_app/modules/auth/components/campos_codigo.dart';
import 'package:zammpy_app/modules/auth/pages/verify_email_code_page.dart';

void main() {
  testWidgets('la verificación usa el diseño claro y cabe en un celular angosto', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(
      home: VerifyEmailCodePage(email: 'ana@correo.com', fresh: true),
    ));
    expect(tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor, Colors.white);
    expect(find.byType(CamposCodigo), findsOneWidget);
    expect(find.textContaining('ana@correo.com'), findsOneWidget);
    expect(find.text('Podrás pedir otro en 5:00'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
