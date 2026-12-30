import 'package:flutter/material.dart';
import '../data/school_exercise_bank.dart';
import '../data/school_lesson_catalog.dart';
import '../data/school_progress_store.dart';
import '../studia_app.dart';

class SchoolExerciseBankScreen extends StatefulWidget {
  final SchoolLesson lesson;
  const SchoolExerciseBankScreen({super.key, required this.lesson});
  @override
  State<SchoolExerciseBankScreen> createState() => _SchoolExerciseBankScreenState();
}

class _SchoolExerciseBankScreenState extends State<SchoolExerciseBankScreen> {
  late final List<SchoolExercise> _items;
  final _answer = TextEditingController();
  int _index = 0;
  bool? _correct;
  bool _hint = false, _solution = false, _saving = false;
  String? _selectedChoice;
  SchoolExercise get item => _items[_index];

  @override
  void initState() { super.initState(); _items = SchoolExerciseBank.forLesson(widget.lesson); }
  @override
  void dispose() { _answer.dispose(); super.dispose(); }

  void _select(int value) => setState(() {
    _index = value; _answer.clear(); _selectedChoice = null; _correct = null; _hint = false; _solution = false;
  });

  Future<void> _check() async {
    final answer = item.options.isNotEmpty ? (_selectedChoice ?? '') : _answer.text;
    if (answer.trim().isEmpty || _saving) return;
    final result = item.check(answer);
    setState(() { _correct = result; _saving = true; });
    try { await SchoolProgressStore.recordAttempt(widget.lesson, correct: result); }
    catch (_) { /* Keep practice available if local storage is unavailable. */ }
    finally { if (mounted) setState(() => _saving = false); }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Практика и задачи'), backgroundColor: StudiaApp.ink),
    body: ListView(padding: const EdgeInsets.all(18), children: [
      Container(padding: const EdgeInsets.all(17), decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(colors: [Color(0xFF30245B), Color(0xFF172C45)]),
        border: Border.all(color: const Color(0xFF514580))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${widget.lesson.grade} КЛАСС · ${widget.lesson.subject.toUpperCase()}',
            style: const TextStyle(color: StudiaApp.cyan, fontSize: 9, letterSpacing: 1.2, fontWeight: FontWeight.w900)),
          const SizedBox(height: 7),
          Text(widget.lesson.topic, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          Text('${_items.length} задания · ${_index + 1} из ${_items.length}',
            style: const TextStyle(color: Colors.white70, fontSize: 11)),
          const SizedBox(height: 8),
          ClipRRect(borderRadius: BorderRadius.circular(20), child: LinearProgressIndicator(
            value: (_index + 1) / _items.length, minHeight: 5, backgroundColor: Colors.white12, color: StudiaApp.cyan)),
        ])),
      const SizedBox(height: 13),
      Wrap(spacing: 7, runSpacing: 7, children: List.generate(_items.length, (i) => ChoiceChip(
        label: Text('${i + 1}. ${_kind(_items[i].kind)}'), selected: i == _index,
        onSelected: (_) => _select(i), selectedColor: StudiaApp.violet.withValues(alpha: .3),
        side: BorderSide(color: i == _index ? StudiaApp.cyan : Colors.white12),
        labelStyle: const TextStyle(color: Colors.white, fontSize: 10)))),
      const SizedBox(height: 14),
      Container(padding: const EdgeInsets.all(17), decoration: BoxDecoration(
        color: StudiaApp.panel, borderRadius: BorderRadius.circular(17), border: Border.all(color: const Color(0xFF303958))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(item.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900))),
            Text(item.difficulty, style: const TextStyle(color: StudiaApp.cyan, fontSize: 9, fontWeight: FontWeight.w900)),
          ]),
          const SizedBox(height: 10),
          Text(item.prompt, style: const TextStyle(fontSize: 14, height: 1.55, color: Colors.white70)),
          const SizedBox(height: 14),
          if (item.options.isEmpty)
            TextField(controller: _answer, onChanged: (_) => setState(() => _correct = null),
              decoration: const InputDecoration(hintText: 'Твой ответ', prefixIcon: Icon(Icons.edit_rounded)),
              onSubmitted: (_) => _check())
          else ...[
            const Text('ВЫБЕРИ ОДИН ВАРИАНТ', style: TextStyle(
              color: StudiaApp.cyan, fontSize: 9, letterSpacing: 1.1, fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            ...item.options.map((option) => Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: ChoiceChip(
                label: Text(option, style: const TextStyle(color: Colors.white, fontSize: 12)),
                selected: _selectedChoice == option,
                onSelected: (_) => setState(() { _selectedChoice = option; _correct = null; }),
                selectedColor: StudiaApp.violet.withValues(alpha: .35),
                side: BorderSide(color: _selectedChoice == option ? StudiaApp.cyan : Colors.white12),
              ),
            )),
          ],
          const SizedBox(height: 10),
          SizedBox(width: double.infinity, child: FilledButton.icon(
            onPressed: _saving ? null : _check, icon: const Icon(Icons.fact_check_outlined),
            label: Text(_saving ? 'Проверяем…' : 'Проверить ответ'))),
          if (_correct != null) ...[
            const SizedBox(height: 10),
            Text(_correct! ? 'Верно! Ответ засчитан.' : 'Пока неверно. Попробуй ещё раз.',
              style: TextStyle(fontWeight: FontWeight.w800,
                color: _correct! ? const Color(0xFF67E3B2) : const Color(0xFFFFC58A))),
          ],
        ])),
      const SizedBox(height: 10),
      OutlinedButton.icon(onPressed: () => setState(() => _hint = !_hint),
        icon: const Icon(Icons.lightbulb_outline), label: Text(_hint ? 'Скрыть подсказку' : 'Получить подсказку')),
      if (_hint) _panel('ПОДСКАЗКА', item.hint, StudiaApp.cyan),
      OutlinedButton.icon(onPressed: () => setState(() => _solution = !_solution),
        icon: const Icon(Icons.menu_book_outlined), label: Text(_solution ? 'Скрыть решение' : 'Показать пошаговое решение')),
      if (_solution) Container(margin: const EdgeInsets.only(top: 5), padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(color: const Color(0xFF151B2E), borderRadius: BorderRadius.circular(15)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('ХОД РЕШЕНИЯ', style: TextStyle(color: StudiaApp.cyan, fontSize: 9, letterSpacing: 1.2, fontWeight: FontWeight.w900)),
          const SizedBox(height: 9),
          ...item.solutionSteps.asMap().entries.map((e) => Padding(padding: const EdgeInsets.only(bottom: 8),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${e.key + 1}.', style: const TextStyle(color: StudiaApp.cyan, fontWeight: FontWeight.w900)),
              const SizedBox(width: 8), Expanded(child: Text(e.value, style: const TextStyle(fontSize: 12, height: 1.5, color: Colors.white70))),
            ]))),
          const Divider(color: Colors.white12),
          Text(item.explanation, style: const TextStyle(fontSize: 12, height: 1.5)),
        ])),
      const SizedBox(height: 15),
      Row(children: [
        Expanded(child: OutlinedButton.icon(onPressed: _index == 0 ? null : () => _select(_index - 1),
          icon: const Icon(Icons.arrow_back), label: const Text('Назад'))),
        const SizedBox(width: 9),
        Expanded(child: FilledButton.icon(onPressed: _index == _items.length - 1 ? null : () => _select(_index + 1),
          icon: const Icon(Icons.arrow_forward), label: const Text('Следующее'))),
      ]),
      const SizedBox(height: 10),
      const Text('Проверка работает офлайн по эталонным ответам. Развёрнутые доказательства и свободные тексты требуют отдельной проверки.',
        style: TextStyle(color: Colors.white38, fontSize: 10, height: 1.45)),
    ]),
  );

  String _kind(SchoolExerciseKind kind) => switch (kind) {
    SchoolExerciseKind.calculation => 'Вычисление',
    SchoolExerciseKind.wordProblem => 'Задача',
    SchoolExerciseKind.reverseProblem => 'Обратная',
    SchoolExerciseKind.concept => 'Понятие',
    SchoolExerciseKind.multipleChoice => 'Выбор ответа',
    SchoolExerciseKind.errorAnalysis => 'Найди ошибку',
    SchoolExerciseKind.graphInterpretation => 'График',
  };

  Widget _panel(String title, String value, Color color) => Container(
    margin: const EdgeInsets.only(top: 5, bottom: 8), padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: color.withValues(alpha: .08), borderRadius: BorderRadius.circular(13),
      border: Border.all(color: color.withValues(alpha: .3))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: TextStyle(color: color, fontSize: 9, letterSpacing: 1.2, fontWeight: FontWeight.w900)),
      const SizedBox(height: 6), Text(value, style: const TextStyle(fontSize: 12, height: 1.5, color: Colors.white70)),
    ]),
  );
}
