/// Deterministic subject tools. These calculations run locally and do not require AI.
class SubjectEngineResult {
  const SubjectEngineResult({required this.title, required this.steps, required this.answer, this.notes = const []});

  final String title;
  final List<String> steps;
  final String answer;
  final List<String> notes;
}

class LinearEquationEngine {
  /// Solves ax + b = c, including degenerate and inconsistent cases.
  static SubjectEngineResult solve(double a, double b, double c) {
    if (!a.isFinite || !b.isFinite || !c.isFinite) {
      throw ArgumentError('Коэффициенты должны быть конечными числами.');
    }
    if (a == 0) {
      if (b == c) {
        return const SubjectEngineResult(
          title: 'Линейное уравнение',
          steps: ['Получено равенство b = c.', 'Обе части равны при любом x.'],
          answer: 'Бесконечно много решений: любое действительное x.',
        );
      }
      return const SubjectEngineResult(
        title: 'Линейное уравнение',
        steps: ['Коэффициент при x равен нулю.', 'Получено противоречие b ≠ c.'],
        answer: 'Решений нет.',
      );
    }
    final rhs = c - b;
    final x = rhs / a;
    return SubjectEngineResult(
      title: 'Решение уравнения ax + b = c',
      steps: [
        'Исходное уравнение: ${_n(a)}x + ${_n(b)} = ${_n(c)}.',
        'Переносим свободный член: ${_n(a)}x = ${_n(rhs)}.',
        'Делим обе части на ${_n(a)}.',
        'Проверка: ${_n(a)} × ${_n(x)} + ${_n(b)} = ${_n(a * x + b)}.',
      ],
      answer: 'x = ${_n(x)}',
    );
  }
}

class OhmsLawEngine {
  /// Calculates a missing value when any two of voltage, current and resistance are known.
  static SubjectEngineResult calculate({double? voltage, double? current, double? resistance}) {
    final values = [voltage, current, resistance];
    if (values.where((v) => v != null).length != 2) {
      throw ArgumentError('Укажи ровно две известные величины: U, I или R.');
    }
    for (final value in values.whereType<double>()) {
      if (!value.isFinite) throw ArgumentError('Значения должны быть конечными числами.');
    }
    if (resistance != null && resistance < 0) throw ArgumentError('Сопротивление не может быть отрицательным.');
    if (voltage != null && voltage < 0) throw ArgumentError('Модуль напряжения не может быть отрицательным.');
    if (current != null && current < 0) throw ArgumentError('Модуль тока не может быть отрицательным.');

    late final double u, i, r;
    late final String formula;
    if (voltage == null) {
      u = current! * resistance!;
      i = current;
      r = resistance;
      formula = 'U = I × R';
    } else if (current == null) {
      u = voltage;
      i = resistance == 0 ? double.nan : voltage / resistance!;
      r = resistance;
      formula = 'I = U / R';
    } else {
      u = voltage;
      i = current;
      if (current == 0) {
        if (voltage != 0) throw ArgumentError('При I = 0 и U ≠ 0 сопротивление по этой модели не определяется.');
        throw ArgumentError('При U = 0 и I = 0 нельзя однозначно определить R.');
      }
      r = voltage / current;
      formula = 'R = U / I';
    }
    if (!u.isFinite || !i.isFinite || !r.isFinite) {
      throw ArgumentError('Для выбранных значений результат не определён. Проверь нулевые значения.');
    }
    return SubjectEngineResult(
      title: 'Закон Ома для участка цепи',
      steps: [
        'Известные величины: U = ${_n(u)} В, I = ${_n(i)} А, R = ${_n(r)} Ом.',
        'Используем формулу: $formula.',
        'Подставляем значения и выполняем вычисление.',
      ],
      answer: 'U = ${_n(u)} В; I = ${_n(i)} А; R = ${_n(r)} Ом.',
      notes: const ['Модель описывает идеальный резистивный участок цепи постоянного тока.'],
    );
  }
}

class Ipv4SubnetEngine {
  /// Calculates network details from an IPv4 CIDR address.
  static SubjectEngineResult calculate(String cidr) {
    final parts = cidr.trim().split('/');
    if (parts.length != 2) throw ArgumentError('Введи адрес в формате IPv4/префикс, например 192.168.1.10/24.');
    final octets = parts[0].split('.');
    final prefix = int.tryParse(parts[1]);
    if (octets.length != 4 || prefix == null || prefix < 0 || prefix > 32) {
      throw ArgumentError('Некорректный IPv4-адрес или префикс сети.');
    }
    var address = 0;
    for (final octet in octets) {
      final value = int.tryParse(octet);
      if (value == null || value < 0 || value > 255) throw ArgumentError('Каждый октет IPv4 должен быть от 0 до 255.');
      address = (address << 8) | value;
    }
    final mask = prefix == 0 ? 0 : (0xffffffff << (32 - prefix)) & 0xffffffff;
    final network = address & mask;
    final broadcast = network | ((~mask) & 0xffffffff);
    final hostBits = 32 - prefix;
    final total = 1 << hostBits;
    final usable = prefix >= 31 ? (prefix == 31 ? 2 : 1) : total - 2;
    final first = prefix >= 31 ? network : network + 1;
    final last = prefix >= 31 ? broadcast : broadcast - 1;
    String ip(int value) => [24, 16, 8, 0].map((shift) => (value >> shift) & 255).join('.');
    final maskText = ip(mask);
    final steps = [
      'Префикс /$prefix оставляет $hostBits бит(а) для узлов.',
      'Маска подсети: $maskText.',
      'Адрес сети получается побитовой операцией AND адреса и маски.',
      'Широковещательный адрес устанавливает все биты узла в 1.',
    ];
    return SubjectEngineResult(
      title: 'Расчёт IPv4-подсети',
      steps: steps,
      answer: 'Сеть: ${ip(network)}/$prefix\nМаска: $maskText\nBroadcast: ${ip(broadcast)}\nДиапазон: ${ip(first)} – ${ip(last)}\nВсего адресов: $total\nАдресов узлов: $usable',
      notes: const ['Для /31 учитывается point-to-point сеть RFC 3021; для /32 указан один адрес.', 'Для /0 расчёт охватывает всё IPv4-пространство.'],
    );
  }
}

String _n(double value) {
  if (value == value.roundToDouble()) return value.toStringAsFixed(0);
  return value.toStringAsPrecision(8).replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\., '');
}
), '');
}
