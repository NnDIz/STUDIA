import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studia/studia_app.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('shows the universal solver as the primary screen', (tester) async {
    await tester.pumpWidget(const StudiaApp());
    await tester.pumpAndSettle();

    expect(find.text('От вопроса —\nк пониманию.'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Объясни закон Ома');
    await tester.scrollUntilVisible(find.text('Автоопределение'), 250, scrollable: find.byType(Scrollable).first);
    expect(find.text('Автоопределение'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Решить с помощью ИИ'), 250, scrollable: find.byType(Scrollable).first);
    expect(find.text('Решить с помощью ИИ'), findsOneWidget);
    await tester.tap(find.text('Решить с помощью ИИ'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.textContaining('Сервер ИИ ещё не настроен'), 150, scrollable: find.byType(Scrollable).first);
    expect(find.textContaining('Сервер ИИ ещё не настроен'), findsOneWidget);
  });

  testWidgets('saves a request to local history and can repeat it', (tester) async {
    await tester.pumpWidget(const StudiaApp());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'Решить 2x + 5 = 13');
    await tester.scrollUntilVisible(find.text('Только сохранить запрос'), 250, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Только сохранить запрос'));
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
    await tester.enterText(find.byType(TextField).first, 'Расчёт подсетей и масок');
    await tester.pumpAndSettle();
    expect(find.text('Расчёт подсетей и масок'), findsOneWidget);

    await tester.tap(find.text('Библиотека').first);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Закон Ома'), 200, scrollable: find.byType(Scrollable).first);
    expect(find.text('Закон Ома'), findsOneWidget);
  });

  testWidgets('shows saved full solutions and opens their detail view', (tester) async {
    SharedPreferences.setMockInitialValues({
      'studia.solver.solutions.v1': '[{"id":"saved-1","question":"Решить 2x + 5 = 13","answer":"Шаг 1. Переносим 5.\\nШаг 2. x = 4","subject":"Математика","mode":"Пошаговое решение","createdAt":"2026-12-29T10:00:00.000"}]',
    });
    await tester.pumpWidget(const StudiaApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Решения').first);
    await tester.pumpAndSettle();

    expect(find.text('1 сохранённых решений'), findsOneWidget);
    expect(find.text('Решить 2x + 5 = 13'), findsOneWidget);
    await tester.tap(find.text('Решить 2x + 5 = 13'));
    await tester.pumpAndSettle();

    expect(find.text('ПОЛНОЕ РЕШЕНИЕ'), findsOneWidget);
    expect(find.textContaining('Шаг 1. Переносим 5.'), findsOneWidget);
    expect(find.text('Копировать'), findsOneWidget);
  });
}
