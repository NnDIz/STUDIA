import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../data/school_lesson_catalog.dart';
import '../data/school_progress_store.dart';
import '../studia_app.dart';

class SchoolProgressCharts extends StatelessWidget {
  final List<SchoolProgressEvent> events;
  final Map<String, SchoolLessonProgress> records;

  const SchoolProgressCharts({
    super.key,
    required this.events,
    required this.records,
  });

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final days = List.generate(7, (index) {
      final date = DateTime(today.year, today.month, today.day).subtract(Duration(days: 6 - index));
      final dayEvents = events.where((event) =>
          event.occurredAt.year == date.year &&
          event.occurredAt.month == date.month &&
          event.occurredAt.day == date.day).toList();
      final correct = dayEvents.where((event) => event.correct).length;
      return _DayStat(
        label: _weekday(date.weekday),
        attempts: dayEvents.length,
        accuracy: dayEvents.isEmpty ? 0 : correct / dayEvents.length,
        hasData: dayEvents.isNotEmpty,
      );
    });

    final lessonByKey = {for (final lesson in SchoolLessonCatalog.lessons) lesson.key: lesson};
    final subjectStats = <String, List<SchoolProgressEvent>>{};
    for (final event in events) {
      final subject = lessonByKey[event.lessonKey]?.subject;
      if (subject != null) subjectStats.putIfAbsent(subject, () => []).add(event);
    }
    final subjects = subjectStats.entries.map((entry) {
      final correct = entry.value.where((event) => event.correct).length;
      return _SubjectStat(entry.key, correct / entry.value.length, entry.value.length);
    }).toList()
      ..sort((a, b) => a.accuracy.compareTo(b.accuracy));

    final grades = List.generate(11, (index) {
      final grade = index + 1;
      final gradeLessons = SchoolLessonCatalog.lessons.where((lesson) => lesson.grade == grade);
      final total = gradeLessons.length;
      final done = gradeLessons.where((lesson) => records[lesson.key]?.completed ?? false).length;
      return _GradeStat(grade, total == 0 ? 0 : done / total, done, total);
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _ChartHeading('ГРАФИКИ ОБУЧЕНИЯ', 'Динамика по сохранённым попыткам и подготовленным урокам'),
        const SizedBox(height: 10),
        _ChartCard(
          title: 'Активность за 7 дней',
          subtitle: 'Количество отправленных ответов по дням',
          child: _BarChart(
            labels: days.map((day) => day.label).toList(),
            values: days.map((day) => day.attempts.toDouble()).toList(),
            valueLabels: days.map((day) => day.attempts.toString()).toList(),
            color: StudiaApp.cyan,
            empty: events.isEmpty,
            emptyText: 'График появится после первой попытки',
          ),
        ),
        const SizedBox(height: 10),
        _ChartCard(
          title: 'Точность по дням',
          subtitle: 'Доля правильных ответов; дни без попыток не учитываются',
          child: _LineChart(
            labels: days.map((day) => day.label).toList(),
            values: days.map((day) => day.accuracy * 100).toList(),
            hasData: days.map((day) => day.hasData).toList(),
            color: const Color(0xFF8C7BFF),
            empty: events.isEmpty,
            emptyText: 'Пока недостаточно данных для динамики',
          ),
        ),
        const SizedBox(height: 10),
        _ChartCard(
          title: 'Точность по предметам',
          subtitle: 'Правильные ответы от всех попыток по предмету',
          child: subjects.isEmpty
              ? const _ChartEmpty('Данные появятся после решения уроков')
              : Column(
                  children: subjects.map((stat) => _SubjectBar(stat: stat)).toList(),
                ),
        ),
        const SizedBox(height: 10),
        _ChartCard(
          title: 'Освоение по классам',
          subtitle: 'Доля пройденных уроков из текущей офлайн-библиотеки',
          child: _GradeChart(grades: grades),
        ),
        const SizedBox(height: 8),
        const Text(
          'Графики строятся по данным на этом устройстве. История по дням начинается с версии 2.2; старые сводные результаты не содержат дат каждой попытки.',
          style: TextStyle(color: Colors.white38, fontSize: 10, height: 1.45),
        ),
      ],
    );
  }

  static String _weekday(int weekday) => const ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'][weekday - 1];
}

class _DayStat {
  final String label;
  final int attempts;
  final double accuracy;
  final bool hasData;
  const _DayStat({required this.label, required this.attempts, required this.accuracy, required this.hasData});
}

