import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studia/studia_app.dart';
import 'package:flutter/material.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('shows the universal solver as the primary screen', (tester) async {
    await tester.view.setPhysicalSize(const Size(1200, 900));
    await tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(const StudiaApp());
    await tester.pumpAndSettle();

    expect(find.text('Разберёмся\nс любой задачей.'), findsOneWidget);
    expect(find.text('Подготовить запрос'), findsOneWidget);
    expect(find.text('Автоопределение'), findsOneWidget);
    await tester.view.resetPhysicalSize();
  });

  testWidgets('saves a request to local history and can repeat it', (tester) async {
    await tester.view.setPhysicalSize(const Size(1200, 900));
    await tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(const StudiaApp());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'Решить 2x + 5 = 13');
    await tester.tap(find.text('Подготовить запрос'));
    await tester.pumpAndSettle();

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('studia.solver.history.v1'), contains('2x + 5 = 13'));
    expect(find.textContaining('запрос сохранён'), findsOneWidget);

    await tester.tap(find.text('История'));
    await tester.pumpAndSettle();
    expect(find.textContaining('2x + 5 = 13'), findsOneWidget);
    await tester.view.resetPhysicalSize();
  });

  testWidgets('opens subjects and searchable reference library', (tester) async {
    await tester.view.setPhysicalSize(const Size(1200, 900));
    await tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(const StudiaApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Предметы').first);
    await tester.pumpAndSettle();
    expect(find.text('Компьютерные сети'), findsOneWidget);

    await tester.tap(find.text('Библиотека').first);
    await tester.pumpAndSettle();
    expect(find.text('Закон Ома'), findsOneWidget);
    await tester.view.resetPhysicalSize();
  });
}
