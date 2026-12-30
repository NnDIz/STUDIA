import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/saved_solution.dart';

class SavedSolutionRepository {
  static const storageKey = 'studia.solver.solutions.v1';
  static const maxSolutions = 200;

  Future<List<SavedSolution>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(storageKey);
    if (raw == null) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map>()
          .map((item) => SavedSolution.fromJson(
                item.map((key, value) => MapEntry(key.toString(), value)),
              ))
          .where((item) => item.question.trim().isNotEmpty && item.answer.trim().isNotEmpty)
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } catch (_) {
      return [];
    }
  }

  Future<List<SavedSolution>> save(SavedSolution solution) async {
    final entries = await load();
    final next = [
      solution,
      ...entries.where((entry) => entry.id != solution.id),
    ].take(maxSolutions).toList();
    await _write(next);
    return next;
  }

  Future<List<SavedSolution>> delete(String id) async {
    final entries = await load();
    final next = entries.where((entry) => entry.id != id).toList();
    await _write(next);
    return next;
  }

  Future<void> _write(List<SavedSolution> entries) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      storageKey,
      jsonEncode(entries.map((entry) => entry.toJson()).toList()),
    );
  }
}
