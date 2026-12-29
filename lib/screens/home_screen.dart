import 'package:flutter/material.dart';
import '../models/study_entry.dart';
import '../services/study_repository.dart';
import 'focus_screen.dart';
import '../studia_app.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _repository = StudyRepository();
  final _searchController = TextEditingController();
  int _selected = 0;
  bool _loading = true;
  String _subjectQuery = '';
  List<StudyEntry> _tasks = [];
  List<StudyEntry> _notes = [];

  static const _sections = [
    ('Обзор', Icons.space_dashboard_rounded),
    ('Предметы', Icons.auto_stories_rounded),
    ('Решатель', Icons.functions_rounded),
    ('Планировщик', Icons.calendar_month_rounded),
    ('Заметки', Icons.sticky_note_2_rounded),
    ('Фокус', Icons.center_focus_strong_rounded),
  ];

  static const _subjects = [
    _Subject('Математика', 'Алгебра, геометрия и математический анализ', Icons.calculate_rounded, Color(0xFF9B83FF), 'Формулы, вычисления и разбор сложных задач.'),
    _Subject('Физика', 'Механика, электричество и оптика', Icons.bolt_rounded, Color(0xFF61D5E8), 'Законы природы, физические величины и единицы измерения.'),
    _Subject('Информатика', 'Алгоритмы и программирование', Icons.code_rounded, Color(0xFF65D6A4), 'Алгоритмическое мышление, код и компьютерные системы.'),
    _Subject('Электротехника', 'Цепи, компоненты и измерения', Icons.electrical_services_rounded, Color(0xFFFFB86B), 'Электрические цепи, элементы и принципы работы устройств.'),
    _Subject('Английский', 'Грамматика, лексика и практика', Icons.language_rounded, Color(0xFFFF83B1), 'Словарный запас, грамматика, чтение и разговорная практика.'),
    _Subject('История', 'Периоды, события и личности', Icons.account_balance_rounded, Color(0xFFB4A0FF), 'Исторические эпохи, события и причинно-следственные связи.'),
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final results = await Future.wait([
      _repository.loadTasks(),
      _repository.loadNotes(),
    ]);
    if (!mounted) return;
    setState(() {
      _tasks = results[0];
      _notes = results[1];
      _loading = false;
    });
  }

  Future<void> _editEntry({required bool note, StudyEntry? existing}) async {
    final text = await showDialog<String>(
      context: context,
      builder: (_) => _EntryDialog(note: note, existing: existing),
    );
    if (text == null || text.isEmpty || !mounted) return;

    final current = note ? [..._notes] : [..._tasks];
    if (existing == null) {
      current.insert(0, StudyEntry.create(text));
    } else {
      final index = current.indexWhere((entry) => entry.id == existing.id);
      if (index < 0) return;
      current[index] = existing.copyWith(text: text);
    }
    if (note) {
      await _repository.saveNotes(current);
    } else {
      await _repository.saveTasks(current);
    }
    if (!mounted) return;
    setState(() {
      if (note) {
        _notes = current;
      } else {
        _tasks = current;
      }
    });
  }

  Future<void> _toggleTask(StudyEntry entry, bool completed) async {
    final updated = _tasks.map((item) => item.id == entry.id ? item.copyWith(completed: completed) : item).toList();
    await _repository.saveTasks(updated);
    if (mounted) setState(() => _tasks = updated);
  }

  Future<void> _deleteEntry({required bool note, required StudyEntry entry}) async {
    final updated = (note ? _notes : _tasks).where((item) => item.id != entry.id).toList();
    if (note) {
      await _repository.saveNotes(updated);
    } else {
      await _repository.saveTasks(updated);
    }
    if (!mounted) return;
    setState(() {
      if (note) {
        _notes = updated;
      } else {
        _tasks = updated;
      }
    });
  }

  void _openSubject(_Subject subject) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: StudiaApp.panel,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(radius: 27, backgroundColor: subject.color.withOpacity(.14), child: Icon(subject.icon, color: subject.color, size: 28)),
              const SizedBox(height: 18),
              Text(subject.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              Text(subject.subtitle, style: const TextStyle(color: Colors.white60)),
              const SizedBox(height: 18),
              Text(subject.description, style: const TextStyle(height: 1.5, color: Colors.white70)),
              const SizedBox(height: 22),
              SizedBox(width: double.infinity, child: FilledButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  setState(() => _selected = 2);
                },
                icon: const Icon(Icons.functions_rounded),
                label: const Text('Перейти к решателю'),
              )),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 820;
    return Scaffold(
      body: SafeArea(
        child: Row(
          children: [
            if (wide) _sidebar(),
            Expanded(
              child: Column(
                children: [
                  _topBar(wide),
                  Expanded(
                    child: _loading
                        ? const Center(child: CircularProgressIndicator())
                        : AnimatedSwitcher(
                            duration: const Duration(milliseconds: 220),
                            child: KeyedSubtree(key: ValueKey(_selected), child: _content()),
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: _selected,
              onDestinationSelected: (index) => setState(() => _selected = index),
              destinations: _sections.map((section) => NavigationDestination(icon: Icon(section.$2), label: section.$1)).toList(),
            ),
    );
  }

  Widget _sidebar() => Container(
        width: 248,
        padding: const EdgeInsets.fromLTRB(18, 24, 14, 18),
        decoration: const BoxDecoration(
          color: Color(0xFF0D1020),
          border: Border(right: BorderSide(color: Color(0xFF252B45))),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(13), gradient: const LinearGradient(colors: [StudiaApp.violet, StudiaApp.cyan])),
                child: const Icon(Icons.school_rounded, color: Colors.white),
              ),
              const SizedBox(width: 11),
              const Text('STUDIA', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, letterSpacing: 2)),
            ]),
            const SizedBox(height: 38),
            const Padding(
              padding: EdgeInsets.only(left: 12, bottom: 12),
              child: Text('ТВОЁ ПРОСТРАНСТВО', style: TextStyle(fontSize: 10, letterSpacing: 1.5, color: Colors.white38, fontWeight: FontWeight.w700)),
            ),
            ...List.generate(_sections.length, _navItem),
            const Spacer(),
            Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(color: const Color(0xFF171B30), borderRadius: BorderRadius.circular(15), border: Border.all(color: const Color(0xFF292E49))),
              child: const Row(children: [
                Icon(Icons.auto_awesome_rounded, size: 17, color: StudiaApp.cyan),
                SizedBox(width: 9),
                Expanded(child: Text('Маленькие шаги — большой результат.', style: TextStyle(fontSize: 11, height: 1.35, color: Colors.white60))),
              ]),
            ),
            const SizedBox(height: 16),
            const Text('STUDIA 0.2.0', style: TextStyle(color: Colors.white30, fontSize: 10, letterSpacing: 1.1)),
          ],
        ),
      );

  Widget _navItem(int index) {
    final active = _selected == index;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: ListTile(
        dense: true,
        visualDensity: const VisualDensity(vertical: -1),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
        selected: active,
        selectedTileColor: const Color(0xFF252044),
        leading: Icon(_sections[index].$2, color: active ? StudiaApp.violet : Colors.white54, size: 20),
        title: Text(_sections[index].$1, style: TextStyle(color: active ? Colors.white : Colors.white70, fontWeight: active ? FontWeight.w700 : FontWeight.normal, fontSize: 13)),
        onTap: () => setState(() => _selected = index),
      ),
    );
  }

  Widget _topBar(bool wide) => Padding(
        padding: EdgeInsets.fromLTRB(wide ? 32 : 20, 20, 20, 14),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(_sections[_selected].$1, style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w800, letterSpacing: -.5)),
              const SizedBox(height: 4),
              const Text('Твоё пространство для учёбы и открытий', style: TextStyle(color: Colors.white54, fontSize: 12)),
            ]),
          ),
          IconButton.filledTonal(
            tooltip: 'Быстро добавить заметку',
            onPressed: () => _editEntry(note: true),
            icon: const Icon(Icons.add_rounded),
          ),
          const SizedBox(width: 8),
          const CircleAvatar(radius: 18, backgroundColor: Color(0xFF282342), child: Icon(Icons.person_outline_rounded, size: 20)),
        ]),
      );

  Widget _content() {
    switch (_selected) {
      case 1:
        return _subjectsPage();
      case 2:
        return _solverPage();
      case 3:
        return _plannerPage();
      case 4:
        return _notesPage();
      case 5:
        return const FocusScreen();
      default:
        return _overviewPage();
    }
  }

  Widget _overviewPage() => ListView(
        key: const PageStorageKey('overview'),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(25),
              gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF30245B), Color(0xFF172C45), Color(0xFF14202F)]),
              border: Border.all(color: const Color(0xFF514580)),
              boxShadow: [BoxShadow(color: StudiaApp.violet.withOpacity(.10), blurRadius: 28, offset: const Offset(0, 12))],
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('ТВОЙ УЧЕБНЫЙ ЦЕНТР', style: TextStyle(color: StudiaApp.cyan, fontSize: 10, letterSpacing: 2, fontWeight: FontWeight.w800)),
              const SizedBox(height: 13),
              const Text('Сложное становится\nпонятным.', style: TextStyle(fontSize: 29, height: 1.12, fontWeight: FontWeight.w900, letterSpacing: -.7)),
              const SizedBox(height: 12),
              const Text('Предметы, задачи и заметки — в одном спокойном и удобном пространстве.', style: TextStyle(color: Colors.white70, height: 1.45, fontSize: 13)),
              const SizedBox(height: 20),
              FilledButton.icon(onPressed: () => setState(() => _selected = 3), icon: const Icon(Icons.calendar_month_rounded), label: const Text('Открыть планировщик')),
            ]),
          ),
          const SizedBox(height: 25),
          _sectionLabel('ТВОЯ УЧЁБА'),
          const SizedBox(height: 12),
          LayoutBuilder(builder: (context, constraints) {
            final columns = constraints.maxWidth > 650 ? 3 : 2;
            return GridView.count(
              crossAxisCount: columns,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: columns == 3 ? 1.9 : 1.55,
              children: [
                _statCard('Предметы', '06', Icons.auto_stories_rounded, StudiaApp.violet),
                _statCard('Выполнено', '${_tasks.where((task) => task.completed).length}', Icons.task_alt_rounded, StudiaApp.cyan),
                _statCard('Заметки', '${_notes.length}', Icons.sticky_note_2_rounded, const Color(0xFF65D6A4)),
              ],
            );
          }),
          const SizedBox(height: 25),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            _sectionLabel('БЫСТРЫЙ ДОСТУП'),
            TextButton(onPressed: () => setState(() => _selected = 1), child: const Text('Все предметы')),
          ]),
          const SizedBox(height: 8),
          _subjectGrid(compact: true),
          const SizedBox(height: 24),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            _sectionLabel('БЛИЖАЙШИЕ ЗАДАНИЯ'),
            TextButton(onPressed: () => setState(() => _selected = 3), child: const Text('Все задания')),
          ]),
          const SizedBox(height: 8),
          if (_tasks.where((task) => !task.completed).isEmpty)
            _emptyCard(Icons.check_circle_outline_rounded, 'Пока всё свободно', 'Добавь задание в планировщик, чтобы ничего не забыть.')
          else
            ..._tasks.where((task) => !task.completed).take(3).map((task) => _taskTile(task)),
        ],
      );

  Widget _sectionLabel(String text) => Text(text, style: const TextStyle(color: Colors.white54, fontSize: 10, letterSpacing: 1.6, fontWeight: FontWeight.w800));

  Widget _statCard(String label, String value, IconData icon, Color color) => Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Icon(icon, color: color, size: 21),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Flexible(child: Text(label, style: const TextStyle(color: Colors.white60, fontSize: 11))),
              Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            ]),
          ]),
        ),
      );

  Widget _subjectsPage() => ListView(
        key: const PageStorageKey('subjects'),
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          const Text('Твои направления', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
          const SizedBox(height: 5),
          const Text('Выбери предмет, чтобы посмотреть его описание и перейти к инструментам.', style: TextStyle(color: Colors.white54, fontSize: 12, height: 1.4)),
          const SizedBox(height: 17),
          TextField(
            controller: _searchController,
            onChanged: (value) => setState(() => _subjectQuery = value.trim().toLowerCase()),
            decoration: InputDecoration(
              hintText: 'Найти предмет…',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _subjectQuery.isEmpty ? null : IconButton(onPressed: () { _searchController.clear(); setState(() => _subjectQuery = ''); }, icon: const Icon(Icons.close_rounded)),
            ),
          ),
          const SizedBox(height: 16),
          _subjectGrid(),
        ],
      );

  Widget _subjectGrid({bool compact = false}) {
    final subjects = _subjects.where((subject) => subject.name.toLowerCase().contains(_subjectQuery) || subject.subtitle.toLowerCase().contains(_subjectQuery)).toList();
    if (subjects.isEmpty) return _emptyCard(Icons.search_off_rounded, 'Ничего не найдено', 'Попробуй изменить поисковый запрос.');
    return LayoutBuilder(builder: (context, constraints) {
      final columns = constraints.maxWidth > 850 ? 3 : (constraints.maxWidth > 520 ? 2 : 1);
      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: subjects.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: compact ? 1.9 : (columns == 1 ? 2.45 : 1.65),
        ),
        itemBuilder: (context, index) {
          final subject = subjects[index];
          return Card(
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => _openSubject(subject),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Row(children: [
                    Container(width: 39, height: 39, decoration: BoxDecoration(color: subject.color.withOpacity(.13), borderRadius: BorderRadius.circular(12)), child: Icon(subject.icon, color: subject.color, size: 22)),
                    const Spacer(),
                    const Icon(Icons.arrow_outward_rounded, color: Colors.white30, size: 17),
                  ]),
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(subject.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                    const SizedBox(height: 4),
                    Text(subject.subtitle, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white54, fontSize: 10, height: 1.3)),
                  ]),
                ]),
              ),
            ),
          );
        },
      );
    });
  }

  Widget _solverPage() => ListView(
        key: const PageStorageKey('solver'),
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(width: 48, height: 48, decoration: BoxDecoration(color: StudiaApp.violet.withOpacity(.14), borderRadius: BorderRadius.circular(15)), child: const Icon(Icons.functions_rounded, color: StudiaApp.violet, size: 27)),
                const SizedBox(height: 16),
                const Text('Решатель задач', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                const Text('Здесь будет пошаговый разбор задач по математике, физике, программированию и другим предметам.', style: TextStyle(color: Colors.white60, height: 1.5)),
                const SizedBox(height: 18),
                const TextField(maxLines: 5, decoration: InputDecoration(hintText: 'Вставь условие задачи…', alignLabelWithHint: true)),
                const SizedBox(height: 12),
                const Row(children: [
                  Icon(Icons.info_outline_rounded, size: 16, color: StudiaApp.cyan),
                  SizedBox(width: 8),
                  Expanded(child: Text('Подключение ИИ и распознавания фото ещё в разработке.', style: TextStyle(color: Colors.white54, fontSize: 11))),
                ]),
              ]),
            ),
          ),
          const SizedBox(height: 16),
          _sectionLabel('ПОДДЕРЖИВАЕМЫЕ НАПРАВЛЕНИЯ'),
          const SizedBox(height: 10),
          const Wrap(spacing: 8, runSpacing: 8, children: [
            _Tag('Математика'), _Tag('Физика'), _Tag('Программирование'), _Tag('Электротехника'), _Tag('Химия'), _Tag('Языки'),
          ]),
        ],
      );

  Widget _plannerPage() => ListView(
        key: const PageStorageKey('planner'),
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          Row(children: [
            const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Твой план', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              SizedBox(height: 4),
              Text('Отмечай сделанное и держи задачи под контролем.', style: TextStyle(color: Colors.white54, fontSize: 12)),
            ])),
            FilledButton.icon(onPressed: () => _editEntry(note: false), icon: const Icon(Icons.add_rounded, size: 18), label: const Text('Добавить')),
          ]),
          const SizedBox(height: 18),
          Row(children: [
            Expanded(child: _miniMetric('Всего', '${_tasks.length}', StudiaApp.violet)),
            const SizedBox(width: 9),
            Expanded(child: _miniMetric('В работе', '${_tasks.where((task) => !task.completed).length}', StudiaApp.cyan)),
            const SizedBox(width: 9),
            Expanded(child: _miniMetric('Готово', '${_tasks.where((task) => task.completed).length}', const Color(0xFF65D6A4))),
          ]),
          const SizedBox(height: 20),
          if (_tasks.isEmpty)
            _emptyCard(Icons.event_note_rounded, 'План пока пуст', 'Добавь первое задание — оно сохранится на этом устройстве.')
          else ...[
            _sectionLabel('АКТИВНЫЕ ЗАДАНИЯ'),
            const SizedBox(height: 8),
            ..._tasks.where((task) => !task.completed).map(_taskTile),
            if (_tasks.any((task) => task.completed)) ...[
              const SizedBox(height: 18),
              _sectionLabel('ВЫПОЛНЕНО'),
              const SizedBox(height: 8),
              ..._tasks.where((task) => task.completed).map(_taskTile),
            ],
          ],
        ],
      );

  Widget _miniMetric(String label, String value, Color color) => Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(color: StudiaApp.panel, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFF292E49))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: color)),
          const SizedBox(height: 3),
          Text(label, style: const TextStyle(fontSize: 10, color: Colors.white54)),
        ]),
      );

  Widget _taskTile(StudyEntry task) => Card(
        margin: const EdgeInsets.only(bottom: 8),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
          leading: Checkbox(value: task.completed, onChanged: (value) => _toggleTask(task, value ?? false)),
          title: Text(task.text, style: TextStyle(fontSize: 13, height: 1.35, decoration: task.completed ? TextDecoration.lineThrough : null, color: task.completed ? Colors.white38 : Colors.white)),
          subtitle: Text(_formatDate(task.createdAt), style: const TextStyle(fontSize: 10, color: Colors.white38)),
          trailing: PopupMenuButton<String>(
            onSelected: (action) {
              if (action == 'edit') _editEntry(note: false, existing: task);
              if (action == 'delete') _deleteEntry(note: false, entry: task);
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'edit', child: Text('Изменить')),
              PopupMenuItem(value: 'delete', child: Text('Удалить')),
            ],
          ),
        ),
      );

  Widget _notesPage() => ListView(
        key: const PageStorageKey('notes'),
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          Row(children: [
            const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Твои заметки', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              SizedBox(height: 4),
              Text('Идеи, конспекты и важные мысли — под рукой.', style: TextStyle(color: Colors.white54, fontSize: 12)),
            ])),
            FilledButton.icon(onPressed: () => _editEntry(note: true), icon: const Icon(Icons.add_rounded, size: 18), label: const Text('Создать')),
          ]),
          const SizedBox(height: 18),
          if (_notes.isEmpty)
            _emptyCard(Icons.sticky_note_2_outlined, 'Заметок пока нет', 'Создай первую заметку, чтобы сохранить важную информацию.')
          else
            ..._notes.map((note) => Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => _editEntry(note: true, existing: note),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 15, 8, 14),
                      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Padding(padding: EdgeInsets.only(top: 2), child: Icon(Icons.sticky_note_2_rounded, color: StudiaApp.violet, size: 19)),
                        const SizedBox(width: 12),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(note.text, maxLines: 8, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, height: 1.45)),
                          const SizedBox(height: 8),
                          Text(_formatDate(note.createdAt), style: const TextStyle(fontSize: 10, color: Colors.white38)),
                        ])),
                        PopupMenuButton<String>(
                          onSelected: (action) {
                            if (action == 'edit') _editEntry(note: true, existing: note);
                            if (action == 'delete') _deleteEntry(note: true, entry: note);
                          },
                          itemBuilder: (context) => const [
                            PopupMenuItem(value: 'edit', child: Text('Изменить')),
                            PopupMenuItem(value: 'delete', child: Text('Удалить')),
                          ],
                        ),
                      ]),
                    ),
                  ),
                )),
        ],
      );

  Widget _emptyCard(IconData icon, String title, String subtitle) => Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
          child: Column(children: [
            Icon(icon, size: 34, color: Colors.white38),
            const SizedBox(height: 12),
            Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 5),
            Text(subtitle, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white54, fontSize: 11, height: 1.4)),
          ]),
        ),
      );

  String _formatDate(DateTime date) {
    final local = date.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    return '$day.$month.${local.year}';
  }
}

