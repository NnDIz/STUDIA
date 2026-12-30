import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studia/data/school_curriculum.dart';
import 'package:studia/data/school_lesson_catalog.dart';
import 'package:studia/screens/school_lesson_screen.dart';
import 'package:studia/screens/school_learning_screen.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  group('SchoolLessonCatalog', () {
    test('finds curated lessons for representative grades', () {
      expect(SchoolLessonCatalog.find(1, 'Математика', 'Сложение и вычитание до 10'), isNotNull);
      expect(SchoolLessonCatalog.find(2, 'Математика', 'Табличное умножение'), isNotNull);
      expect(SchoolLessonCatalog.find(4, 'Математика', 'Скорость, время и расстояние'), isNotNull);
      expect(SchoolLessonCatalog.find(5, 'Математика', 'Сложение и вычитание дробей'), isNotNull);
      expect(SchoolLessonCatalog.find(8, 'Физика', 'Закон Ома'), isNotNull);
      expect(SchoolLessonCatalog.find(11, 'Алгебра и начала математического анализа', 'Первообразная и интеграл'), isNotNull);
    });

    test('checks equivalent numeric and fraction answer formats', () {
      final lesson = SchoolLessonCatalog.find(5, 'Математика', 'Сложение и вычитание дробей')!;
      expect(SchoolLessonCatalog.checkAnswer(lesson, '1/2'), isTrue);
      expect(SchoolLessonCatalog.checkAnswer(lesson, '0,5'), isTrue);
      expect(SchoolLessonCatalog.checkAnswer(lesson, '2/3'), isFalse);
      expect(SchoolLessonCatalog.checkAnswer(lesson, '  '), isFalse);
    });
  });

  group('SchoolCurriculum', () {
    test('provides subjects and topics for every grade 1 through 11', () {
      for (var grade = 1; grade <= 11; grade++) {
        final subjects = SchoolCurriculum.forGrade(grade);
        expect(subjects, isNotEmpty, reason: 'Grade $grade has no subjects');
        expect(subjects.every((subject) => subject.topics.isNotEmpty), isTrue);
      }
    });

    test('separates primary, middle and senior school stages', () {
      expect(SchoolCurriculum.stages['Начальная школа'], [1, 2, 3, 4]);
      expect(SchoolCurriculum.stages['Основная школа'], [5, 6, 7, 8, 9]);
      expect(SchoolCurriculum.stages['Старшая школа'], [10, 11]);
    });

    test('includes grade-appropriate mathematics progression', () {
      expect(
        SchoolCurriculum.forGrade(1)
            .firstWhere((s) => s.name == 'Математика')
            .topics,
        contains('Сложение и вычитание до 10'),
      );
      expect(
        SchoolCurriculum.forGrade(9)
            .firstWhere((s) => s.name == 'Алгебра')
            .topics,
        contains('Арифметическая прогрессия'),
      );
      expect(
        SchoolCurriculum.forGrade(11)
            .firstWhere((s) => s.name.startsWith('Алгебра'))
            .topics,
        contains('Первообразная и интеграл'),
      );
    });

    test('adds foreign language and school-wide subjects at senior level', () {
      final names = SchoolCurriculum.additionalForGrade(11)
          .map((s) => s.name)
          .toList();
      expect(names, contains('Иностранный язык'));
      expect(names, contains('Обществознание'));
      expect(names, contains('Физическая культура'));
    });

    test('returns no subjects outside school grades', () {
      expect(SchoolCurriculum.forGrade(0), isEmpty);
      expect(SchoolCurriculum.forGrade(12), isEmpty);
      expect(SchoolCurriculum.additionalForGrade(12), isEmpty);
    });
  });

  testWidgets('school screen passes selected grade, subject, topic and learning mode',
      (tester) async {
    tester.view.physicalSize = const Size(900, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    String? selectedSubject;
    String? selectedPrompt;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: SchoolLearningScreen(onTaskSelected: (subject, prompt) {
          selectedSubject = subject;
          selectedPrompt = prompt;
        }),
      ),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.text('9 класс'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Алгебра').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Арифметическая прогрессия').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Объяснить тему с нуля'));
    await tester.pumpAndSettle();

    expect(selectedSubject, 'Алгебра');
    expect(selectedPrompt, contains('9'));
    expect(selectedPrompt, contains('Арифметическая прогрессия'));
    expect(selectedPrompt, contains('Объяснить тему с нуля'));
  });
  testWidgets('offline lesson displays worked example and checks an answer',
      (tester) async {
    final lesson = SchoolLessonCatalog.find(7, 'Алгебра', 'Линейные уравнения')!;
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData.dark(),
      home: SchoolLessonScreen(lesson: lesson),
    ));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('ПРОВЕРЬ СЕБЯ'), 400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('ПРОВЕРЬ СЕБЯ'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '5');
    await tester.tap(find.text('Проверить ответ'));
    await tester.pumpAndSettle();
    expect(find.text('Верно! Отличная работа.'), findsOneWidget);
  });

}