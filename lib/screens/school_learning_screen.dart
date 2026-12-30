import 'package:flutter/material.dart';
import '../data/school_curriculum.dart';
import '../data/school_lesson_catalog.dart';
import 'school_lesson_screen.dart';
import 'school_progress_screen.dart';
import '../studia_app.dart';

class SchoolLearningScreen extends StatefulWidget {
  final void Function(String subject, String prompt) onTaskSelected;
  const SchoolLearningScreen({super.key, required this.onTaskSelected});

  @override
  State<SchoolLearningScreen> createState() => _SchoolLearningScreenState();
}

class _SchoolLearningScreenState extends State<SchoolLearningScreen> {
  int _grade = 5;
  String _query = '';

  String get _stage => SchoolCurriculum.stages.entries
      .firstWhere((entry) => entry.value.contains(_grade)).key;

  void _start(String subject, String topic, String mode) {
    final prompt = '''
Класс: $_grade.
Предмет: $subject.
Тема: $topic.
Запрос: $mode.

Объясняй на уровне ученика $_grade класса. Сначала выясни, какие знания нужны для решения. Не пропускай промежуточные шаги. Объясняй простыми словами, расшифровывай обозначения и единицы измерения. Если это задача — покажи условие, данные, формулу, подстановку, вычисления и проверку. Если это теория — объясни понятие, приведи понятный пример и коротко проверь понимание.
'''.trim();
    widget.onTaskSelected(subject, prompt);
  }

