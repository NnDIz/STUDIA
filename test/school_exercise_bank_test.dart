import 'package:flutter_test/flutter_test.dart';
import 'package:studia/data/school_exercise_bank.dart';
import 'package:studia/data/school_lesson_catalog.dart';

void main() {
  test('provides multiple exercise formats and difficulty levels for key lessons', () {
    final lesson = SchoolLessonCatalog.find(7, 'Алгебра', 'Линейные уравнения')!;
    final exercises = SchoolExerciseBank.forLesson(lesson);
    expect(exercises.length, greaterThanOrEqualTo(3));
    expect(exercises.map((e) => e.kind).toSet(), containsAll([
      SchoolExerciseKind.calculation,
      SchoolExerciseKind.wordProblem,
      SchoolExerciseKind.reverseProblem,
    ]));
    expect(exercises.map((e) => e.difficulty).toSet(), containsAll(['Базовый', 'Средний', 'Повышенный']));
  });

  test('checks accepted answers and rejects incorrect or empty answers', () {
    final lesson = SchoolLessonCatalog.find(8, 'Физика', 'Закон Ома')!;
    final exercise = SchoolExerciseBank.forLesson(lesson).first;
    expect(exercise.check('12'), isTrue);
    expect(exercise.check('  '), isFalse);
    expect(exercise.check('14'), isFalse);
  });

  test('every curated exercise has a prompt, hint and worked solution', () {
    for (final lesson in SchoolLessonCatalog.lessons) {
      for (final exercise in SchoolExerciseBank.forLesson(lesson)) {
        expect(exercise.prompt, isNotEmpty);
        expect(exercise.hint, isNotEmpty);
        expect(exercise.solutionSteps, isNotEmpty);
        expect(exercise.acceptedAnswers, isNotEmpty);
      }
    }
  });
  test('supports multiple-choice and error-analysis exercise formats', () {
    final gradeTwo = SchoolLessonCatalog.find(2, 'Математика', 'Табличное умножение')!;
    final choice = SchoolExerciseBank.forLesson(gradeTwo).firstWhere(
      (exercise) => exercise.kind == SchoolExerciseKind.multipleChoice,
    );
    expect(choice.options, hasLength(3));
    expect(choice.check('6 + 6 + 6'), isTrue);
    expect(choice.check('6 + 3'), isFalse);

    final gradeThree = SchoolLessonCatalog.find(3, 'Математика', 'Таблица умножения и деления')!;
    final errorTask = SchoolExerciseBank.forLesson(gradeThree).firstWhere(
      (exercise) => exercise.kind == SchoolExerciseKind.errorAnalysis,
    );
    expect(errorTask.check('1'), isTrue);
  });

  test('expands practice across all prepared lesson topics', () {
    for (final lesson in SchoolLessonCatalog.lessons) {
      expect(SchoolExerciseBank.forLesson(lesson).length, greaterThanOrEqualTo(3),
        reason: 'Missing varied tasks for ${lesson.grade} grade: ${lesson.topic}');
    }
  });

}
