import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studia/models/saved_solution.dart';
import 'package:studia/services/saved_solution_repository.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('persists and reloads the complete question and answer', () async {
    final repository = SavedSolutionRepository();
    final solution = SavedSolution.create(
      question: 'Решить 2x + 5 = 13',
      answer: '2x = 8\\nx = 4',
      subject: 'Математика',
      mode: 'Пошаговое решение',
    );

    await repository.save(solution);
    final loaded = await repository.load();

    expect(loaded, hasLength(1));
    expect(loaded.single.id, solution.id);
    expect(loaded.single.question, solution.question);
    expect(loaded.single.answer, solution.answer);
    expect(loaded.single.subject, 'Математика');
  });

  test('deletes only the selected saved solution', () async {
    final repository = SavedSolutionRepository();
    final first = SavedSolution.create(
      question: 'Задача 1', answer: 'Ответ 1', subject: 'Физика', mode: 'Решение',
    );
    final second = SavedSolution.create(
      question: 'Задача 2', answer: 'Ответ 2', subject: 'Химия', mode: 'Решение',
    );
    await repository.save(first);
    await repository.save(second);

    final remaining = await repository.delete(first.id);

    expect(remaining, hasLength(1));
    expect(remaining.single.id, second.id);
  });

  test('caps storage at 200 newest solutions', () async {
    final initial = List.generate(200, (i) => {
      'id': 'old-$i',
      'question': 'Question $i',
      'answer': 'Answer $i',
      'subject': 'Math',
      'mode': 'Step by step',
      'createdAt': DateTime.utc(2026, 1, 1).add(Duration(minutes: i)).toIso8601String(),
    });
    SharedPreferences.setMockInitialValues({
      SavedSolutionRepository.storageKey: jsonEncode(initial),
    });
    final repository = SavedSolutionRepository();
    await repository.save(SavedSolution.create(
      question: 'Newest question',
      answer: 'Newest answer',
      subject: 'Math',
      mode: 'Step by step',
    ));

    final loaded = await repository.load();
    expect(loaded, hasLength(200));
    expect(loaded.first.question, 'Newest question');
  });
}
