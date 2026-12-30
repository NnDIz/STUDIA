import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'school_lesson_catalog.dart';

class SchoolLessonProgress {
  final String lessonKey;
  final int attempts;
  final int correctAttempts;
  final bool completed;
  final DateTime? lastAttempt;

  const SchoolLessonProgress({
    required this.lessonKey,
    required this.attempts,
    required this.correctAttempts,
    required this.completed,
    required this.lastAttempt,
  });

  double get accuracy => attempts == 0 ? 0 : correctAttempts / attempts;

  Map<String, Object?> toJson() => {
    'lessonKey': lessonKey,
    'attempts': attempts,
    'correctAttempts': correctAttempts,
    'completed': completed,
    'lastAttempt': lastAttempt?.toIso8601String(),
  };

  factory SchoolLessonProgress.fromJson(Map<String, dynamic> json) =>
      SchoolLessonProgress(
        lessonKey: json['lessonKey'] as String,
        attempts: json['attempts'] as int? ?? 0,
        correctAttempts: json['correctAttempts'] as int? ?? 0,
        completed: json['completed'] as bool? ?? false,
        lastAttempt: DateTime.tryParse(json['lastAttempt'] as String? ?? ''),
      );
}

class SchoolProgressStore {
  static const _storageKey = 'studia.school.lesson.progress.v1';

  static Future<Map<String, SchoolLessonProgress>> load() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_storageKey);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      final records = <String, SchoolLessonProgress>{};
      for (final item in decoded) {
        final record = SchoolLessonProgress.fromJson(item as Map<String, dynamic>);
        records[record.lessonKey] = record;
      }
      return records;
    } on FormatException {
      return {};
    } on TypeError {
      return {};
    }
  }

  static Future<void> recordAttempt(SchoolLesson lesson, {required bool correct}) async {
    final records = await load();
    final previous = records[lesson.key];
    records[lesson.key] = SchoolLessonProgress(
      lessonKey: lesson.key,
      attempts: (previous?.attempts ?? 0) + 1,
      correctAttempts: (previous?.correctAttempts ?? 0) + (correct ? 1 : 0),
      completed: (previous?.completed ?? false) || correct,
      lastAttempt: DateTime.now(),
    );
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _storageKey,
      jsonEncode(records.values.map((record) => record.toJson()).toList()),
    );
  }

  static Future<void> clear() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_storageKey);
  }
}
