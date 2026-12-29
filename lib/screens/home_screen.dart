import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../studia_app.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selected = 0;
  bool _loading = true;
  List<String> _notes = [];
  List<String> _tasks = [];

  static const _sections = [
    ('Обзор', Icons.grid_view_rounded),
    ('Предметы', Icons.auto_stories_rounded),
    ('Решатель', Icons.functions_rounded),
    ('Планировщик', Icons.calendar_month_rounded),
    ('Заметки', Icons.sticky_note_2_rounded),
  ];

  static const _subjects = [
    ('Математика', 'Алгебра, геометрия, анализ', Icons.calculate_rounded, Color(0xFF9275FF)),
    ('Физика', 'Механика, электричество, оптика', Icons.bolt_rounded, Color(0xFF55C9E8)),
    ('Информатика', 'Алгоритмы, программирование', Icons.code_rounded, Color(0xFF64D6A0)),
    ('Электротехника', 'Цепи, компоненты, измерения', Icons.electrical_services_rounded, Color(0xFFFFB86B)),
    ('Английский', 'Грамматика, лексика, практика', Icons.language_rounded, Color(0xFFFF7EAB)),
    ('История', 'Периоды, события, личности', Icons.account_balance_rounded, Color(0xFFB4A0FF)),
  ];

  @override
  void initState() {
    super.initState();
    _loadLocalData();
  }

  Future<void> _loadLocalData() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _notes = prefs.getStringList('notes') ?? [];
      _tasks = prefs.getStringList('tasks') ?? [];
      _loading = false;
    });
  }

  Future<void> _addEntry({required bool note}) async {
    final controller = TextEditingController();
    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(note ? 'Новая заметка' : 'Новое задание'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLines: note ? 5 : 2,
          decoration: InputDecoration(
            hintText: note ? 'Запиши важную мысль…' : 'Что нужно сделать?',
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Отмена')),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text.trim()), child: const Text('Сохранить')),
        ],
      ),
    );
    controller.dispose();
    if (value == null || value.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    if (note) {
      final updated = [..._notes, value];
      await prefs.setStringList('notes', updated);
      if (!mounted) return;
      setState(() => _notes = updated);
    } else {
      final updated = [..._tasks, value];
      await prefs.setStringList('tasks', updated);
      if (!mounted) return;
      setState(() => _tasks = updated);
    }
  }

  Future<void> _removeEntry({required bool note, required int index}) async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    if (note) {
      final updated = [..._notes]..removeAt(index);
      await prefs.setStringList('notes', updated);
      if (!mounted) return;
      setState(() => _notes = updated);
    } else {
      final updated = [..._tasks]..removeAt(index);
      await prefs.setStringList('tasks', updated);
      if (!mounted) return;
      setState(() => _tasks = updated);
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 850;
    return Scaffold(
      body: SafeArea(
        child: Row(
          children: [
            if (wide) _sidebar(),
            Expanded(
              child: Column(
                children: [
                  _topBar(wide),
                  Expanded(child: _loading ? const Center(child: CircularProgressIndicator()) : _content()),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: wide ? null : NavigationBar(
        selectedIndex: _selected,
        onDestinationSelected: (index) => setState(() => _selected = index),
        destinations: _sections.map((s) => NavigationDestination(icon: Icon(s.$2), label: s.$1)).toList(),
      ),
    );
  }

  Widget _sidebar() => Container(
    width: 238,
    padding: const EdgeInsets.fromLTRB(18, 22, 12, 18),
    decoration: const BoxDecoration(
      color: Color(0xFF0D1020),
      border: Border(right: BorderSide(color: Color(0xFF252B45))),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          Container(width: 38, height: 38, decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: const LinearGradient(colors: [StudiaApp.violet, StudiaApp.cyan]),
          ), child: const Icon(Icons.school_rounded, color: Colors.white)),
          const SizedBox(width: 11),
          const Text('STUDIA', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: 2)),
        ]),
        const SizedBox(height: 38),
        const Text('РАБОЧЕЕ ПРОСТРАНСТВО', style: TextStyle(fontSize: 10, letterSpacing: 1.4, color: Colors.white54)),
        const SizedBox(height: 12),
        ...List.generate(_sections.length, (i) => _navItem(i)),
        const Spacer(),
        const Text('FOUNDATION 0.1.0', style: TextStyle(color: Colors.white30, fontSize: 10, letterSpacing: 1.1)),
      ],
    ),
  );

  Widget _navItem(int index) {
    final active = _selected == index;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: ListTile(
        dense: true,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        selected: active,
        selectedTileColor: const Color(0xFF242044),
        leading: Icon(_sections[index].$2, color: active ? StudiaApp.violet : Colors.white60, size: 20),
        title: Text(_sections[index].$1, style: TextStyle(color: active ? Colors.white : Colors.white70, fontWeight: active ? FontWeight.w600 : FontWeight.normal)),
        onTap: () => setState(() => _selected = index),
      ),
    );
  }

  Widget _topBar(bool wide) => Padding(
    padding: EdgeInsets.fromLTRB(wide ? 30 : 20, 20, 20, 14),
    child: Row(
      children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(_sections[_selected].$1, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
          const SizedBox(height: 3),
          const Text('Твоё пространство для учёбы и открытий', style: TextStyle(color: Colors.white54, fontSize: 12)),
        ])),
        IconButton(onPressed: () => _addEntry(note: true), tooltip: 'Новая заметка', icon: const Icon(Icons.add_rounded)),
        const CircleAvatar(radius: 17, backgroundColor: Color(0xFF282342), child: Icon(Icons.person_outline_rounded, size: 19)),
      ],
    ),
  );

  Widget _content() {
    switch (_selected) {
      case 1: return _subjectsPage();
      case 2: return _solverPage();
      case 3: return _listPage(title: 'План на ближайшее время', entries: _tasks, note: false);
      case 4: return _listPage(title: 'Твои заметки', entries: _notes, note: true);
      default: return _overviewPage();
    }
  }

  Widget _overviewPage() => ListView(
    padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
    children: [
      Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF29204F), Color(0xFF172A43)]),
          border: Border.all(color: const Color(0xFF55468C)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('УЧИСЬ УМНЕЕ', style: TextStyle(color: StudiaApp.cyan, fontSize: 11, letterSpacing: 2, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          const Text('Сложное становится\nпонятным.', style: TextStyle(fontSize: 29, height: 1.15, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          const Text('Собери знания, задачи и планы в одном месте.', style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 20),
          FilledButton.icon(onPressed: () => setState(() => _selected = 2), icon: const Icon(Icons.functions_rounded), label: const Text('Открыть решатель')),
        ]),
      ),
      const SizedBox(height: 22),
      const Text('ТВОЯ УЧЁБА', style: TextStyle(color: Colors.white54, fontSize: 11, letterSpacing: 1.5, fontWeight: FontWeight.bold)),
      const SizedBox(height: 12),
      GridView.count(
        crossAxisCount: MediaQuery.sizeOf(context).width > 650 ? 3 : 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 1.55,
        children: [
          _statCard('Предметы', '06', Icons.auto_stories_rounded, StudiaApp.violet),
          _statCard('Задания', '${_tasks.length.toString().padLeft(2, '0')}', Icons.task_alt_rounded, StudiaApp.cyan),
          _statCard('Заметки', '${_notes.length.toString().padLeft(2, '0')}', Icons.sticky_note_2_rounded, const Color(0xFF64D6A0)),
        ],
      ),
      const SizedBox(height: 22),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        const Text('БЫСТРЫЙ ДОСТУП', style: TextStyle(color: Colors.white54, fontSize: 11, letterSpacing: 1.5, fontWeight: FontWeight.bold)),
        TextButton(onPressed: () => setState(() => _selected = 1), child: const Text('Все предметы')),
      ]),
      _subjectGrid(compact: true),
    ],
  );

  Widget _statCard(String label, String value, IconData icon, Color color) => Card(
    child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Icon(icon, color: color),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Flexible(child: Text(label, style: const TextStyle(color: Colors.white60, fontSize: 12))),
        Text(value, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
      ]),
    ])),
  );

  Widget _subjectsPage() => ListView(padding: const EdgeInsets.all(20), children: [
    const Text('Выбери предмет и переходи к нужной теме.', style: TextStyle(color: Colors.white60)),
    const SizedBox(height: 18),
    _subjectGrid(),
  ]);

  Widget _subjectGrid({bool compact = false}) => GridView.builder(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    itemCount: _subjects.length,
    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: MediaQuery.sizeOf(context).width > 850 ? 3 : (MediaQuery.sizeOf(context).width > 520 ? 2 : 1),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: compact ? 1.8 : 1.65,
    ),
    itemBuilder: (context, index) {
      final s = _subjects[index];
      return Card(child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => setState(() => _selected = 2),
        child: Padding(padding: const EdgeInsets.all(17), child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Icon(s.$3, color: s.$4, size: 26),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(s.$1, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 4),
            Text(s.$2, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white54, fontSize: 11)),
          ]),
        ])),
      ));
    },
  );

  Widget _solverPage() => ListView(padding: const EdgeInsets.all(20), children: [
    Card(child: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Icon(Icons.functions_rounded, color: StudiaApp.violet, size: 32),
      const SizedBox(height: 14),
      const Text('Решатель задач', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      const Text('Вводи условие текстом или добавляй фотографию. Подключение ИИ-моделей и распознавания изображений будет реализовано отдельным этапом.', style: TextStyle(color: Colors.white60, height: 1.5)),
      const SizedBox(height: 18),
      TextField(maxLines: 5, decoration: const InputDecoration(hintText: 'Вставь условие задачи…', alignLabelWithHint: true)),
      const SizedBox(height: 12),
      Row(children: [
        OutlinedButton.icon(onPressed: null, icon: const Icon(Icons.photo_camera_outlined), label: const Text('Фото')),
        const SizedBox(width: 10),
        const Expanded(child: Text('ИИ-решение пока не подключено', style: TextStyle(color: Colors.white38, fontSize: 11))),
      ]),
      const SizedBox(height: 12),
      const SizedBox(width: double.infinity, child: FilledButton(onPressed: null, child: Text('Решить задачу'))),
    ]))),
    const SizedBox(height: 14),
    const Text('ПОДДЕРЖИВАЕМЫЕ НАПРАВЛЕНИЯ', style: TextStyle(color: Colors.white54, fontSize: 11, letterSpacing: 1.4)),
    const SizedBox(height: 10),
    const Wrap(spacing: 8, runSpacing: 8, children: [
      _Tag('Математика'), _Tag('Физика'), _Tag('Программирование'), _Tag('Электротехника'), _Tag('Химия'), _Tag('Языки'),
    ]),
  ]);

  Widget _listPage({required String title, required List<String> entries, required bool note}) => ListView(
    padding: const EdgeInsets.all(20),
    children: [
      Row(children: [
        Expanded(child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
        FilledButton.icon(onPressed: () => _addEntry(note: note), icon: const Icon(Icons.add, size: 18), label: Text(note ? 'Заметка' : 'Задание')),
      ]),
      const SizedBox(height: 16),
      if (entries.isEmpty)
        Card(child: Padding(padding: const EdgeInsets.symmetric(vertical: 38, horizontal: 20), child: Column(children: [
          Icon(note ? Icons.note_add_outlined : Icons.event_available_rounded, size: 34, color: Colors.white38),
          const SizedBox(height: 12),
          Text(note ? 'Пока нет заметок' : 'Пока нет заданий', style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 5),
          const Text('Добавь первую запись — она сохранится на этом устройстве.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white54, fontSize: 12)),
        ])))
      else
        ...List.generate(entries.length, (i) => Card(
          child: ListTile(
            leading: Icon(note ? Icons.sticky_note_2_outlined : Icons.radio_button_unchecked, color: note ? StudiaApp.violet : StudiaApp.cyan),
            title: Text(entries[i]),
            trailing: IconButton(icon: const Icon(Icons.delete_outline_rounded), onPressed: () => _removeEntry(note: note, index: i)),
          ),
        )),
    ],
  );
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
