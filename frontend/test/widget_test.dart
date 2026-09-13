import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tienda_online_app/main.dart';

void main() {
  testWidgets('Muestra la pantalla de login cuando no hay sesión', (WidgetTester tester) async {
    await tester.pumpWidget(const TiendaOnlineApp());
    await tester.pump();

    expect(find.text('Tienda Online'), findsOneWidget);
    expect(find.byType(TextFormField), findsWidgets);
  });
}
