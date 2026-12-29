import 'dart:async';
import 'package:flutter/material.dart';
import '../models/focus_session.dart';
import '../services/focus_repository.dart';
import '../studia_app.dart';

class FocusScreen extends StatefulWidget {
  const FocusScreen({super.key});

  @override
  State<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends State<FocusScreen> with WidgetsBindingObserver {
  final _repository = FocusRepository();
  Timer? _ticker;
  DateTime? _endsAt;
  bool _isRunning = false;
  bool _isBreak = false;
  bool _loading = true;
  int _minutes = 25;
  int _remainingSeconds = 25 * 60;
  List<FocusSession> _sessions = [];

  static const _focusPresets = [25, 50, 90];
  static const _breakPresets = [5, 10, 15];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadSessions();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _isRunning) _tick();
  }

  Future<void> _loadSessions() async {
    final sessions = await _repository.loadSessions();
    if (!mounted) return;
    setState(() {
      _sessions = sessions;
      _loading = false;
    });
  }

  void _start() {
    if (_isRunning) return;
    _endsAt = DateTime.now().add(Duration(seconds: _remainingSeconds));
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    setState(() => _isRunning = true);
  }

  void _pause() {
    if (!_isRunning) return;
    final end = _endsAt;
    final remaining = end == null ? _remainingSeconds : end.difference(DateTime.now()).inSeconds;
    _ticker?.cancel();
    setState(() {
      _remainingSeconds = remaining.clamp(0, _minutes * 60);
      _isRunning = false;
      _endsAt = null;
    });
    if (_remainingSeconds == 0) _finish();
  }

  void _tick() {
    final end = _endsAt;
    if (end == null || !mounted) return;
    final remaining = end.difference(DateTime.now()).inSeconds;
    if (remaining <= 0) {
      _ticker?.cancel();
      setState(() {
        _remainingSeconds = 0;
        _isRunning = false;
        _endsAt = null;
      });
      _finish();
      return;
    }
    setState(() => _remainingSeconds = remaining);
  }

  Future<void> _finish() async {
    if (!_isBreak) {
      final session = FocusSession.create(_minutes);
      await _repository.saveSession(session);
      if (!mounted) return;
      setState(() => _sessions = [session, ..._sessions]);
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_isBreak ? 'Перерыв завершён. Можно возвращаться к делам.' : 'Отличная работа! Сессия фокуса завершена.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _reset() {
    _ticker?.cancel();
    setState(() {
      _isRunning = false;
      _endsAt = null;
      _remainingSeconds = _minutes * 60;
    });
  }

  void _selectMode(bool isBreak) {
    if (_isBreak == isBreak) return;
    _ticker?.cancel();
    setState(() {
      _isBreak = isBreak;
      _isRunning = false;
      _endsAt = null;
      _minutes = isBreak ? 5 : 25;
      _remainingSeconds = _minutes * 60;
    });
  }

  void _selectDuration(int minutes) {
    if (_isRunning) return;
    setState(() {
      _minutes = minutes;
      _remainingSeconds = minutes * 60;
    });
  }

  String _clock(int seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final remainder = (seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$remainder';
  }

  String _dateLabel(DateTime date) {
    final local = date.toLocal();
    final today = DateTime.now();
    if (local.year == today.year && local.month == today.month && local.day == today.day) return 'Сегодня';
    final yesterday = today.subtract(const Duration(days: 1));
    if (local.year == yesterday.year && local.month == yesterday.month && local.day == yesterday.day) return 'Вчера';
    return '${local.day.toString().padLeft(2, '0')}.${local.month.toString().padLeft(2, '0')}.${local.year}';
  }

  @override
  Widget build(BuildContext context) {
    final totalMinutes = _sessions.fold<int>(0, (sum, session) => sum + session.minutes);
    final weekStart = DateTime.now().subtract(const Duration(days: 7));
    final weeklyMinutes = _sessions
        .where((session) => session.completedAt.isAfter(weekStart))
        .fold<int>(0, (sum, session) => sum + session.minutes);
    final presets = _isBreak ? _breakPresets : _focusPresets;
    final progress = (_remainingSeconds / (_minutes * 60)).clamp(0.0, 1.0);

    return ListView(
      key: const PageStorageKey('focus'),
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 30),
      children: [
        const Text('Время для главного', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
        const SizedBox(height: 5),
        const Text('Одна задача за раз. Остальное подождёт.', style: TextStyle(color: Colors.white54, fontSize: 12)),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.fromLTRB(18, 20, 18, 22),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF28204E), Color(0xFF17283D), Color(0xFF121929)]),
            border: Border.all(color: const Color(0xFF48406F)),
          ),
          child: Column(children: [
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('Фокус'), icon: Icon(Icons.center_focus_strong_rounded)),
                ButtonSegment(value: true, label: Text('Перерыв'), icon: Icon(Icons.coffee_rounded)),
              ],
              selected: {_isBreak},
              onSelectionChanged: (selection) => _selectMode(selection.first),
              showSelectedIcon: false,
            ),
            const SizedBox(height: 25),
            SizedBox(
              width: 224,
              height: 224,
              child: Stack(alignment: Alignment.center, children: [
                SizedBox.expand(
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 9,
                    strokeCap: StrokeCap.round,
                    backgroundColor: Colors.white.withOpacity(.08),
                    valueColor: AlwaysStoppedAnimation<Color>(_isBreak ? StudiaApp.cyan : StudiaApp.violet),
                  ),
                ),
                Column(mainAxisSize: MainAxisSize.min, children: [
                  Text(_isBreak ? 'ПЕРЕДЫШКА' : 'ВРЕМЯ ФОКУСА', style: const TextStyle(fontSize: 10, letterSpacing: 2, color: Colors.white54, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Text(_clock(_remainingSeconds), style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w800, letterSpacing: -2, fontFeatures: [FontFeature.tabularFigures()])),
                  const SizedBox(height: 5),
                  Text(_isRunning ? 'Идёт отсчёт' : (_remainingSeconds == 0 ? 'Время вышло' : 'Можно начинать'), style: const TextStyle(color: Colors.white54, fontSize: 11)),
                ]),
              ]),
            ),
            const SizedBox(height: 22),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 9,
              children: presets.map((minutes) => ChoiceChip(
                label: Text('${minutes} мин'),
                selected: _minutes == minutes,
                onSelected: _isRunning ? null : (_) => _selectDuration(minutes),
              )).toList(),
            ),
            const SizedBox(height: 20),
            Row(children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _isRunning ? _pause : (_remainingSeconds == 0 ? _reset : _start),
                  icon: Icon(_isRunning ? Icons.pause_rounded : Icons.play_arrow_rounded),
                  label: Text(_isRunning ? 'Пауза' : (_remainingSeconds == 0 ? 'Заново' : 'Начать')),
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                ),
              ),
              const SizedBox(width: 10),
              IconButton.filledTonal(
                tooltip: 'Сбросить таймер',
                onPressed: _reset,
                icon: const Icon(Icons.refresh_rounded),
                style: IconButton.styleFrom(fixedSize: const Size(48, 48)),
              ),
            ]),
          ]),
        ),
        const SizedBox(height: 18),
        Row(children: [
          Expanded(child: _stat('За 7 дней', '${weeklyMinutes ~/ 60} ч ${weeklyMinutes % 60} мин', StudiaApp.cyan)),
          const SizedBox(width: 10),
          Expanded(child: _stat('Всего сессий', '${_sessions.length}', StudiaApp.violet)),
          const SizedBox(width: 10),
          Expanded(child: _stat('Всего времени', '${totalMinutes ~/ 60} ч ${totalMinutes % 60} мин', const Color(0xFF65D6A4))),
        ]),
        const SizedBox(height: 24),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('Последние сессии', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
          Text('${_sessions.length}', style: const TextStyle(color: Colors.white38, fontSize: 11)),
        ]),
        const SizedBox(height: 10),
        if (_loading)
          const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator()))
        else if (_sessions.isEmpty)
          Card(child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 25, horizontal: 18),
            child: Column(children: const [
              Icon(Icons.hourglass_empty_rounded, color: Colors.white38, size: 30),
              SizedBox(height: 9),
              Text('Здесь появятся твои занятия', style: TextStyle(fontWeight: FontWeight.w700)),
              SizedBox(height: 4),
              Text('Заверши первую сессию фокуса — и история сохранится автоматически.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white54, fontSize: 11, height: 1.4)),
            ]),
          ))
        else
          ..._sessions.take(8).map((session) => Card(
            margin: const EdgeInsets.only(bottom: 7),
            child: ListTile(
              dense: true,
              leading: const CircleAvatar(backgroundColor: Color(0x2228D9C5), child: Icon(Icons.check_rounded, color: StudiaApp.cyan, size: 18)),
              title: Text('${session.minutes} минут фокуса', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
              subtitle: Text(_dateLabel(session.completedAt), style: const TextStyle(fontSize: 10, color: Colors.white38)),
              trailing: const Icon(Icons.verified_rounded, color: Color(0xFF65D6A4), size: 18),
            ),
          )),
      ],
    );
  }

  Widget _stat(String label, String value, Color color) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(color: StudiaApp.panel, borderRadius: BorderRadius.circular(15), border: Border.all(color: const Color(0xFF292E49))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(value, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: color)),
      const SizedBox(height: 5),
      Text(label, style: const TextStyle(fontSize: 9, color: Colors.white54)),
    ]),
  );
}
