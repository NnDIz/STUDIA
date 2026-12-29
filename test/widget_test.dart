import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studia/studia_app.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('renders the STUDIA workspace and primary sections', (tester) async {
    await tester.view.setPhysicalSize(const Size(1200, 900));
    await tester.view.setDevicePixelRatio(1);
    await tester.pumpWidget(const StudiaApp());
    await tester.pumpAndSettle();

    expect(find.text('STUDIA'), findsOneWidget);
    expect(find.text('УЧИСЬ УМНЕЕ'), findsOneWidget);

    await tester.tap(find.text('Предметы').first);
    await tester.pumpAndSettle();
    expect(find.text('Математика'), findsOneWidget);

    await tester.view.resetPhysicalSize();
    await tester.view.resetDevicePixelRatio();
  });

  testWidgets('shows solver as an explicitly unconnected integration', (tester) async {
    await tester.view.setPhysicalSize(const Size(1200, 900));
    await tester.view.setDevicePixelRatio(1);
    await tester.pumpWidget(const StudiaApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Решатель').first);
    await tester.pumpAndSettle();
    expect(find.text('ИИ-решение пока не подключено'), findsOneWidget);

    await tester.view.resetPhysicalSize();
    await tester.view.resetDevicePixelRatio();
  });
}
