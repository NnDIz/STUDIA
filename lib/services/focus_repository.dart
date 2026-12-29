import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/focus_session.dart';

class FocusRepository {
  static const _storageKey = 'studia.focus.sessions.v1';

  Future<List<FocusSession>> loadSessions() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = prefs.getString(_storageKey);
    if (encoded == null) return [];
    try {
      final decoded = jsonDecode(encoded) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(FocusSession.fromJson)
          .where((session) => session.minutes > 0)
          .toList()
        ..sort((a, b) => b.completedAt.compareTo(a.completedAt));
    } catch (_) {
      return [];
    }
  }

  Future<void> saveSession(FocusSession session) async {
    final sessions = await loadSessions();
    sessions.insert(0, session);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _storageKey,
      jsonEncode(sessions.map((item) => item.toJson()).toList()),
    );
  }
}
