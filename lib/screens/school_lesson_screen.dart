import 'package:flutter/material.dart';
import '../data/school_lesson_catalog.dart';
import '../data/school_progress_store.dart';
import 'school_exercise_bank_screen.dart';
import '../studia_app.dart';

class SchoolLessonScreen extends StatefulWidget {
  final SchoolLesson lesson;
  const SchoolLessonScreen({super.key, required this.lesson});

  @override
  State<SchoolLessonScreen> createState() => _SchoolLessonScreenState();
}

class _SchoolLessonScreenState extends State<SchoolLessonScreen> {
  final _answer = TextEditingController();
  bool? _correct;
  bool _savingProgress = false;

  @override
  void dispose() {
    _answer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lesson = widget.lesson;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Учебный материал'),
        backgroundColor: StudiaApp.ink,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF30245B), Color(0xFF172C45)],
              ),
              border: Border.all(color: const Color(0xFF514580)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${lesson.grade} КЛАСС · ${lesson.subject.toUpperCase()}',
                  style: const TextStyle(
                    color: StudiaApp.cyan,
                    fontSize: 9,
                    letterSpacing: 1.4,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  lesson.topic,
                  style: const TextStyle(fontSize: 23, height: 1.2, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 10),
                Text(
                  lesson.introduction,
                  style: const TextStyle(color: Colors.white70, fontSize: 13, height: 1.55),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _sectionTitle('ГЛАВНОЕ, ЧТО НУЖНО ПОНЯТЬ', Icons.lightbulb_outline_rounded),
          const SizedBox(height: 9),
          ...lesson.keyPoints.asMap().entries.map((entry) => _point(entry.key + 1, entry.value)),
          const SizedBox(height: 18),
          _sectionTitle('РАЗОБРАННЫЙ ПРИМЕР', Icons.calculate_outlined),
          const SizedBox(height: 9),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF151B2E),
              borderRadius: BorderRadius.circular(17),
              border: Border.all(color: const Color(0xFF303958)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(lesson.exampleTitle, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                const SizedBox(height: 12),
                ...lesson.exampleSteps.asMap().entries.map((entry) => Padding(
                  padding: const EdgeInsets.only(bottom: 9),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 23,
                        height: 23,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: StudiaApp.violet.withValues(alpha: .18),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text('${entry.key + 1}', style: const TextStyle(color: StudiaApp.cyan, fontSize: 10, fontWeight: FontWeight.w900)),
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: Text(entry.value, style: TextStyle(fontSize: 12, height: 1.5, color: Colors.white.withValues(alpha: .8)))),
                    ],
                  ),
                )),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _sectionTitle('ПРОВЕРЬ СЕБЯ', Icons.quiz_outlined),
          const SizedBox(height: 9),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF151B2E),
              borderRadius: BorderRadius.circular(17),
              border: Border.all(color: const Color(0xFF303958)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(lesson.practiceQuestion, style: const TextStyle(fontSize: 13, height: 1.5, fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                TextField(
                  controller: _answer,
                  onChanged: (_) => setState(() => _correct = null),
                  decoration: const InputDecoration(
                    hintText: 'Введи свой ответ',
                    prefixIcon: Icon(Icons.edit_rounded),
                  ),
                  onSubmitted: (_) => _check(),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _savingProgress ? null : _check,
                    icon: const Icon(Icons.check_circle_outline_rounded),
                    label: Text(_savingProgress ? 'Сохраняем результат…' : 'Проверить ответ'),
                  ),
                ),
                if (_correct != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: (_correct! ? const Color(0xFF1E805A) : const Color(0xFF9B6332)).withValues(alpha: .18),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: (_correct! ? const Color(0xFF45D6A0) : const Color(0xFFFFB86B)).withValues(alpha: .4)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _correct! ? 'Верно! Отличная работа.' : 'Пока неверно. Разберём ещё раз.',
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            color: _correct! ? const Color(0xFF67E3B2) : const Color(0xFFFFC58A),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(lesson.explanation, style: TextStyle(fontSize: 12, height: 1.5, color: Colors.white.withValues(alpha: .8))),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: const Color(0xFF17283B),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF31566A)),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('БОЛЬШЕ ПРАКТИКИ', style: TextStyle(
                color: StudiaApp.cyan, fontSize: 9, letterSpacing: 1.2, fontWeight: FontWeight.w900)),
              const SizedBox(height: 6),
              const Text('Не ограничивайся одним примером. Реши задачи разных типов и уровней сложности.',
                style: TextStyle(color: Colors.white70, fontSize: 11, height: 1.45)),
              const SizedBox(height: 10),
              SizedBox(width: double.infinity, child: FilledButton.icon(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => SchoolExerciseBankScreen(lesson: lesson),
                )),
                icon: const Icon(Icons.grid_view_rounded),
                label: const Text('Открыть набор заданий'),
              )),
            ]),
          ),
          const SizedBox(height: 15),
          const Text(
            'Материал работает офлайн. Ответ проверяется по заранее подготовленному эталону; для свободных ответов и других задач понадобится отдельная проверка.',
            style: TextStyle(color: Colors.white38, fontSize: 10, height: 1.45),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title, IconData icon) => Row(
    children: [
      Icon(icon, size: 17, color: StudiaApp.cyan),
      const SizedBox(width: 8),
      Expanded(child: Text(title, style: const TextStyle(fontSize: 10, letterSpacing: 1.2, color: Colors.white70, fontWeight: FontWeight.w900))),
    ],
  );

  Widget _point(int number, String text) => Container(
    margin: const EdgeInsets.only(bottom: 7),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: const Color(0xFF151B2E),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$number.', style: const TextStyle(color: StudiaApp.cyan, fontWeight: FontWeight.w900)),
        const SizedBox(width: 9),
        Expanded(child: Text(text, style: TextStyle(fontSize: 12, height: 1.45, color: Colors.white.withValues(alpha: .8)))),
      ],
    ),
  );

  Future<void> _check() async {
    if (_answer.text.trim().isEmpty || _savingProgress) return;
    final correct = SchoolLessonCatalog.checkAnswer(widget.lesson, _answer.text);
    setState(() {
      _correct = correct;
      _savingProgress = true;
    });
    try {
      await SchoolProgressStore.recordAttempt(widget.lesson, correct: correct);
    } catch (_) {
      // Keep the lesson usable even if local storage is temporarily unavailable.
    } finally {
      if (mounted) setState(() => _savingProgress = false);
    }
  }
}