  @override
  Widget build(BuildContext context) {
    final subjects = [...SchoolCurriculum.forGrade(_grade), ...SchoolCurriculum.additionalForGrade(_grade)].where((subject) {
      final haystack = '${subject.name} ${subject.description} ${subject.topics.join(' ')}'.toLowerCase();
      return haystack.contains(_query);
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 32),
      children: [
        Container(
          padding: const EdgeInsets.all(21),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF30245B), Color(0xFF172C45), Color(0xFF14202F)],
            ),
            border: Border.all(color: const Color(0xFF514580)),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('ШКОЛЬНАЯ ПРОГРАММА · 1–11 КЛАССЫ',
              style: TextStyle(color: StudiaApp.cyan, fontSize: 9, letterSpacing: 1.5, fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            const Text('Учись в своём темпе.',
              style: TextStyle(fontSize: 24, height: 1.15, fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            const Text('Выбери класс, предмет и тему. STUDIA объяснит материал с нуля, поможет решить задачу и подготовиться к проверочной.',
              style: TextStyle(color: Colors.white70, fontSize: 12, height: 1.5)),
            const SizedBox(height: 16),
            Wrap(spacing: 7, runSpacing: 7, children: [
              _stageChip('Начальная школа', '1–4'),
              _stageChip('Основная школа', '5–9'),
              _stageChip('Старшая школа', '10–11'),
            ]),
          ]),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const SchoolProgressScreen()),
          ),
          icon: const Icon(Icons.insights_rounded, size: 18),
          label: const Text('Мой прогресс и история занятий'),
          style: OutlinedButton.styleFrom(
            foregroundColor: StudiaApp.cyan,
            side: const BorderSide(color: Color(0xFF3B5570)),
            padding: const EdgeInsets.symmetric(vertical: 13),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
          ),
        ),
        const SizedBox(height: 18),
        const Text('ВЫБЕРИ КЛАСС', style: TextStyle(color: Colors.white54, fontSize: 10, letterSpacing: 1.4, fontWeight: FontWeight.w800)),
        const SizedBox(height: 9),
        Wrap(spacing: 8, runSpacing: 8, children: List.generate(11, (index) {
          final grade = index + 1;
          final selected = _grade == grade;
          return ChoiceChip(
            label: Text('$grade класс'),
            selected: selected,
            onSelected: (_) => setState(() => _grade = grade),
            selectedColor: StudiaApp.violet.withValues(alpha: .28),
            side: BorderSide(color: selected ? StudiaApp.violet : const Color(0xFF343A55)),
            labelStyle: TextStyle(color: selected ? Colors.white : Colors.white70, fontWeight: selected ? FontWeight.w800 : FontWeight.w500),
          );
        })),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: Text(_stage, style: const TextStyle(color: StudiaApp.cyan, fontWeight: FontWeight.w800, fontSize: 13))),
          Text('${SchoolCurriculum.forGrade(_grade).length} предметов', style: const TextStyle(color: Colors.white54, fontSize: 10)),
        ]),
        const SizedBox(height: 12),
        TextField(
          onChanged: (value) => setState(() => _query = value.trim().toLowerCase()),
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search_rounded),
            hintText: 'Найти предмет или тему в $_grade классе…',
            suffixIcon: _query.isEmpty ? null : IconButton(
              onPressed: () => setState(() => _query = ''),
              icon: const Icon(Icons.close_rounded),
            ),
          ),
        ),
        const SizedBox(height: 13),
        if (subjects.isEmpty)
          const Card(child: Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: Text('В этом классе ничего не найдено.', style: TextStyle(color: Colors.white60))),
          )),
        ...subjects.map((subject) => Container(
          margin: const EdgeInsets.only(bottom: 9),
          decoration: BoxDecoration(
            color: const Color(0xFF14192A),
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: const Color(0xFF2A3150)),
          ),
          child: Material(
            color: const Color(0xFF14192A),
            borderRadius: BorderRadius.circular(17),
            child: Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              tilePadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 4),
              childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              leading: Container(
                width: 39, height: 39,
                decoration: BoxDecoration(color: StudiaApp.violet.withValues(alpha: .14), borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.menu_book_rounded, color: StudiaApp.cyan, size: 19),
              ),
              title: Text(subject.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
              subtitle: Text('${subject.topics.length} тем · ${subject.description}',
                maxLines: 2, overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white54, fontSize: 10, height: 1.4)),
              children: [
                const Align(alignment: Alignment.centerLeft, child: Text('ТЕМЫ И РАЗДЕЛЫ',
                  style: TextStyle(color: StudiaApp.cyan, fontSize: 9, letterSpacing: 1.2, fontWeight: FontWeight.w900))),
                const SizedBox(height: 7),
                ...subject.topics.map((topic) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Material(
                    color: const Color(0xFF1B2238),
                    borderRadius: BorderRadius.circular(11),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(11),
                      onTap: () => _showLearningModes(subject.name, topic),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                        child: Row(children: [
                          const Icon(Icons.chevron_right_rounded, color: StudiaApp.cyan, size: 17),
                          const SizedBox(width: 7),
                          Expanded(child: Text(topic, style: const TextStyle(fontSize: 11, height: 1.35))),
                          const Icon(Icons.arrow_outward_rounded, color: Colors.white38, size: 13),
                        ]),
                      ),
                    ),
                  ),
                )),
              ],
            ),
            ),
          ),
        )),
        const SizedBox(height: 8),
        const Text('Программа служит учебной картой: последовательность и глубина тем могут отличаться в зависимости от школы и учебника.',
          style: TextStyle(color: Colors.white38, fontSize: 10, height: 1.45)),
      ],
    );
  }

  Widget _stageChip(String name, String grades) {
    final selected = _stage == name;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: selected ? StudiaApp.cyan.withValues(alpha: .13) : Colors.white.withValues(alpha: .04),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: selected ? StudiaApp.cyan.withValues(alpha: .45) : Colors.white12),
      ),
      child: Text('$name · $grades', style: TextStyle(fontSize: 9, color: selected ? StudiaApp.cyan : Colors.white60, fontWeight: FontWeight.w700)),
    );
  }

  Future<void> _showLearningModes(String subject, String topic) async {
    final lesson = SchoolLessonCatalog.find(_grade, subject, topic);
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF171D33),
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(subject, style: const TextStyle(color: StudiaApp.cyan, fontSize: 10, fontWeight: FontWeight.w800)),
            const SizedBox(height: 5),
            Text(topic, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
            const SizedBox(height: 14),
            if (lesson != null) ...[
              Material(
                color: const Color(0xFF173B3D),
                borderRadius: BorderRadius.circular(13),
                child: ListTile(
                  leading: const Icon(Icons.menu_book_rounded, color: StudiaApp.cyan),
                  title: const Text('Открыть готовый урок', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13)),
                  subtitle: const Text('Теория, пример и проверка ответа · работает офлайн', style: TextStyle(fontSize: 10, color: Colors.white60)),
                  trailing: const Icon(Icons.arrow_forward_rounded, color: StudiaApp.cyan),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.of(this.context).push(MaterialPageRoute(
                      builder: (_) => SchoolLessonScreen(lesson: lesson),
                    ));
                  },
                ),
              ),
              const SizedBox(height: 13),
            ],
            const Text('ЧЕМ ЗАНЯТЬСЯ?', style: TextStyle(color: Colors.white54, fontSize: 9, letterSpacing: 1.3, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            ...SchoolCurriculum.taskModes.map((mode) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: ListTile(
                dense: true,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                tileColor: const Color(0xFF202741),
                leading: const Icon(Icons.play_circle_outline_rounded, color: StudiaApp.cyan),
                title: Text(mode, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 13, color: Colors.white38),
                onTap: () {
                  Navigator.pop(context);
                  _start(subject, topic, mode);
                },
              ),
            )),
          ]),
        ),
      ),
    );
  }
}
