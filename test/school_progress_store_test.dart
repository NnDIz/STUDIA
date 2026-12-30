import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studia/data/school_lesson_catalog.dart';
import 'package:studia/data/school_progress_store.dart';
import 'package:studia/screens/school_progress_screen.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('records attempts, correctness and completion across reloads', () async {
    final lesson = SchoolLessonCatalog.find(7, 'Алгебра', 'Линейные уравнения')!;

    await SchoolProgressStore.recordAttempt(lesson, correct: false);
    await SchoolProgressStore.recordAttempt(lesson, correct: true);

    final records = await SchoolProgressStore.load();
    final record = records[lesson.key]!;

    expect(record.attempts, 2);
    expect(record.correctAttempts, 1);
    expect(record.completed, isTrue);
    expect(record.accuracy, 0.5);
    final events = await SchoolProgressStore.loadEvents();
    expect(events, hasLength(2));
    expect(events.map((event) => event.correct), [false, true]);

    final reloaded = await SchoolProgressStore.load();
    expect(reloaded[lesson.key]!.completed, isTrue);
    expect(reloaded[lesson.key]!.attempts, 2);
  });

  test('does not mark a lesson complete after incorrect answers only', () async {
    final lesson = SchoolLessonCatalog.find(8, 'Физика', 'Закон Ома')!;
    await SchoolProgressStore.recordAttempt(lesson, correct: false);

    final record = (await SchoolProgressStore.load())[lesson.key]!;
    expect(record.completed, isFalse);
    expect(record.correctAttempts, 0);
    expect(record.accuracy, 0);
  });

  test('clears local progress', () async {
    final lesson = SchoolLessonCatalog.find(1, 'Математика', 'Сложение и вычитание до 10')!;
    await SchoolProgressStore.recordAttempt(lesson, correct: true);
    await SchoolProgressStore.clear();

    expect(await SchoolProgressStore.load(), isEmpty);
    expect(await SchoolProgressStore.loadEvents(), isEmpty);
  });
  testWidgets('progress dashboard displays saved lesson history', (tester) async {
    final lesson = SchoolLessonCatalog.find(7, 'Алгебра', 'Линейные уравнения')!;
    await SchoolProgressStore.recordAttempt(lesson, correct: true);

    await tester.pumpWidget(MaterialApp(
      theme: ThemeData.dark(),
      home: SchoolProgressScreen(),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Мой прогресс'), findsOneWidget);
    expect(find.text('Освоено уроков'), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('ГРАФИКИ ОБУЧЕНИЯ'), 400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('ГРАФИКИ ОБУЧЕНИЯ'), findsOneWidget);
    expect(find.text('Активность за 7 дней'), findsOneWidget);
    expect(find.text('Точность по предметам'), findsOneWidget);
    expect(find.text('Освоение по классам'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Линейные уравнения'), 500,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Линейные уравнения'), findsOneWidget);
  });

}