class _SubjectStat {
  final String name;
  final double accuracy;
  final int attempts;
  const _SubjectStat(this.name, this.accuracy, this.attempts);
}

class _GradeStat {
  final int grade;
  final double progress;
  final int completed;
  final int total;
  const _GradeStat(this.grade, this.progress, this.completed, this.total);
}

class _ChartHeading extends StatelessWidget {
  final String title;
  final String subtitle;
  const _ChartHeading(this.title, this.subtitle);

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(title, style: const TextStyle(color: StudiaApp.cyan, fontSize: 10, letterSpacing: 1.35, fontWeight: FontWeight.w900)),
    const SizedBox(height: 4),
    Text(subtitle, style: const TextStyle(color: Colors.white54, fontSize: 10)),
  ]);
}

class _ChartCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;
  const _ChartCard({required this.title, required this.subtitle, required this.child});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: StudiaApp.panel,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: const Color(0xFF252B45)),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
      const SizedBox(height: 3),
      Text(subtitle, style: const TextStyle(color: Colors.white54, fontSize: 10)),
      const SizedBox(height: 12),
      child,
    ]),
  );
}

class _ChartEmpty extends StatelessWidget {
  final String text;
  const _ChartEmpty(this.text);

  @override
  Widget build(BuildContext context) => Container(
    height: 92,
    alignment: Alignment.center,
    child: Text(text, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white38, fontSize: 11)),
  );
}

class _BarChart extends StatelessWidget {
  final List<String> labels;
  final List<double> values;
  final List<String> valueLabels;
  final Color color;
  final bool empty;
  final String emptyText;
  const _BarChart({required this.labels, required this.values, required this.valueLabels, required this.color, required this.empty, required this.emptyText});

  @override
  Widget build(BuildContext context) {
    if (empty) return _ChartEmpty(emptyText);
    return SizedBox(
      height: 150,
      width: double.infinity,
      child: CustomPaint(painter: _BarPainter(labels, values, valueLabels, color)),
    );
  }
}

class _BarPainter extends CustomPainter {
  final List<String> labels;
  final List<double> values;
  final List<String> valueLabels;
  final Color color;
  _BarPainter(this.labels, this.values, this.valueLabels, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    const left = 8.0, right = 8.0, top = 14.0, bottom = 25.0;
    final chartHeight = size.height - top - bottom;
    final chartWidth = size.width - left - right;
    final maxValue = math.max(1.0, values.fold<double>(0, (maximum, value) => math.max(maximum, value).toDouble()));
    final grid = Paint()..color = Colors.white.withValues(alpha: .09)..strokeWidth = 1;
    for (var i = 0; i <= 3; i++) {
      final y = top + chartHeight * i / 3;
      canvas.drawLine(Offset(left, y), Offset(size.width - right, y), grid);
    }
    final slot = chartWidth / values.length;
    for (var i = 0; i < values.length; i++) {
      final barWidth = math.min(20.0, slot * .48).toDouble();
      final height = chartHeight * values[i] / maxValue;
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(left + slot * i + (slot - barWidth) / 2, top + chartHeight - height, barWidth, height),
        const Radius.circular(5),
      );
      canvas.drawRRect(rect, Paint()..color = color.withValues(alpha: values[i] == 0 ? .18 : .9));
      _drawText(canvas, valueLabels[i], Offset(left + slot * i + slot / 2, top + chartHeight - height - 13), 9, Colors.white70, center: true);
      _drawText(canvas, labels[i], Offset(left + slot * i + slot / 2, size.height - 17), 9, Colors.white54, center: true);
    }
  }

  @override
  bool shouldRepaint(covariant _BarPainter old) => old.values != values || old.labels != labels;
}

class _LineChart extends StatelessWidget {
  final List<String> labels;
  final List<double> values;
  final List<bool> hasData;
  final Color color;
  final bool empty;
  final String emptyText;
  const _LineChart({required this.labels, required this.values, required this.hasData, required this.color, required this.empty, required this.emptyText});

  @override
  Widget build(BuildContext context) {
    if (empty) return _ChartEmpty(emptyText);
    return SizedBox(height: 150, width: double.infinity,
      child: CustomPaint(painter: _LinePainter(labels, values, hasData, color)));
  }
}

