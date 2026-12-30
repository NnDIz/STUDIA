import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studia/screens/subject_tools_screen.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> selectTool(WidgetTester tester, String value) async {
    final field = tester.widget<DropdownButtonFormField<String>>(find.byType(DropdownButtonFormField<String>));
    field.onChanged!(value);
    await tester.pumpAndSettle();
  }

  testWidgets('calculates a linear equation locally and shows steps', (tester) async {
    tester.view.physicalSize = const Size(900, 1200);
    tester.view.devicePixelRatio = 1;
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
    tester.view.physicalSize = const Size(900, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: SubjectToolsScreen()));
    await tester.pumpAndSettle();
    await selectTool(tester, 'Сети · IPv4-подсеть');
    await tester.tap(find.text('Вычислить'));
    await tester.pumpAndSettle();

    expect(find.textContaining('192.168.1.0/24'), findsOneWidget);
    expect(find.textContaining('192.168.1.255'), findsOneWidget);
  });
  testWidgets('quadratic equation selection uses quadratic solver', (tester) async {
    tester.view.physicalSize = const Size(900, 1200);
    tester.view.devicePixelRatio = 1;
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


  testWidgets('chemistry molar mass tool calculates a formula', (tester) async {
    tester.view.physicalSize = const Size(900, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: SubjectToolsScreen()));
    await tester.pumpAndSettle();
    await selectTool(tester, 'Химия · молярная масса');
    await tester.enterText(find.byType(TextField).first, 'H2SO4');
    await tester.tap(find.text('Вычислить'));
    await tester.pumpAndSettle();

    expect(find.text('M(H2SO4) = 98.072 г/моль'), findsOneWidget);
  });

  testWidgets('arithmetic progression sum is available in the subject tools', (tester) async {
    tester.view.physicalSize = const Size(900, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: SubjectToolsScreen()));
    await tester.pumpAndSettle();
    await selectTool(tester, 'Математика · арифметическая прогрессия · сумма');
    await tester.tap(find.text('Вычислить'));
    await tester.pumpAndSettle();

    expect(find.text('Sₙ = 143'), findsOneWidget);
  });

  testWidgets('logarithm tool is available in the subject tools', (tester) async {
    tester.view.physicalSize = const Size(900, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: SubjectToolsScreen()));
    await tester.pumpAndSettle();
    await selectTool(tester, 'Математика · логарифм');
    await tester.enterText(find.byType(TextField).first, '2');
    await tester.enterText(find.byType(TextField).last, '8');
    await tester.tap(find.text('Вычислить'));
    await tester.pumpAndSettle();

    expect(find.text('logₐ(b) = 3'), findsOneWidget);
  });

}
