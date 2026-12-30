import 'package:flutter/material.dart';
import '../data/school_lesson_catalog.dart';
import '../data/school_progress_store.dart';
import '../studia_app.dart';
import 'school_lesson_screen.dart';
import '../widgets/school_progress_charts.dart';

class SchoolProgressScreen extends StatefulWidget {
  const SchoolProgressScreen({super.key});

  @override
  State<SchoolProgressScreen> createState() => _SchoolProgressScreenState();
}

class _SchoolProgressScreenState extends State<SchoolProgressScreen> {
  late Future<_ProgressSnapshot> _progress;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  void _refresh() {
    _progress = _loadProgress();
  }

  Future<_ProgressSnapshot> _loadProgress() async => _ProgressSnapshot(
    await SchoolProgressStore.load(),
    await SchoolProgressStore.loadEvents(),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Мой прогресс'), backgroundColor: StudiaApp.ink),
    body: FutureBuilder<_ProgressSnapshot>(
      future: _progress,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final records = snapshot.data?.records ?? <String, SchoolLessonProgress>{};
        final events = snapshot.data?.events ?? <SchoolProgressEvent>[];
        final completed = records.values.where((record) => record.completed).length;
        final attempts = records.values.fold<int>(0, (sum, record) => sum + record.attempts);
        final correct = records.values.fold<int>(0, (sum, record) => sum + record.correctAttempts);
        final accuracy = attempts == 0 ? 0.0 : correct / attempts;
        final lessons = SchoolLessonCatalog.lessons
            .where((lesson) => records.containsKey(lesson.key))
            .toList()
          ..sort((a, b) {
            final aDate = records[a.key]!.lastAttempt;
            final bDate = records[b.key]!.lastAttempt;
            return (bDate ?? DateTime(2000)).compareTo(aDate ?? DateTime(2000));
          });

        return ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 30),
          children: [
            Container(
              padding: const EdgeInsets.all(19),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: const LinearGradient(colors: [Color(0xFF30245B), Color(0xFF172C45)]),
                border: Border.all(color: const Color(0xFF514580)),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('ТВОЯ УЧЕБНАЯ СТАТИСТИКА',
                  style: TextStyle(color: StudiaApp.cyan, fontSize: 9, letterSpacing: 1.4, fontWeight: FontWeight.w900)),
                const SizedBox(height: 14),
                Row(children: [
                  _metric('Освоено уроков', '$completed', Icons.school_outlined),
                  _metric('Попыток', '$attempts', Icons.edit_note_rounded),
                  _metric('Точность', '${(accuracy * 100).round()}%', Icons.track_changes_rounded),
                ]),
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: LinearProgressIndicator(
                    value: SchoolLessonCatalog.lessons.isEmpty ? 0 : completed / SchoolLessonCatalog.lessons.length,
                    minHeight: 7,
                    backgroundColor: Colors.white12,
                    color: StudiaApp.cyan,
                  ),
                ),
                const SizedBox(height: 6),
                Text('$completed из ${SchoolLessonCatalog.lessons.length} подготовленных уроков завершено',
                  style: const TextStyle(color: Colors.white60, fontSize: 10)),
              ]),
            ),
            const SizedBox(height: 22),
            SchoolProgressCharts(events: events, records: records),
            const SizedBox(height: 20),
            const Text('ИСТОРИЯ ЗАНЯТИЙ',
              style: TextStyle(color: Colors.white60, fontSize: 10, letterSpacing: 1.3, fontWeight: FontWeight.w900)),
            const SizedBox(height: 9),
            if (lessons.isEmpty)
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(color: StudiaApp.panel, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFF252B45))),
                child: const Column(children: [
                  Icon(Icons.auto_stories_outlined, color: StudiaApp.cyan, size: 32),
                  SizedBox(height: 10),
                  Text('Здесь пока пусто', style: TextStyle(fontWeight: FontWeight.w800)),
                  SizedBox(height: 5),
                  Text('Открой любой готовый урок и реши задание. STUDIA сохранит результат на этом устройстве.',
                    textAlign: TextAlign.center, style: TextStyle(color: Colors.white54, fontSize: 11, height: 1.5)),
                ]),
              ),
            ...lessons.map((lesson) {
              final record = records[lesson.key]!;
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(color: StudiaApp.panel, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFF252B45))),
                child: Material(
                  color: StudiaApp.panel,
                  borderRadius: BorderRadius.circular(14),
                  child: ListTile(
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => SchoolLessonScreen(lesson: lesson))).then((_) {
                    if (mounted) setState(_refresh);
                  }),
                  leading: Icon(record.completed ? Icons.check_circle_rounded : Icons.pending_actions_rounded,
                    color: record.completed ? const Color(0xFF67E3B2) : StudiaApp.cyan),
                  title: Text(lesson.topic, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
                  subtitle: Text('${lesson.grade} класс · ${lesson.subject}\nПопыток: ${record.attempts} · Верных: ${record.correctAttempts}',
                    style: const TextStyle(color: Colors.white54, fontSize: 10, height: 1.5)),
                  isThreeLine: true,
                  trailing: const Icon(Icons.chevron_right_rounded, color: Colors.white38),
                  ),
                ),
              );
            }),
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: () async {
                await SchoolProgressStore.clear();
                if (mounted) setState(_refresh);
              },
              icon: const Icon(Icons.delete_outline_rounded, size: 17),
              label: const Text('Сбросить историю'),
              style: TextButton.styleFrom(foregroundColor: Colors.white54),
            ),
            const Text('Статистика хранится локально на этом устройстве. Она не синхронизируется между устройствами и не является официальной школьной оценкой.',
              style: TextStyle(color: Colors.white38, fontSize: 10, height: 1.45)),
          ],
        );
      },
    ),
  );

  Widget _metric(String label, String value, IconData icon) => Expanded(
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, size: 17, color: StudiaApp.cyan),
      const SizedBox(height: 7),
      Text(value, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900)),
      Text(label, style: const TextStyle(color: Colors.white60, fontSize: 9)),
    ]),
  );
}


class _ProgressSnapshot {
  final Map<String, SchoolLessonProgress> records;
  final List<SchoolProgressEvent> events;
  const _ProgressSnapshot(this.records, this.events);
}