class _Subject {
  const _Subject(this.name, this.subtitle, this.icon, this.color, this.description);
  final String name;
  final String subtitle;
  final IconData icon;
  final Color color;
  final String description;
}

class _Tag extends StatelessWidget {
  const _Tag(this.label);
  final String label;

  @override
  Widget build(BuildContext context) => Chip(
        label: Text(label, style: const TextStyle(fontSize: 11)),
        backgroundColor: const Color(0xFF1C2138),
        side: const BorderSide(color: Color(0xFF303957)),
      );
}

class _EntryDialog extends StatefulWidget {
  const _EntryDialog({required this.note, this.existing});

  final bool note;
  final StudyEntry? existing;

  @override
  State<_EntryDialog> createState() => _EntryDialogState();
}

class _EntryDialogState extends State<_EntryDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.existing?.text ?? '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(widget.existing == null
            ? (widget.note ? 'Новая заметка' : 'Новое задание')
            : (widget.note ? 'Изменить заметку' : 'Изменить задание')),
        content: TextField(
          controller: _controller,
          autofocus: true,
          minLines: 2,
          maxLines: 6,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            hintText: widget.note ? 'Запиши важную мысль…' : 'Что нужно сделать?',
            alignLabelWithHint: true,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, _controller.text.trim()),
            child: const Text('Сохранить'),
          ),
        ],
      );
}
