import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/study_entry.dart';

class StudyRepository {
  static const _tasksKey = 'studia.tasks.v2';
  static const _notesKey = 'studia.notes.v2';

  Future<List<StudyEntry>> loadTasks() => _load(_tasksKey, legacyKey: 'tasks');
  Future<List<StudyEntry>> loadNotes() => _load(_notesKey, legacyKey: 'notes');

  Future<List<StudyEntry>> _load(String key, {required String legacyKey}) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = prefs.getString(key);
    if (encoded != null) {
      try {
        final decoded = jsonDecode(encoded) as List<dynamic>;
        return decoded
            .whereType<Map<String, dynamic>>()
            .map(StudyEntry.fromJson)
            .where((entry) => entry.text.trim().isNotEmpty)
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      } catch (_) {
        return [];
      }
    }

    // One-time migration from the original 0.1.0 string lists.
    final legacy = prefs.getStringList(legacyKey) ?? [];
    final migrated = legacy
        .where((text) => text.trim().isNotEmpty)
        .map(StudyEntry.create)
        .toList();
    if (migrated.isNotEmpty) await _save(key, migrated);
    return migrated;
  }

  Future<void> saveTasks(List<StudyEntry> entries) => _save(_tasksKey, entries);
  Future<void> saveNotes(List<StudyEntry> entries) => _save(_notesKey, entries);

  Future<void> _save(String key, List<StudyEntry> entries) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      key,
      jsonEncode(entries.map((entry) => entry.toJson()).toList()),
    );
  }
}
