import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studia/studia_app.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('shows the universal solver as the primary screen', (tester) async {
    await tester.pumpWidget(const StudiaApp());
    await tester.pumpAndSettle();

    expect(find.text('Разберёмся\nс любой задачей.'), findsOneWidget);
    expect(find.text('Сохранить запрос в историю'), findsOneWidget);
    expect(find.text('Автоопределение'), findsOneWidget);
  });

  testWidgets('saves a request to local history and can repeat it', (tester) async {
    await tester.pumpWidget(const StudiaApp());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'Решить 2x + 5 = 13');
    await tester.ensureVisible(find.text('Сохранить запрос в историю'));
    await tester.tap(find.text('Сохранить запрос в историю'));
    await tester.pumpAndSettle();

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('studia.solver.history.v1'), contains('2x + 5 = 13'));
    expect(find.textContaining('Запрос сохранён'), findsOneWidget);

    await tester.tap(find.text('История'));
    await tester.pumpAndSettle();
    expect(find.textContaining('2x + 5 = 13'), findsOneWidget);
  });

  testWidgets('opens subjects and reference library', (tester) async {
    await tester.pumpWidget(const StudiaApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Предметы').first);
    await tester.pumpAndSettle();
    expect(find.text('Точные науки'), findsOneWidget);
    await tester.tap(find.text('IT и инженерия'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Компьютерные сети'));
    await tester.tap(find.text('Компьютерные сети'));
    await tester.pumpAndSettle();
    expect(find.text('Расчёт подсетей и масок'), findsOneWidget);
    await tester.tap(find.text('Расчёт подсетей и масок'));
    await tester.pumpAndSettle();
    expect(find.text('Предмет: Компьютерные сети. Тип задания: Расчёт подсетей и масок. Помоги выполнить задачу пошагово, объясни ход решения и проверь результат.'), findsOneWidget);

    await tester.tap(find.text('Библиотека').first);
    await tester.pumpAndSettle();
    expect(find.text('Закон Ома'), findsOneWidget);
  });
}
