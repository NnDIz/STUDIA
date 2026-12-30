import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'import_screen.dart';
import 'subject_tools_screen.dart';
import 'school_learning_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../services/ai_solver_service.dart';
import '../services/saved_solution_repository.dart';
import '../models/saved_solution.dart';
import '../widgets/solution_content.dart';
import '../studia_app.dart';
import '../data/subject_catalog.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;
  final _question = TextEditingController();
  final _aiService = AiSolverService();
  final _solutionRepository = SavedSolutionRepository();
  String _answer = '';
  String? _solveError;
  bool _solving = false;
  final _search = TextEditingController();
  String _subject = 'Автоопределение';
  String _mode = 'Пошаговое решение';
  String _filter = '';
  List<Map<String, String>> _history = [];
  List<SavedSolution> _savedSolutions = [];
  bool _currentSolutionSaved = false;
  String _activeSolvedQuestion = '';
  String _activeSolvedSubject = 'Автоопределение';
  String _activeSolvedMode = 'Пошаговое решение';
  bool _loading = true;

  static const _nav = [
    ('Решить', Icons.auto_awesome_rounded),
    ('Предметы', Icons.grid_view_rounded),
    ('Библиотека', Icons.menu_book_rounded),
    ('История', Icons.history_rounded),
    ('Решения', Icons.bookmark_rounded),
    ('Школа 1–11', Icons.school_rounded),
  ];
  static const _subjects = [
    ('Математика','Алгебра, геометрия, анализ',Icons.functions_rounded,Color(0xFF9B83FF)),
    ('Физика','Механика, электричество, оптика',Icons.bolt_rounded,Color(0xFF61D5E8)),
    ('Химия','Реакции, формулы, расчёты',Icons.science_rounded,Color(0xFF65D6A4)),
    ('Электротехника','Цепи, компоненты, измерения',Icons.electrical_services_rounded,Color(0xFFFFB86B)),
    ('Программирование','Python, C++, SQL, алгоритмы',Icons.code_rounded,Color(0xFF7CB8FF)),
    ('Компьютерные сети','TCP/IP, маршрутизация, сервисы',Icons.hub_rounded,Color(0xFF65D6A4)),
    ('Английский','Грамматика, перевод, письмо',Icons.translate_rounded,Color(0xFFFF83B1)),
    ('История и обществознание','События, понятия, анализ',Icons.account_balance_rounded,Color(0xFFB4A0FF)),
    ('Русский язык и литература','Орфография, анализ, сочинения',Icons.edit_note_rounded,Color(0xFFFFB86B)),
    ('Другие дисциплины','Тексты, доклады, лабораторные',Icons.school_rounded,Color(0xFF61D5E8)),
    ('Элементы высшей математики','Анализ, матрицы, интегралы',Icons.functions_rounded,Color(0xFF9B83FF)),
    ('Основы электротехники','Цепи, измерения, переменный ток',Icons.electrical_services_rounded,Color(0xFFFFB86B)),
    ('Информационные технологии','Документы, таблицы, презентации',Icons.dataset_rounded,Color(0xFF61D5E8)),
    ('Архитектура аппаратных средств','Процессоры, память, комплектующие',Icons.memory_rounded,Color(0xFF7CB8FF)),
    ('Операционные системы и среды','Windows, Linux, командная строка',Icons.settings_suggest_rounded,Color(0xFF65D6A4)),
    ('Инженерная компьютерная графика','Чертежи, проекции, CAD',Icons.architecture_rounded,Color(0xFFFFB86B)),
    ('Иностранный язык в профессиональной деятельности','Технический английский и документация',Icons.translate_rounded,Color(0xFFFF83B1)),
    ('Физическая культура','Теория, правила и спортивная подготовка',Icons.fitness_center_rounded,Color(0xFF65D6A4)),
  ];
  static const _library = [
    ('Математика','Квадратное уравнение','Для ax² + bx + c = 0 дискриминант D = b² − 4ac. Корни: x = (−b ± √D) / 2a.'),
    ('Физика','Закон Ома','Для участка цепи: I = U / R. Сила тока измеряется в амперах, напряжение — в вольтах, сопротивление — в омах.'),
    ('Электротехника','Мощность постоянного тока','P = U × I. Также P = I²R и P = U²/R для резистивного участка цепи.'),
    ('Программирование','Сложность алгоритма','O(1) — постоянная, O(log n) — логарифмическая, O(n) — линейная, O(n log n) — линейно-логарифмическая, O(n²) — квадратичная.'),
    ('Сети','Частные IPv4-диапазоны','10.0.0.0/8, 172.16.0.0/12 и 192.168.0.0/16 зарезервированы для частных сетей.'),
    ('Физика','Плотность вещества','ρ = m / V, где m — масса, V — объём. Единица СИ — кг/м³.'),
    ('Математика','Теорема Пифагора','В прямоугольном треугольнике квадрат гипотенузы равен сумме квадратов катетов: c² = a² + b².'),
    ('Химия','Количество вещества','n = m / M, где m — масса вещества, M — молярная масса. Количество вещества измеряется в молях.'),
  ];

  @override
  void initState() { super.initState(); _loadHistory(); }
  @override
  void dispose() { _question.dispose(); _search.dispose(); _aiService.dispose(); super.dispose(); }

  Future<void> _loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('studia.solver.history.v1');
    var decoded = <dynamic>[];
    try {
      if (raw != null) decoded = jsonDecode(raw) as List<dynamic>;
    } catch (_) {
      decoded = <dynamic>[];
    }
    final solutions = await _solutionRepository.load();
    if (!mounted) return;
    setState(() {
      _history = decoded.whereType<Map>()
          .map((e) => e.map((k, v) => MapEntry(k.toString(), v.toString())))
          .toList();
      _savedSolutions = solutions;
      _loading = false;
    });
  }
  Future<void> _persistRequest() async {
    final value = _question.text.trim();
    if (value.isEmpty) return;
    final record = <String,String>{
      'question': value, 'subject': _subject, 'mode': _mode,
      'date': DateTime.now().toIso8601String(),
    };
    final next = [record, ..._history].take(100).toList();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('studia.solver.history.v1', jsonEncode(next));
    if (mounted) setState(() => _history = next);
  }

  Future<void> _openImport() async {
    final extracted = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const ImportScreen()),
    );
    if (!mounted || extracted == null || extracted.trim().isEmpty) return;
    setState(() {
      _question.text = extracted.trim();
      _mode = 'Пошаговое решение';
      _tab = 0;
      _solveError = null;
      _answer = '';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Материал добавлен в решатель. Проверь условие перед отправкой.')),
    );
  }

  Future<void> _submit() async {
    if (_question.text.trim().isEmpty) return;
    await _persistRequest();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Text('Запрос сохранён в истории.'),
    ));
  }

  Future<void> _solve() async {
    if (_question.text.trim().isEmpty || _solving) return;
    if (!_aiService.isConfigured) {
      setState(() => _solveError = 'AI_ENDPOINT_NOT_CONFIGURED');
      return;
    }
    final question = _question.text.trim();
    final subject = _subject;
    final mode = _mode;
    _activeSolvedQuestion = question;
    _activeSolvedSubject = subject;
    _activeSolvedMode = mode;
    await _persistRequest();
    if (!mounted) return;
    setState(() { _solving = true; _answer = ''; _solveError = null; _currentSolutionSaved = false; });
    try {
      await for (final chunk in _aiService.solve(
        question: question,
        subject: subject,
        mode: mode,
      )) {
        if (!mounted) return;
        setState(() => _answer += chunk);
      }
      if (mounted && _answer.trim().isEmpty) {
        setState(() => _solveError = 'Модель не вернула текстовый ответ. Попробуй ещё раз.');
      }
    } catch (error) {
      if (!mounted) return;
      final message = error.toString();
      setState(() {
        _solveError = message.contains('AI_ENDPOINT_NOT_CONFIGURED')
            ? 'Сервер ИИ ещё не подключён. После настройки адреса шлюза здесь появятся настоящие решения.'
            : message;
      });
    } finally {
      if (mounted) setState(() => _solving = false);
    }
  }

  Future<void> _deleteRecord(int index) async {
    final next = [..._history]..removeAt(index);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('studia.solver.history.v1', jsonEncode(next));
    if (mounted) setState(() => _history = next);
  }
  Future<void> _saveCurrentSolution() async {
    if (_activeSolvedQuestion.isEmpty || _answer.trim().isEmpty || _solving || _solveError != null || _currentSolutionSaved) return;
    final solution = SavedSolution.create(
      question: _activeSolvedQuestion, answer: _answer.trim(),
      subject: _activeSolvedSubject, mode: _activeSolvedMode,
    );
    final next = await _solutionRepository.save(solution);
    if (!mounted) return;
    setState(() { _savedSolutions = next; _currentSolutionSaved = true; });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Полное решение сохранено в разделе «Решения».')),
    );
  }

  Future<void> _deleteSolution(String id) async {
    final next = await _solutionRepository.delete(id);
    if (mounted) setState(() => _savedSolutions = next);
  }

  Future<void> _openSolution(SavedSolution solution) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(solution.subject, style: const TextStyle(fontWeight: FontWeight.w800)),
        content: SizedBox(
          width: 720,
          child: SingleChildScrollView(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              Text(solution.mode, style: const TextStyle(color: StudiaApp.cyan, fontSize: 11)),
              const SizedBox(height: 14),
              const Text('УСЛОВИЕ', style: TextStyle(fontSize: 10, letterSpacing: 1.2, color: Colors.white54, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              SelectableText(solution.question, style: const TextStyle(height: 1.5)),
              const SizedBox(height: 18),
              const Text('ПОЛНОЕ РЕШЕНИЕ', style: TextStyle(fontSize: 10, letterSpacing: 1.2, color: StudiaApp.cyan, fontWeight: FontWeight.w800)),
              const SizedBox(height: 7),
              SolutionContent(content: solution.answer),
              const SizedBox(height: 14),
              Text('Сохранено: ${solution.createdAt.toLocal().toString().substring(0, 16)}',
                style: const TextStyle(color: Colors.white38, fontSize: 10)),
            ]),
          ),
        ),
        actions: [
          TextButton.icon(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: '${solution.question}\n\n${solution.answer}'));
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Решение скопировано.')));
            },
            icon: const Icon(Icons.copy_rounded), label: const Text('Копировать'),
          ),
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Закрыть')),
        ],
      ),
    );
  }
  void _selectTab(int index) {
    setState(() {
      if (index != _tab) { _filter = ''; _search.clear(); }
      _tab = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 820;
    return Scaffold(
      body: SafeArea(child: Row(children: [
        if (wide) _sidebar(),
        Expanded(child: Column(children: [
          _header(wide),
          Expanded(child: _loading ? const Center(child:CircularProgressIndicator()) : AnimatedSwitcher(
            duration: const Duration(milliseconds:200),
            child: KeyedSubtree(key:ValueKey(_tab), child:_page()),
          )),
        ])),
      ])),
      bottomNavigationBar: wide ? null : NavigationBar(
        selectedIndex:_tab, onDestinationSelected:_selectTab,
        destinations:_nav.map((e)=>NavigationDestination(icon:Icon(e.$2),label:e.$1)).toList(),
      ),
    );
  }
  Widget _sidebar()=>Container(width:240,padding:const EdgeInsets.fromLTRB(18,24,14,18),
    decoration:const BoxDecoration(color:Color(0xFF0D1020),border:Border(right:BorderSide(color:Color(0xFF252B45)))),
    child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Row(children:[Container(width:40,height:40,decoration:BoxDecoration(borderRadius:BorderRadius.circular(13),gradient:const LinearGradient(colors:[StudiaApp.violet,StudiaApp.cyan])),child:const Icon(Icons.school_rounded,color:Colors.white)),const SizedBox(width:11),const Text('STUDIA',style:TextStyle(fontSize:20,fontWeight:FontWeight.w900,letterSpacing:2))]),
      const SizedBox(height:38),
      const Padding(padding:EdgeInsets.only(left:12,bottom:12),child:Text('УЧЕБНЫЕ ИНСТРУМЕНТЫ',style:TextStyle(fontSize:10,letterSpacing:1.2,color:Colors.white38,fontWeight:FontWeight.w700))),
      ...List.generate(_nav.length,(i)=>Padding(padding:const EdgeInsets.only(bottom:6),child:ListTile(dense:true,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(13)),selected:_tab==i,selectedTileColor:const Color(0xFF252044),leading:Icon(_nav[i].$2,color:_tab==i?StudiaApp.violet:Colors.white54,size:20),title:Text(_nav[i].$1,style:TextStyle(color:_tab==i?Colors.white:Colors.white70,fontWeight:_tab==i?FontWeight.w700:FontWeight.normal,fontSize:13)),onTap:()=>_selectTab(i)))),
      const Spacer(),
      Container(padding:const EdgeInsets.all(13),decoration:BoxDecoration(color:const Color(0xFF171B30),borderRadius:BorderRadius.circular(15),border:Border.all(color:const Color(0xFF292E49))),child:const Text('Один помощник для любых учебных задач.',style:TextStyle(fontSize:11,height:1.4,color:Colors.white60))),
      const SizedBox(height:14),const Text('STUDIA 2.0.0 · SCHOOL + COLLEGE',style:TextStyle(color:Colors.white30,fontSize:9,letterSpacing:1)),
    ]));
  Widget _header(bool wide)=>Padding(padding:EdgeInsets.fromLTRB(wide?32:20,20,20,14),child:Row(children:[
    Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text(_nav[_tab].$1,style:const TextStyle(fontSize:25,fontWeight:FontWeight.w800,letterSpacing:-.5)),
      const SizedBox(height:4),const Text('Универсальный помощник в учёбе',style:TextStyle(color:Colors.white54,fontSize:12)),
    ])),
    IconButton.filledTonal(tooltip:'Новая задача',onPressed:()=>_selectTab(0),icon:const Icon(Icons.add_rounded)),
  ]));
  Widget _page(){switch(_tab){case 1:return _subjectsPage();case 2:return _libraryPage();case 3:return _historyPage();case 4:return _solutionsPage();case 5:return _schoolPage();default:return _solverPage();}}

  Widget _schoolPage() => SchoolLearningScreen(onTaskSelected: (subject, prompt) {
    setState(() {
      _subject = subject;
      _mode = 'Пошаговое решение';
      _question.text = prompt;
      _answer = '';
      _solveError = null;
      _tab = 0;
    });
  });

  Widget _solverPage()=>ListView(padding:const EdgeInsets.fromLTRB(20,8,20,30),children:[
    Container(padding:const EdgeInsets.all(24),decoration:BoxDecoration(
      borderRadius:BorderRadius.circular(25),
      gradient:const LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color(0xFF30245B),Color(0xFF172C45),Color(0xFF14202F)]),
      border:Border.all(color:const Color(0xFF514580)),
      boxShadow:[BoxShadow(color:StudiaApp.violet.withValues(alpha:.10),blurRadius:28,offset:const Offset(0,12))],
    ),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      const Text('STUDIA WORKSPACE',style:TextStyle(color:StudiaApp.cyan,fontSize:10,letterSpacing:2,fontWeight:FontWeight.w800)),
      const SizedBox(height:12),
      const Text('От вопроса —\nк пониманию.',style:TextStyle(fontSize:29,height:1.12,fontWeight:FontWeight.w900,letterSpacing:-.7)),
      const SizedBox(height:10),
      const Text('Сформулируй задачу, выбери формат помощи и получи объяснение с проверяемыми шагами.',style:TextStyle(color:Colors.white70,height:1.5,fontSize:13)),
    ])),
    const SizedBox(height:22),
    Row(children:[Expanded(child:_label('ТВОЁ ЗАДАНИЕ')),Text('${_question.text.length}/10000',style:const TextStyle(color:Colors.white38,fontSize:10))]),
    const SizedBox(height:9),
    TextField(
      controller:_question,minLines:6,maxLines:12,maxLength:10000,
      textCapitalization:TextCapitalization.sentences,onChanged:(_)=>setState((){}),
      decoration:InputDecoration(
        hintText:'Вставь условие задачи, фрагмент кода, вопрос или учебный текст…',
        alignLabelWithHint:true,
        prefixIcon:const Padding(padding:EdgeInsets.only(bottom:100),child:Icon(Icons.edit_note_rounded)),
        suffixIcon:IconButton(tooltip:'Очистить поле',onPressed:(){_question.clear();setState((){});},icon:const Icon(Icons.close_rounded)),
        counterText:'',
      ),
    ),
    const SizedBox(height:10),
    Align(alignment:Alignment.centerLeft,child:OutlinedButton.icon(
      onPressed:_solving?null:_openImport,
      icon:const Icon(Icons.drive_folder_upload_outlined,size:18),
      label:const Text('Импортировать фото, PDF или текст'),
    )),
    const SizedBox(height:15),
    LayoutBuilder(builder:(context,c)=>Wrap(spacing:12,runSpacing:12,children:[
      SizedBox(width:c.maxWidth>540?(c.maxWidth-12)/2:c.maxWidth,child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        _label('ПРЕДМЕТ'),const SizedBox(height:7),
        DropdownButtonFormField<String>(isExpanded:true,initialValue:_subject,
          items:['Автоопределение',..._subjects.map((s)=>s.$1)].map((s)=>DropdownMenuItem(value:s,child:Text(s,overflow:TextOverflow.ellipsis))).toList(),
          onChanged:(v)=>setState(()=>_subject=v??_subject)),
      ])),
      SizedBox(width:c.maxWidth>540?(c.maxWidth-12)/2:c.maxWidth,child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        _label('ФОРМАТ ПОМОЩИ'),const SizedBox(height:7),
        DropdownButtonFormField<String>(isExpanded:true,initialValue:_mode,
          items:['Пошаговое решение','Объяснить теорию','Проверить мой ответ','Помочь с кодом','Перевести или разобрать текст','Подготовить материал'].map((s)=>DropdownMenuItem(value:s,child:Text(s,overflow:TextOverflow.ellipsis))).toList(),
          onChanged:(v)=>setState(()=>_mode=v??_mode)),
      ])),
    ])),
    const SizedBox(height:18),
    Container(padding:const EdgeInsets.all(15),decoration:BoxDecoration(color:const Color(0xFF14192A),borderRadius:BorderRadius.circular(16),border:Border.all(color:const Color(0xFF292F49))),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Row(children:[const Icon(Icons.account_tree_outlined,color:StudiaApp.cyan,size:17),const SizedBox(width:8),const Text('ПЛАН ОТВЕТА STUDIA',style:TextStyle(fontSize:10,fontWeight:FontWeight.w800,letterSpacing:1.0))]),
      const SizedBox(height:12),
      _workflowStep('01','Условие и исходные данные'),
      _workflowStep('02','Метод, понятия и формулы'),
      _workflowStep('03','Пошаговое объяснение'),
      _workflowStep('04','Проверка и итоговый ответ'),
    ])),
    const SizedBox(height:16),
    SizedBox(height:52,child:FilledButton.icon(
      onPressed:_question.text.trim().isEmpty||_solving?null:_solve,
      icon:_solving?const SizedBox(width:17,height:17,child:CircularProgressIndicator(strokeWidth:2)):const Icon(Icons.auto_awesome_rounded),
      label:Text(_solving?'Решаю задачу…':'Решить с помощью ИИ'),
    )),
    Align(alignment:Alignment.center,child:TextButton.icon(
      onPressed:_question.text.trim().isEmpty||_solving?null:_submit,
      icon:const Icon(Icons.bookmark_add_outlined,size:16),
      label:const Text('Только сохранить запрос'),
    )),
    if(_solveError!=null)Container(margin:const EdgeInsets.only(top:8),padding:const EdgeInsets.all(13),decoration:BoxDecoration(color:const Color(0xFF35202A),borderRadius:BorderRadius.circular(13),border:Border.all(color:const Color(0xFF754052))),child:Text(_solveError!.contains('AI_ENDPOINT_NOT_CONFIGURED')?'Сервер ИИ ещё не настроен. Подключи Worker и укажи STUDIA_API_BASE_URL при сборке.':_solveError!,style:const TextStyle(color:Color(0xFFFFB8C5),fontSize:11,height:1.45))),
    if(_answer.isNotEmpty||_solving)Container(margin:const EdgeInsets.only(top:12),padding:const EdgeInsets.all(17),decoration:BoxDecoration(color:const Color(0xFF14192A),borderRadius:BorderRadius.circular(17),border:Border.all(color:const Color(0xFF3B4165))),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Row(children:[
        const Icon(Icons.auto_awesome_rounded,color:StudiaApp.cyan,size:17),const SizedBox(width:8),
        const Expanded(child:Text('ОТВЕТ STUDIA',style:TextStyle(fontSize:10,fontWeight:FontWeight.w900,letterSpacing:1.2))),
        if(_solving)const Text('ГЕНЕРАЦИЯ',style:TextStyle(color:StudiaApp.cyan,fontSize:9,letterSpacing:1)),
        if(!_solving && _solveError == null && _answer.trim().isNotEmpty) IconButton(
          tooltip:_currentSolutionSaved?'Уже сохранено':'Сохранить полное решение',
          onPressed:_currentSolutionSaved?null:_saveCurrentSolution,
          icon:Icon(_currentSolutionSaved?Icons.bookmark_added_rounded:Icons.bookmark_add_outlined,color:_currentSolutionSaved?StudiaApp.cyan:null),
        ),
      ]),
      const SizedBox(height:12),
      SolutionContent(content:_answer.isEmpty?'Подготавливаю ответ…':_answer),
    ])),
    const SizedBox(height:24),_label('БЫСТРЫЙ ВЫБОР ПРЕДМЕТА'),const SizedBox(height:10),
    Wrap(spacing:8,runSpacing:8,children:['Элементы высшей математики','Основы электротехники','Информационные технологии','Архитектура аппаратных средств','Операционные системы и среды','Инженерная компьютерная графика','Иностранный язык в профессиональной деятельности','Физическая культура'].map((subject)=>ChoiceChip(
      label:Text(subject),selected:_subject==subject,onSelected:(_)=>setState(()=>_subject=subject),
    )).toList()),
  ]);

  Widget _workflowStep(String number,String title)=>Padding(padding:const EdgeInsets.only(bottom:8),child:Row(children:[
    Container(width:27,height:27,alignment:Alignment.center,decoration:BoxDecoration(color:StudiaApp.violet.withValues(alpha:.15),borderRadius:BorderRadius.circular(8)),child:Text(number,style:const TextStyle(color:StudiaApp.cyan,fontSize:9,fontWeight:FontWeight.w900))),
    const SizedBox(width:10),Expanded(child:Text(title,style:const TextStyle(color:Colors.white70,fontSize:11))),
  ]));
  Color _categoryColor(String name) {
    if(name.contains('Точные')) return const Color(0xFF8F7CFF);
    if(name.contains('IT')) return const Color(0xFF55C9E8);
    if(name.contains('Языки')) return const Color(0xFFFF83B1);
    if(name.contains('Гуманитар')) return const Color(0xFFFFB86B);
    return const Color(0xFF65D6A4);
  }
  IconData _categoryIcon(String name) {
    if(name.contains('Точные')) return Icons.functions_rounded;
    if(name.contains('IT')) return Icons.terminal_rounded;
    if(name.contains('Языки')) return Icons.translate_rounded;
    if(name.contains('Гуманитар')) return Icons.public_rounded;
    return Icons.assignment_turned_in_rounded;
  }
  Widget _subjectsPage()=>ListView(padding:const EdgeInsets.fromLTRB(20,4,20,30),children:[
    Container(padding:const EdgeInsets.all(20),decoration:BoxDecoration(borderRadius:BorderRadius.circular(22),gradient:const LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color(0xFF29204F),Color(0xFF182A40),Color(0xFF151D30)]),border:Border.all(color:const Color(0xFF49416F))),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Row(children:[Container(width:42,height:42,decoration:BoxDecoration(color:StudiaApp.violet.withOpacity(.18),borderRadius:BorderRadius.circular(14)),child:const Icon(Icons.widgets_rounded,color:StudiaApp.cyan,size:22)),const SizedBox(width:12),const Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('КАТАЛОГ ЗНАНИЙ',style:TextStyle(color:StudiaApp.cyan,fontSize:9,fontWeight:FontWeight.w900,letterSpacing:1.8)),SizedBox(height:3),Text('Найди свою задачу',style:TextStyle(fontSize:19,fontWeight:FontWeight.w900,letterSpacing:-.3))]))]),
      const SizedBox(height:12),const Text('Выбери предмет и конкретный тип задания. STUDIA подготовит запрос с нужным контекстом.',style:TextStyle(color:Colors.white70,fontSize:12,height:1.5)),const SizedBox(height:16),
      Row(children:[_catalogStat('${SubjectCatalog.groups.fold<int>(0,(n,g)=>n+(g['subjects'] as List).length)}','предметов'),const SizedBox(width:18),_catalogStat('${SubjectCatalog.groups.fold<int>(0,(n,g)=>n+(g['subjects'] as List).fold<int>(0,(m,s)=>m+((s as Map)['tasks'] as List).length))}','типов задач')]),
    ])),
    const SizedBox(height:16),
    TextField(controller:_search,onChanged:(v)=>setState(()=>_filter=v.toLowerCase().trim()),decoration:InputDecoration(prefixIcon:const Icon(Icons.search_rounded),hintText:'Предмет, тема или задача…',suffixIcon:_filter.isEmpty?null:IconButton(icon:const Icon(Icons.close_rounded),onPressed:(){_search.clear();setState(()=>_filter='');}))),
    const SizedBox(height:12),
    Align(alignment:Alignment.centerLeft,child:FilledButton.tonalIcon(
      onPressed:()=>Navigator.of(context).push(MaterialPageRoute(builder:(_)=>const SubjectToolsScreen())),
      icon:const Icon(Icons.calculate_rounded,size:18),
      label:const Text('Открыть быстрые расчёты'),
    )),
    const SizedBox(height:15),
    ...SubjectCatalog.groups.map((group){
      final category=group['category'] as String;
      final subjects=group['subjects'] as List<Map<String,Object>>;
      final visible=subjects.where((subject){final haystack='${subject['name']} ${subject['topics']} ${(subject['tasks'] as List<String>).join(' ')}'.toLowerCase();return haystack.contains(_filter);}).toList();
      if(visible.isEmpty)return const SizedBox.shrink();
      final color=_categoryColor(category);
      final count=visible.fold<int>(0,(n,item)=>n+(item['tasks'] as List<String>).length);
      return Container(margin:const EdgeInsets.only(bottom:11),decoration:BoxDecoration(color:const Color(0xFF14192A),borderRadius:BorderRadius.circular(19),border:Border.all(color:color.withOpacity(.22))),child:Material(color:Colors.transparent,child:Theme(data:Theme.of(context).copyWith(dividerColor:Colors.transparent),child:ExpansionTile(
        initiallyExpanded:_filter.isNotEmpty,tilePadding:const EdgeInsets.symmetric(horizontal:15,vertical:5),childrenPadding:const EdgeInsets.fromLTRB(10,0,10,12),
        leading:Container(width:42,height:42,decoration:BoxDecoration(color:color.withOpacity(.14),borderRadius:BorderRadius.circular(13)),child:Icon(_categoryIcon(category),color:color,size:21)),
        title:Text(category,style:const TextStyle(fontWeight:FontWeight.w800,fontSize:13)),
        subtitle:Padding(padding:const EdgeInsets.only(top:4),child:Text('${visible.length} предметов  ·  $count задач',style:const TextStyle(color:Colors.white54,fontSize:10))),
        children:visible.map((subject){
          final name=subject['name'] as String;final topics=subject['topics'] as String;final tasks=subject['tasks'] as List<String>;
          return Container(margin:const EdgeInsets.only(top:6),decoration:BoxDecoration(color:const Color(0xFF1A2033),borderRadius:BorderRadius.circular(14)),child:Material(color:Colors.transparent,child:Theme(data:Theme.of(context).copyWith(dividerColor:Colors.transparent),child:ExpansionTile(
            key:PageStorageKey<String>('subject-$name'),initiallyExpanded:_filter.isNotEmpty,tilePadding:const EdgeInsets.symmetric(horizontal:13,vertical:2),childrenPadding:const EdgeInsets.fromLTRB(13,0,13,14),
            leading:Container(width:32,height:32,decoration:BoxDecoration(color:color.withOpacity(.12),borderRadius:BorderRadius.circular(10)),child:Icon(Icons.menu_book_rounded,color:color,size:17)),
            title:Text(name,style:const TextStyle(fontWeight:FontWeight.w700,fontSize:12)),
            subtitle:Text('${tasks.length} направлений · $topics',maxLines:2,overflow:TextOverflow.ellipsis,style:const TextStyle(color:Colors.white54,fontSize:9,height:1.35)),
            children:[Align(alignment:Alignment.centerLeft,child:Text('ВЫБЕРИ ТИП ЗАДАЧИ',style:TextStyle(color:color,fontSize:9,letterSpacing:1.3,fontWeight:FontWeight.w900))),const SizedBox(height:10),Wrap(spacing:7,runSpacing:7,children:tasks.map((task)=>ActionChip(backgroundColor:color.withOpacity(.09),side:BorderSide(color:color.withOpacity(.25)),avatar:Icon(Icons.arrow_outward_rounded,color:color,size:13),label:Text(task,style:const TextStyle(fontSize:10,color:Colors.white)),onPressed:(){setState((){_subject=name;_mode='Пошаговое решение';_question.text='Предмет: $name. Тип задания: $task. Помоги выполнить задачу пошагово, объясни ход решения и проверь результат.';_filter='';_search.clear();_tab=0;});})).toList())],
          ))));
        }).toList(),
      ))));
    }),
    if(SubjectCatalog.groups.every((g)=>(g['subjects'] as List<Map<String,Object>>).every((subject){final haystack='${subject['name']} ${subject['topics']} ${(subject['tasks'] as List<String>).join(' ')}'.toLowerCase();return !haystack.contains(_filter);})))Container(padding:const EdgeInsets.all(28),decoration:BoxDecoration(color:const Color(0xFF14192A),borderRadius:BorderRadius.circular(18)),child:const Column(children:[Icon(Icons.search_off_rounded,size:30,color:Colors.white38),SizedBox(height:9),Text('Ничего не найдено',style:TextStyle(fontWeight:FontWeight.w700)),SizedBox(height:4),Text('Попробуй изменить поисковый запрос.',style:TextStyle(color:Colors.white54,fontSize:11))])),
    const SizedBox(height:4),const Text('Каталог можно расширять: новые дисциплины и типы задач подключаются через общую систему.',style:TextStyle(color:Colors.white38,fontSize:10,height:1.45)),
  ]);
  Widget _catalogStat(String value,String label)=>Row(children:[Text(value,style:const TextStyle(fontSize:18,fontWeight:FontWeight.w900,color:Colors.white)),const SizedBox(width:6),Text(label,style:const TextStyle(fontSize:10,color:Colors.white60))]);
  Widget _libraryPage()=>ListView(padding:const EdgeInsets.fromLTRB(20,8,20,28),children:[
    const Text('Короткие справочные материалы. Это стартовая подборка — её можно расширять.',style:TextStyle(color:Colors.white54,fontSize:12)),
    const SizedBox(height:14),TextField(controller:_search,onChanged:(v)=>setState(()=>_filter=v.toLowerCase()),decoration:const InputDecoration(prefixIcon:Icon(Icons.search_rounded),hintText:'Поиск формул и определений…')),
    const SizedBox(height:14),
    ..._library.where((e)=>('${e.$1} ${e.$2} ${e.$3}').toLowerCase().contains(_filter)).map((e)=>Card(margin:const EdgeInsets.only(bottom:10),child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(e.$1.toUpperCase(),style:const TextStyle(color:StudiaApp.cyan,fontSize:9,letterSpacing:1.3,fontWeight:FontWeight.w800)),const SizedBox(height:7),Text(e.$2,style:const TextStyle(fontWeight:FontWeight.w800,fontSize:15)),const SizedBox(height:8),SelectableText(e.$3,style:const TextStyle(color:Colors.white70,height:1.5,fontSize:12))])))),
    if(_library.where((e)=>('${e.$1} ${e.$2} ${e.$3}').toLowerCase().contains(_filter)).isEmpty)const Center(child:Padding(padding:EdgeInsets.all(30),child:Text('Ничего не найдено',style:TextStyle(color:Colors.white54)))),
  ]);
  Widget _historyPage()=>ListView(padding:const EdgeInsets.fromLTRB(20,8,20,28),children:[
    Text('Сохранено запросов: ${_history.length}',style:const TextStyle(color:Colors.white54,fontSize:12)),const SizedBox(height:12),
    if(_history.isEmpty)const Card(child:Padding(padding:EdgeInsets.all(28),child:Column(children:[Icon(Icons.history_rounded,size:34,color:Colors.white38),SizedBox(height:10),Text('История пока пуста',style:TextStyle(fontWeight:FontWeight.w700)),SizedBox(height:5),Text('Отправленные запросы будут появляться здесь.',style:TextStyle(color:Colors.white54,fontSize:11))])))
    else ...List.generate(_history.length,(i){final item=_history[i];return Card(margin:const EdgeInsets.only(bottom:9),child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Row(children:[Expanded(child:Text('${item['subject']} · ${item['mode']}',style:const TextStyle(color:StudiaApp.cyan,fontSize:10,fontWeight:FontWeight.w700))),IconButton(tooltip:'Удалить',onPressed:()=>_deleteRecord(i),icon:const Icon(Icons.delete_outline_rounded,size:18))]),
      Text(item['question']??'',maxLines:5,overflow:TextOverflow.ellipsis,style:const TextStyle(fontSize:13,height:1.4)),
      const SizedBox(height:8),Align(alignment:Alignment.centerRight,child:TextButton(onPressed:(){_question.text=item['question']??'';setState(()=>_tab=0);},child:const Text('Повторить запрос'))),
    ])));}),
  ]);
  Widget _solutionsPage() {
    final query = _filter.toLowerCase();
    final visible = _savedSolutions.where((item) =>
      '${item.subject} ${item.mode} ${item.question} ${item.answer}'.toLowerCase().contains(query)
    ).toList();
    return ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 28), children: [
      Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: const LinearGradient(colors: [Color(0xFF29204F), Color(0xFF172B40)]),
          border: Border.all(color: const Color(0xFF49416F)),
        ),
        child: Row(children: [
          const Icon(Icons.bookmark_added_rounded, color: StudiaApp.cyan, size: 28),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('ТВОЯ БАЗА РЕШЕНИЙ', style: TextStyle(fontSize: 10, letterSpacing: 1.4, color: StudiaApp.cyan, fontWeight: FontWeight.w900)),
            const SizedBox(height: 4),
            Text('${_savedSolutions.length} сохранённых решений', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          ])),
        ]),
      ),
      const SizedBox(height: 14),
      TextField(
        controller: _search,
        onChanged: (value) => setState(() => _filter = value.toLowerCase().trim()),
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.search_rounded),
          hintText: 'Поиск по условию, предмету или решению…',
          suffixIcon: _filter.isEmpty ? null : IconButton(
            onPressed: () { _search.clear(); setState(() => _filter = ''); },
            icon: const Icon(Icons.close_rounded),
          ),
        ),
      ),
      const SizedBox(height: 12),
      if (visible.isEmpty)
        Card(child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(children: [
            const Icon(Icons.bookmark_border_rounded, size: 34, color: Colors.white38),
            const SizedBox(height: 10),
            Text(_savedSolutions.isEmpty ? 'Сохранённых решений пока нет' : 'Ничего не найдено',
              style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 5),
            Text(_savedSolutions.isEmpty
              ? 'После получения ответа нажми на значок закладки. Полное условие и решение останутся здесь.'
              : 'Измени поисковый запрос.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white54, fontSize: 11, height: 1.45)),
          ]),
        ))
      else
        ...visible.map((solution) => Card(
          margin: const EdgeInsets.only(bottom: 9),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => _openSolution(solution),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(child: Text('${solution.subject} · ${solution.mode}',
                    style: const TextStyle(color: StudiaApp.cyan, fontSize: 10, fontWeight: FontWeight.w700))),
                  IconButton(
                    tooltip: 'Удалить решение',
                    onPressed: () => _deleteSolution(solution.id),
                    icon: const Icon(Icons.delete_outline_rounded, size: 18),
                  ),
                ]),
                Text(solution.question, maxLines: 3, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13, height: 1.4, fontWeight: FontWeight.w700)),
                const SizedBox(height: 7),
                Text(solution.answer, maxLines: 3, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white60, fontSize: 11, height: 1.45)),
                const SizedBox(height: 8),
                Row(children: [
                  const Icon(Icons.schedule_rounded, size: 13, color: Colors.white38),
                  const SizedBox(width: 5),
                  Expanded(child: Text(solution.createdAt.toLocal().toString().substring(0, 16),
                    style: const TextStyle(color: Colors.white38, fontSize: 10))),
                  const Text('Открыть', style: TextStyle(color: StudiaApp.cyan, fontSize: 11, fontWeight: FontWeight.w700)),
                  const SizedBox(width: 4),
                  const Icon(Icons.arrow_forward_rounded, color: StudiaApp.cyan, size: 14),
                ]),
              ]),
            ),
          ),
        )),
    ]);
  }

  Widget _label(String text)=>Text(text,style:const TextStyle(color:Colors.white54,fontSize:10,letterSpacing:1.4,fontWeight:FontWeight.w800));
}