class _LinePainter extends CustomPainter {
  final List<String> labels;
  final List<double> values;
  final List<bool> hasData;
  final Color color;
  _LinePainter(this.labels, this.values, this.hasData, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    const left = 8.0, right = 8.0, top = 12.0, bottom = 25.0;
    final chartHeight = size.height - top - bottom;
    final chartWidth = size.width - left - right;
    final grid = Paint()..color = Colors.white.withValues(alpha: .09)..strokeWidth = 1;
    for (var i = 0; i <= 4; i++) {
      final y = top + chartHeight * i / 4;
      canvas.drawLine(Offset(left, y), Offset(size.width - right, y), grid);
      _drawText(canvas, '${100 - i * 25}%', Offset(left + 1, y - 10), 8, Colors.white38);
    }
    final points = <Offset>[];
    for (var i = 0; i < values.length; i++) {
      final x = left + chartWidth * i / (values.length - 1);
      final y = top + chartHeight * (1 - values[i] / 100);
      if (hasData[i]) points.add(Offset(x, y));
      _drawText(canvas, labels[i], Offset(x, size.height - 17), 9, Colors.white54, center: true);
    }
    if (points.length > 1) {
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (final point in points.skip(1)) {
        path.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(path, Paint()..color = color..strokeWidth = 2.5..style = PaintingStyle.stroke..strokeCap = StrokeCap.round);
    }
    for (final point in points) {
      canvas.drawCircle(point, 4, Paint()..color = color);
      canvas.drawCircle(point, 2, Paint()..color = StudiaApp.panel);
    }
  }

  @override
  bool shouldRepaint(covariant _LinePainter old) => old.values != values || old.hasData != hasData || old.labels != labels;
}

class _SubjectBar extends StatelessWidget {
  final _SubjectStat stat;
  const _SubjectBar({required this.stat});

  @override
  Widget build(BuildContext context) {
    final percent = (stat.accuracy * 100).round();
    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(stat.name, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700))),
          Text('$percent% · ${stat.attempts} отв.', style: const TextStyle(color: Colors.white60, fontSize: 9)),
        ]),
        const SizedBox(height: 5),
        ClipRRect(borderRadius: BorderRadius.circular(10), child: LinearProgressIndicator(
          value: stat.accuracy, minHeight: 7, backgroundColor: Colors.white10,
          color: stat.accuracy >= .7 ? const Color(0xFF67E3B2) : const Color(0xFFFFB86B),
        )),
      ]),
    );
  }
}

class _GradeChart extends StatelessWidget {
  final List<_GradeStat> grades;
  const _GradeChart({required this.grades});

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 155,
    width: double.infinity,
    child: CustomPaint(painter: _GradePainter(grades)),
  );
}

class _GradePainter extends CustomPainter {
  final List<_GradeStat> grades;
  _GradePainter(this.grades);

  @override
  void paint(Canvas canvas, Size size) {
    const left = 8.0, right = 8.0, top = 14.0, bottom = 24.0;
    final chartHeight = size.height - top - bottom;
    final chartWidth = size.width - left - right;
    final slot = chartWidth / grades.length;
    final grid = Paint()..color = Colors.white.withValues(alpha: .08)..strokeWidth = 1;
    for (var i = 0; i <= 4; i++) {
      final y = top + chartHeight * i / 4;
      canvas.drawLine(Offset(left, y), Offset(size.width - right, y), grid);
    }
    for (var i = 0; i < grades.length; i++) {
      final stat = grades[i];
      final width = math.min(12.0, slot * .65).toDouble();
      final height = chartHeight * stat.progress;
      final x = left + slot * i + (slot - width) / 2;
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x, top + chartHeight - height, width, height), const Radius.circular(3)),
        Paint()..color = stat.total == 0 ? Colors.white12 : const Color(0xFF8C7BFF).withValues(alpha: stat.progress == 0 ? .22 : .9),
      );
      _drawText(canvas, '${stat.grade}', Offset(x + width / 2, size.height - 16), 8, Colors.white54, center: true);
    }
  }

  @override
  bool shouldRepaint(covariant _GradePainter old) => old.grades != grades;
}

void _drawText(Canvas canvas, String text, Offset position, double fontSize, Color color, {bool center = false}) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: TextStyle(color: color, fontSize: fontSize, fontWeight: FontWeight.w600)),
    textDirection: TextDirection.ltr,
    textAlign: center ? TextAlign.center : TextAlign.left,
    maxLines: 1,
  )..layout();
  painter.paint(canvas, center ? Offset(position.dx - painter.width / 2, position.dy) : position);
}
