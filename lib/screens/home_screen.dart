import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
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
  final _search = TextEditingController();
  String _subject = 'Автоопределение';
  String _mode = 'Пошаговое решение';
  String _filter = '';
  List<Map<String, String>> _history = [];
  bool _loading = true;

  static const _nav = [
    ('Решить', Icons.auto_awesome_rounded),
    ('Предметы', Icons.grid_view_rounded),
    ('Библиотека', Icons.menu_book_rounded),
    ('История', Icons.history_rounded),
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
  void dispose() { _question.dispose(); _search.dispose(); super.dispose(); }

  Future<void> _loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('studia.solver.history.v1');
    var decoded = <dynamic>[];
    try { if (raw != null) decoded = jsonDecode(raw) as List<dynamic>; } catch (_) { decoded = <dynamic>[]; }
    if (!mounted) return;
    setState(() {
      _history = decoded.whereType<Map>().map((e) => e.map((k,v)=>MapEntry(k.toString(),v.toString()))).toList();
      _loading = false;
    });
  }
  Future<void> _submit() async {
    final value = _question.text.trim();
    if (value.isEmpty) return;
    final record = <String,String>{
      'question': value, 'subject': _subject, 'mode': _mode,
      'date': DateTime.now().toIso8601String(),
    };
    final next = [record, ..._history].take(100).toList();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('studia.solver.history.v1', jsonEncode(next));
    if (!mounted) return;
    setState(() => _history = next);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Text('Запрос сохранён. Подключение ИИ-решателя ещё не настроено.'),
    ));
  }
  Future<void> _deleteRecord(int index) async {
    final next = [..._history]..removeAt(index);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('studia.solver.history.v1', jsonEncode(next));
    if (mounted) setState(() => _history = next);
  }
  void _openSubject(String name) {
    setState(() { _subject = name; _tab = 0; });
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
        selectedIndex:_tab, onDestinationSelected:(i)=>setState(()=>_tab=i),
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
      ...List.generate(_nav.length,(i)=>Padding(padding:const EdgeInsets.only(bottom:6),child:ListTile(dense:true,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(13)),selected:_tab==i,selectedTileColor:const Color(0xFF252044),leading:Icon(_nav[i].$2,color:_tab==i?StudiaApp.violet:Colors.white54,size:20),title:Text(_nav[i].$1,style:TextStyle(color:_tab==i?Colors.white:Colors.white70,fontWeight:_tab==i?FontWeight.w700:FontWeight.normal,fontSize:13)),onTap:()=>setState(()=>_tab=i)))),
      const Spacer(),
      Container(padding:const EdgeInsets.all(13),decoration:BoxDecoration(color:const Color(0xFF171B30),borderRadius:BorderRadius.circular(15),border:Border.all(color:const Color(0xFF292E49))),child:const Text('Один помощник для любых учебных задач.',style:TextStyle(fontSize:11,height:1.4,color:Colors.white60))),
      const SizedBox(height:14),const Text('STUDIA 0.3.0 · PREVIEW',style:TextStyle(color:Colors.white30,fontSize:9,letterSpacing:1)),
    ]));
  Widget _header(bool wide)=>Padding(padding:EdgeInsets.fromLTRB(wide?32:20,20,20,14),child:Row(children:[
    Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text(_nav[_tab].$1,style:const TextStyle(fontSize:25,fontWeight:FontWeight.w800,letterSpacing:-.5)),
      const SizedBox(height:4),const Text('Универсальный помощник в учёбе',style:TextStyle(color:Colors.white54,fontSize:12)),
    ])),
    IconButton.filledTonal(tooltip:'Новая задача',onPressed:()=>setState(()=>_tab=0),icon:const Icon(Icons.add_rounded)),
  ]));
  Widget _page(){switch(_tab){case 1:return _subjectsPage();case 2:return _libraryPage();case 3:return _historyPage();default:return _solverPage();}}

  Widget _solverPage()=>ListView(padding:const EdgeInsets.fromLTRB(20,8,20,30),children:[
    Container(padding:const EdgeInsets.all(24),decoration:BoxDecoration(borderRadius:BorderRadius.circular(25),gradient:const LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color(0xFF30245B),Color(0xFF172C45),Color(0xFF14202F)]),border:Border.all(color:const Color(0xFF514580)),boxShadow:[BoxShadow(color:StudiaApp.violet.withOpacity(.10),blurRadius:28,offset:const Offset(0,12))]),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      const Text('STUDIA AI',style:TextStyle(color:StudiaApp.cyan,fontSize:10,letterSpacing:2,fontWeight:FontWeight.w800)),
      const SizedBox(height:12),const Text('Разберёмся\nс любой задачей.',style:TextStyle(fontSize:29,height:1.12,fontWeight:FontWeight.w900,letterSpacing:-.7)),
      const SizedBox(height:10),const Text('Математика, программирование, физика, языки, тексты и многое другое.',style:TextStyle(color:Colors.white70,height:1.5,fontSize:13)),
    ])),
    const SizedBox(height:22),_label('ЧТО НУЖНО СДЕЛАТЬ?'),
    const SizedBox(height:9),
    TextField(controller:_question,minLines:5,maxLines:10,textCapitalization:TextCapitalization.sentences,decoration:const InputDecoration(hintText:'Вставь условие задачи, код, вопрос или текст…',alignLabelWithHint:true,prefixIcon:Padding(padding:EdgeInsets.only(bottom:80),child:Icon(Icons.edit_note_rounded)))),
    const SizedBox(height:14),
    LayoutBuilder(builder:(context,c)=>Wrap(spacing:12,runSpacing:12,children:[
      SizedBox(width:c.maxWidth>540?(c.maxWidth-12)/2:c.maxWidth,child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        _label('ПРЕДМЕТ'),const SizedBox(height:7),DropdownButtonFormField<String>(isExpanded:true,value:_subject,items:['Автоопределение',..._subjects.map((s)=>s.$1)].map((s)=>DropdownMenuItem(value:s,child:Text(s,overflow:TextOverflow.ellipsis))).toList(),onChanged:(v)=>setState(()=>_subject=v??_subject)),
      ])),
      SizedBox(width:c.maxWidth>540?(c.maxWidth-12)/2:c.maxWidth,child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        _label('ФОРМАТ ПОМОЩИ'),const SizedBox(height:7),DropdownButtonFormField<String>(isExpanded:true,value:_mode,items:['Пошаговое решение','Объяснить теорию','Проверить мой ответ','Помочь с кодом','Перевести или разобрать текст','Подготовить материал'].map((s)=>DropdownMenuItem(value:s,child:Text(s,overflow:TextOverflow.ellipsis))).toList(),onChanged:(v)=>setState(()=>_mode=v??_mode)),
      ])),
    ])),
    const SizedBox(height:16),
    SizedBox(height:50,child:FilledButton.icon(onPressed:_submit,icon:const Icon(Icons.auto_awesome_rounded),label:const Text('Подготовить запрос'))),
    const SizedBox(height:10),const Text('Сейчас запросы сохраняются локально. Генерация решений, распознавание фото и анализ PDF появятся после подключения соответствующих сервисов.',style:TextStyle(color:Colors.white38,fontSize:11,height:1.45)),
    const SizedBox(height:24),_label('ЧАСТО ИСПОЛЬЗУЕМЫЕ НАПРАВЛЕНИЯ'),const SizedBox(height:10),
    Wrap(spacing:8,runSpacing:8,children:['Математика','Программирование','Физика','Электротехника','Английский','Компьютерные сети'].map((s)=>ActionChip(label:Text(s),onPressed:()=>setState(()=>_subject=s))).toList()),
  ]);
  Widget _subjectsPage()=>ListView(padding:const EdgeInsets.fromLTRB(20,8,20,28),children:[
    const Text('Полный каталог учебных дисциплин и типов задач. Выбери конкретную задачу, чтобы подготовить запрос решателю.',style:TextStyle(color:Colors.white54,fontSize:12,height:1.45)),
    const SizedBox(height:14),
    TextField(controller:_search,onChanged:(v)=>setState(()=>_filter=v.toLowerCase()),decoration:const InputDecoration(prefixIcon:Icon(Icons.search_rounded),hintText:'Найти предмет или тип задачи…')),
    const SizedBox(height:12),
    ...SubjectCatalog.groups.map((group){
      final category=group['category'] as String;
      final subjects=group['subjects'] as List<Map<String,Object>>;
      final visible=subjects.where((subject){
        final haystack='\u0024{subject['name']} \u0024{subject['topics']} \u0024{(subject['tasks'] as List<String>).join(' ')}'.toLowerCase();
        return haystack.contains(_filter);
      }).toList();
      if(visible.isEmpty)return const SizedBox.shrink();
      return Card(margin:const EdgeInsets.only(bottom:10),child:ExpansionTile(
        initiallyExpanded:_filter.isNotEmpty,
        title:Text(category,style:const TextStyle(fontWeight:FontWeight.w800,fontSize:15)),
        subtitle:Text('\u0024{visible.length} дисциплин',style:const TextStyle(color:Colors.white54,fontSize:11)),
        children:visible.map((subject){
          final name=subject['name'] as String;
          final topics=subject['topics'] as String;
          final tasks=subject['tasks'] as List<String>;
          return ExpansionTile(
            key:PageStorageKey<String>('subject-\u0024name'),
            title:Text(name,style:const TextStyle(fontWeight:FontWeight.w700,fontSize:13)),
            subtitle:Text('\u0024{tasks.length} типов задач · \u0024topics',style:const TextStyle(color:Colors.white54,fontSize:10)),
            childrenPadding:const EdgeInsets.fromLTRB(14,0,14,14),
            children:[
              Align(alignment:Alignment.centerLeft,child:Text('ВЫБЕРИ ТИП ЗАДАЧИ',style:TextStyle(color:StudiaApp.cyan,fontSize:9,letterSpacing:1.2,fontWeight:FontWeight.w800))),
              const SizedBox(height:9),
              Wrap(spacing:7,runSpacing:7,children:tasks.map((task)=>ActionChip(
                label:Text(task,style:const TextStyle(fontSize:11)),
                avatar:const Icon(Icons.auto_awesome_outlined,size:14),
                onPressed:(){
                  setState((){
                    _subject=name;
                    _mode=task;
                    _question.text='Помоги выполнить задачу: \u0024task. Объясни решение пошагово, покажи ход рассуждений и проверь результат.';
                    _tab=0;
                  });
                },
              )).toList()),
            ],
          );
        }).toList(),
      ));
    }),
    const SizedBox(height:8),
    const Text('Каталог охватывает основные школьные, колледжные и вузовские дисциплины. Новые предметы и типы задач можно добавлять в общий каталог без изменения логики решателя.',style:TextStyle(color:Colors.white38,fontSize:10,height:1.45)),
  ]);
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
  Widget _label(String text)=>Text(text,style:const TextStyle(color:Colors.white54,fontSize:10,letterSpacing:1.4,fontWeight:FontWeight.w800));
}
