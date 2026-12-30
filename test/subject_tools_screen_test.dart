import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studia/screens/subject_tools_screen.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('calculates a linear equation locally and shows steps', (tester) async {
    await tester.view.setPhysicalSize(const Size(900, 1200));
    await tester.view.setDevicePixelRatio(1);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: SubjectToolsScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Вычислить'));
    await tester.pumpAndSettle();

    expect(find.text('x = 4'), findsOneWidget);
    expect(find.text('ХОД РЕШЕНИЯ'), findsOneWidget);
    expect(find.text('ОТВЕТ'), findsOneWidget);
  });

  testWidgets('calculates an IPv4 subnet', (tester) async {
    await tester.view.setPhysicalSize(const Size(900, 1200));
    await tester.view.setDevicePixelRatio(1);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: SubjectToolsScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Сети · IPv4-подсеть').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Вычислить'));
    await tester.pumpAndSettle();

    expect(find.textContaining('192.168.1.0/24'), findsOneWidget);
    expect(find.textContaining('192.168.1.255'), findsOneWidget);
  });
  testWidgets('quadratic equation selection uses quadratic solver', (tester) async {
    await tester.view.setPhysicalSize(const Size(900, 1200));
    await tester.view.setDevicePixelRatio(1);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: SubjectToolsScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Математика · квадратное уравнение').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Вычислить'));
    await tester.pumpAndSettle();

    expect(find.text('Действительных корней нет.'), findsOneWidget);
  });

}
