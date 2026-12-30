import 'dart:math' as math;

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
      final knownCurrent = current!;
      final knownResistance = resistance!;
      u = knownCurrent * knownResistance;
      i = knownCurrent;
      r = knownResistance;
      formula = 'U = I × R';
    } else if (current == null) {
      u = voltage;
      if (resistance == 0) {
        throw ArgumentError(voltage == 0
          ? 'При U = 0 и R = 0 ток не определяется однозначно в этой модели.'
          : 'При R = 0 и U ≠ 0 идеальная модель даёт неопределённый ток.' );
      }
      final knownResistance = resistance!;
      i = voltage / knownResistance;
      r = knownResistance;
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
  return value.toStringAsPrecision(8).replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
}

class QuadraticEquationEngine {
  static SubjectEngineResult solve(double a, double b, double c) {
    if (![a, b, c].every((v) => v.isFinite)) throw ArgumentError('Коэффициенты должны быть конечными числами.');
    if (a == 0) return LinearEquationEngine.solve(b, c, 0);
    final d = b * b - 4 * a * c;
    final steps = ['Исходное уравнение: ' + _n(a) + 'x² + ' + _n(b) + 'x + ' + _n(c) + ' = 0.', 'Вычисляем дискриминант: D = b² − 4ac.', 'D = ' + _n(b) + '² − 4 × ' + _n(a) + ' × ' + _n(c) + ' = ' + _n(d) + '.'];
    if (d < 0) return SubjectEngineResult(title: 'Квадратное уравнение', steps: [...steps, 'Так как D < 0, действительных корней нет.'], answer: 'Действительных корней нет.', notes: const ['Комплексные корни пока не вычисляются.']);
    if (d == 0) {
      final x = -b / (2 * a);
      return SubjectEngineResult(title: 'Квадратное уравнение', steps: [...steps, 'D = 0, поэтому один двукратный корень: x = −b / (2a) = ' + _n(x) + '.'], answer: 'x = ' + _n(x));
    }
    final root = _sqrt(d);
    final x1 = (-b - root) / (2 * a);
    final x2 = (-b + root) / (2 * a);
    return SubjectEngineResult(title: 'Квадратное уравнение', steps: [...steps, 'D > 0, поэтому два действительных корня.', 'x₁ = (−b − √D) / (2a) = ' + _n(x1) + '.', 'x₂ = (−b + √D) / (2a) = ' + _n(x2) + '.'], answer: 'x₁ = ' + _n(x1) + '; x₂ = ' + _n(x2));
  }
}

class LinearSystem2x2Engine {
  static SubjectEngineResult solve(double a1, double b1, double c1, double a2, double b2, double c2) {
    if (![a1, b1, c1, a2, b2, c2].every((v) => v.isFinite)) throw ArgumentError('Все коэффициенты должны быть конечными числами.');
    final det = a1 * b2 - a2 * b1;
    final dx = c1 * b2 - c2 * b1;
    final dy = a1 * c2 - a2 * c1;
    final steps = ['Записываем систему: ' + _n(a1) + 'x + ' + _n(b1) + 'y = ' + _n(c1) + '; ' + _n(a2) + 'x + ' + _n(b2) + 'y = ' + _n(c2) + '.', 'Главный определитель Δ = a₁b₂ − a₂b₁ = ' + _n(det) + '.'];
    if (det == 0) {
      final consistent = dx == 0 && dy == 0;
      return SubjectEngineResult(title: 'Система двух линейных уравнений', steps: [...steps, 'Δ = 0: единственного решения нет.', if (consistent) 'Δx и Δy также равны нулю.' else 'Хотя бы один из определителей Δx или Δy не равен нулю.'], answer: consistent ? 'Система зависимая: бесконечно много решений или вырожденный случай.' : 'Система несовместна: решений нет.');
    }
    final x = dx / det;
    final y = dy / det;
    return SubjectEngineResult(title: 'Система двух линейных уравнений', steps: [...steps, 'Δx = ' + _n(dx) + '; Δy = ' + _n(dy) + '.', 'По формулам Крамера: x = Δx / Δ = ' + _n(x) + '; y = Δy / Δ = ' + _n(y) + '.'], answer: 'x = ' + _n(x) + '; y = ' + _n(y));
  }
}

class PolynomialEngine {
  static SubjectEngineResult derivative(List<double> coefficients) {
    if (coefficients.isEmpty || !coefficients.every((v) => v.isFinite)) throw ArgumentError('Укажи конечные коэффициенты многочлена.');
    final terms = <String>[];
    final steps = <String>[];
    for (var power = 1; power < coefficients.length; power++) {
      final value = coefficients[power] * power;
      if (value != 0) terms.add(power == 1 ? _n(value) : _n(value) + 'x' + (power == 2 ? '' : '^' + (power - 1).toString()));
      steps.add('d/dx (' + _n(coefficients[power]) + 'x^' + power.toString() + ') = ' + _n(value) + 'x^' + (power - 1).toString() + '.');
    }
    return SubjectEngineResult(title: 'Производная многочлена', steps: ['Применяем правило степени: (axⁿ)′ = anxⁿ⁻¹.', ...steps], answer: terms.isEmpty ? 'f′(x) = 0' : 'f′(x) = ' + terms.reversed.join(' + '), notes: const ['Коэффициенты вводятся от свободного члена к старшей степени.']);
  }

  static SubjectEngineResult integral(List<double> coefficients) {
    if (coefficients.isEmpty || !coefficients.every((v) => v.isFinite)) throw ArgumentError('Укажи конечные коэффициенты многочлена.');
    final terms = <String>[];
    final steps = <String>[];
    for (var power = 0; power < coefficients.length; power++) {
      final nextPower = power + 1;
      final value = coefficients[power] / nextPower;
      if (value != 0) terms.add(_n(value) + 'x' + (nextPower == 1 ? '' : '^' + nextPower.toString()));
      steps.add('∫ ' + _n(coefficients[power]) + 'x^' + power.toString() + ' dx = ' + _n(value) + 'x^' + nextPower.toString() + '.');
    }
    return SubjectEngineResult(title: 'Первообразная многочлена', steps: ['Применяем правило: ∫ axⁿ dx = axⁿ⁺¹/(n+1) + C.', ...steps], answer: 'F(x) = ' + (terms.isEmpty ? '0' : terms.reversed.join(' + ')) + ' + C', notes: const ['Добавлена произвольная константа интегрирования C.']);
  }
}

double _sqrt(double value) {
  var x = value > 1 ? value : 1.0;
  for (var i = 0; i < 80; i++) {
    final next = (x + value / x) / 2;
    if ((next - x).abs() < 1e-14) return next;
    x = next;
  }
  return x;
}

class KinematicsEngine {
  static SubjectEngineResult calculate({required double initialVelocity, required double acceleration, required double time}) {
    if (![initialVelocity, acceleration, time].every((v) => v.isFinite) || time < 0) throw ArgumentError('Значения должны быть конечными, время — неотрицательным.');
    final velocity = initialVelocity + acceleration * time;
    final displacement = initialVelocity * time + acceleration * time * time / 2;
    return SubjectEngineResult(title: 'Равноускоренное движение', steps: [
      'Скорость: v = v₀ + at.',
      'Перемещение: s = v₀t + at²/2.',
      'v = ${_n(initialVelocity)} + ${_n(acceleration)} × ${_n(time)} = ${_n(velocity)} м/с.',
      's = ${_n(initialVelocity)} × ${_n(time)} + ${_n(acceleration)} × ${_n(time * time)} / 2 = ${_n(displacement)} м.',
    ], answer: 'Скорость: ${_n(velocity)} м/с; перемещение: ${_n(displacement)} м.', notes: const ['Формулы применимы при постоянном ускорении.']);
  }
}

class NewtonSecondLawEngine {
  static SubjectEngineResult calculate({required double mass, required double acceleration}) {
    if (![mass, acceleration].every((v) => v.isFinite) || mass < 0) throw ArgumentError('Масса должна быть неотрицательной, значения — конечными.');
    final force = mass * acceleration;
    return SubjectEngineResult(title: 'Второй закон Ньютона', steps: ['Формула: F = ma.', 'Подставляем: F = ${_n(mass)} × ${_n(acceleration)}.', 'Вычисляем результирующую силу вдоль выбранной оси.'], answer: 'F = ${_n(force)} Н', notes: const ['Масса — кг, ускорение — м/с².']);
  }
}

class WorkEnergyEngine {
  static SubjectEngineResult calculate({required double mass, required double velocity}) {
    if (![mass, velocity].every((v) => v.isFinite) || mass < 0) throw ArgumentError('Масса должна быть неотрицательной, значения — конечными.');
    final energy = mass * velocity * velocity / 2;
    return SubjectEngineResult(title: 'Кинетическая энергия', steps: ['Формула: Eₖ = mv²/2.', 'Подставляем: Eₖ = ${_n(mass)} × ${_n(velocity)}² / 2.', 'Вычисляем энергию движения.'], answer: 'Eₖ = ${_n(energy)} Дж', notes: const ['Масса — кг, скорость — м/с.']);
  }
}

class MomentumEngine {
  static SubjectEngineResult calculate({required double mass, required double velocity}) {
    if (![mass, velocity].every((v) => v.isFinite) || mass < 0) throw ArgumentError('Масса должна быть неотрицательной, значения — конечными.');
    final momentum = mass * velocity;
    return SubjectEngineResult(title: 'Импульс тела', steps: ['Формула: p = mv.', 'Подставляем: p = ${_n(mass)} × ${_n(velocity)}.', 'Знак импульса совпадает с направлением скорости.'], answer: 'p = ${_n(momentum)} кг·м/с', notes: const ['Масса — кг, скорость — м/с.']);
  }
}

class ElectricalPowerEngine {
  static SubjectEngineResult calculate({required double voltage, required double current}) {
    if (![voltage, current].every((v) => v.isFinite)) throw ArgumentError('Напряжение и ток должны быть конечными числами.');
    final power = voltage * current;
    return SubjectEngineResult(title: 'Электрическая мощность', steps: [
      'Используем формулу мощности: P = UI.',
      'Подставляем: P = ${_n(voltage)} × ${_n(current)}.',
      'Вычисляем потребляемую или отдаваемую мощность.',
    ], answer: 'P = ${_n(power)} Вт', notes: const ['Для постоянного тока и активной нагрузки. Для переменного тока с реактивной составляющей нужен коэффициент мощности.']);
  }
}

class ResistorNetworkEngine {
  static SubjectEngineResult series(List<double> resistances) => _calculate(resistances, true);
  static SubjectEngineResult parallel(List<double> resistances) => _calculate(resistances, false);

  static SubjectEngineResult _calculate(List<double> resistances, bool isSeries) {
    if (resistances.length < 2 || !resistances.every((r) => r.isFinite && r > 0)) {
      throw ArgumentError('Укажи не менее двух положительных сопротивлений через запятую.');
    }
    final result = isSeries
        ? resistances.reduce((a, b) => a + b)
        : 1 / resistances.map((r) => 1 / r).reduce((a, b) => a + b);
    final formula = isSeries ? 'Rобщ = R₁ + R₂ + … + Rₙ' : '1/Rобщ = 1/R₁ + 1/R₂ + … + 1/Rₙ';
    final substitution = isSeries
        ? resistances.map(_n).join(' + ')
        : resistances.map((r) => '1/${_n(r)}').join(' + ');
    return SubjectEngineResult(title: isSeries ? 'Последовательное соединение' : 'Параллельное соединение', steps: [
      'Формула: $formula.',
      isSeries ? 'Подставляем: Rобщ = $substitution.' : 'Подставляем: 1/Rобщ = $substitution.',
      'Эквивалентное сопротивление рассчитано.',
    ], answer: 'Rобщ = ${_n(result)} Ом', notes: [isSeries ? 'При последовательном соединении ток одинаков во всех элементах.' : 'При параллельном соединении напряжение одинаково на всех ветвях.']);
  }
}

class KirchhoffCurrentEngine {
  static SubjectEngineResult calculate({required List<double> entering, required List<double> leaving}) {
    if (entering.isEmpty || leaving.isEmpty ||
        ![...entering, ...leaving].every((v) => v.isFinite && v >= 0)) {
      throw ArgumentError('Укажи положительные или нулевые токи входящих и выходящих ветвей.');
    }
    final inTotal = entering.fold<double>(0, (sum, value) => sum + value);
    final outTotal = leaving.fold<double>(0, (sum, value) => sum + value);
    final difference = inTotal - outTotal;
    return SubjectEngineResult(title: 'Первый закон Кирхгофа', steps: [
      'Закон узла: сумма входящих токов равна сумме выходящих.',
      'ΣIвх = ${entering.map(_n).join(' + ')} = ${_n(inTotal)} А.',
      'ΣIвых = ${leaving.map(_n).join(' + ')} = ${_n(outTotal)} А.',
      'Невязка: ΣIвх − ΣIвых = ${_n(difference)} А.',
    ], answer: difference.abs() < 1e-9 ? 'Баланс соблюдён: токи равны.' : 'Баланс не соблюдён: разница ${_n(difference.abs())} А.',
    notes: const ['Проверь направления токов и полноту списка ветвей.']);
  }
}

class ChemistryEngine {
  static const Map<String, double> _atomicMasses = {
    'H': 1.008, 'He': 4.0026, 'Li': 6.94, 'Be': 9.0122, 'B': 10.81,
    'C': 12.011, 'N': 14.007, 'O': 15.999, 'F': 18.998, 'Ne': 20.180,
    'Na': 22.990, 'Mg': 24.305, 'Al': 26.982, 'Si': 28.085, 'P': 30.974,
    'S': 32.06, 'Cl': 35.45, 'Ar': 39.948, 'K': 39.098, 'Ca': 40.078,
    'Cr': 51.996, 'Mn': 54.938, 'Fe': 55.845, 'Co': 58.933, 'Ni': 58.693,
    'Cu': 63.546, 'Zn': 65.38, 'Br': 79.904, 'Ag': 107.868, 'I': 126.904,
    'Ba': 137.327, 'Au': 196.967, 'Hg': 200.592, 'Pb': 207.2,
  };

  static SubjectEngineResult molarMass(String formula) {
    final source = formula.replaceAll(' ', '');
    if (source.isEmpty) throw ArgumentError('Введи химическую формулу, например H2SO4 или Ca(OH)2.');
    var index = 0;
    final contributions = <String>[];

    int readCount() {
      final start = index;
      while (index < source.length && RegExp(r'[0-9]').hasMatch(source[index])) { index++; }
      if (start == index) return 1;
      final count = int.parse(source.substring(start, index));
      if (count < 1) throw ArgumentError('Индекс элемента должен быть положительным.');
      return count;
    }

    Map<String, int> parseGroup({bool nested = false}) {
      final counts = <String, int>{};
      while (index < source.length) {
        final char = source[index];
        if (char == ')') {
          if (!nested) throw ArgumentError('Лишняя закрывающая скобка в формуле.');
          index++;
          return counts;
        }
        if (char == '(') {
          index++;
          final group = parseGroup(nested: true);
          final multiplier = readCount();
          for (final entry in group.entries) {
            counts[entry.key] = (counts[entry.key] ?? 0) + entry.value * multiplier;
          }
          continue;
        }
        if (!RegExp(r'[A-Z]').hasMatch(char)) throw ArgumentError('Некорректный символ «$char» в химической формуле.');
        final start = index++;
        while (index < source.length && RegExp(r'[a-z]').hasMatch(source[index])) { index++; }
        final element = source.substring(start, index);
        if (!_atomicMasses.containsKey(element)) throw ArgumentError('Элемент $element пока отсутствует в таблице атомных масс STUDIA.');
        counts[element] = (counts[element] ?? 0) + readCount();
      }
      if (nested) throw ArgumentError('Не закрыта скобка в химической формуле.');
      return counts;
    }

    final counts = parseGroup();
    if (counts.isEmpty) throw ArgumentError('Не удалось разобрать химическую формулу.');
    var total = 0.0;
    for (final element in counts.keys.toList()..sort()) {
      final amount = counts[element]!;
      final contribution = _atomicMasses[element]! * amount;
      total += contribution;
      contributions.add('$element: ${_n(_atomicMasses[element]!)} × $amount = ${_n(contribution)}');
    }
    return SubjectEngineResult(
      title: 'Молярная масса вещества',
      steps: ['Разбираем формулу $source и считаем количество атомов каждого элемента.', ...contributions, 'Складываем вклады всех элементов.'],
      answer: 'M($source) = ${_n(total)} г/моль',
      notes: const ['Использованы стандартные относительные атомные массы. Результат округлён для отображения.'],
    );
  }

  static SubjectEngineResult amountOfSubstance({required double mass, required double molarMass}) {
    if (![mass, molarMass].every((v) => v.isFinite) || mass < 0 || molarMass <= 0) {
      throw ArgumentError('Масса должна быть неотрицательной, а молярная масса — положительной.');
    }
    final amount = mass / molarMass;
    return SubjectEngineResult(
      title: 'Количество вещества',
      steps: ['Формула: n = m / M.', 'Подставляем: n = ${_n(mass)} / ${_n(molarMass)}.', 'Делим массу вещества на молярную массу.'],
      answer: 'n = ${_n(amount)} моль',
      notes: const ['Масса m — в граммах, молярная масса M — в г/моль.'],
    );
  }

  static SubjectEngineResult massFraction({required double soluteMass, required double solutionMass}) {
    if (![soluteMass, solutionMass].every((v) => v.isFinite) || soluteMass < 0 || solutionMass <= 0 || soluteMass > solutionMass) {
      throw ArgumentError('Масса растворённого вещества не может быть отрицательной или больше массы раствора; масса раствора должна быть положительной.');
    }
    final fraction = soluteMass / solutionMass;
    return SubjectEngineResult(
      title: 'Массовая доля вещества в растворе',
      steps: ['Формула: ω = m(вещества) / m(раствора).', 'Подставляем: ω = ${_n(soluteMass)} / ${_n(solutionMass)}.', 'Умножаем долю на 100%, чтобы получить массовую долю в процентах.'],
      answer: 'ω = ${_n(fraction * 100)} %',
      notes: const ['Масса раствора включает растворённое вещество и растворитель.'],
    );
  }
}


class NumberBaseEngine {
  static SubjectEngineResult convert(String input, {required int fromBase, required int toBase}) {
    if (fromBase < 2 || fromBase > 36 || toBase < 2 || toBase > 36) throw ArgumentError('Основание системы счисления должно быть от 2 до 36.');
    final source = input.trim().toUpperCase();
    if (source.isEmpty || !RegExp(r'^[0-9A-Z]+$').hasMatch(source)) throw ArgumentError('Введи целое число без пробелов и знака.');
    var value = BigInt.zero;
    for (final char in source.codeUnits) {
      final digit = char >= 48 && char <= 57 ? char - 48 : char - 55;
      if (digit >= fromBase) throw ArgumentError('Цифра ${String.fromCharCode(char)} недопустима для основания $fromBase.');
      value = value * BigInt.from(fromBase) + BigInt.from(digit);
    }
    final converted = value.toRadixString(toBase).toUpperCase();
    return SubjectEngineResult(title: 'Перевод систем счисления', steps: [
      'Исходная запись: $source, основание $fromBase.',
      'Десятичное значение: ${value.toString()}.',
      'Переводим то же целое число в систему с основанием $toBase.',
    ], answer: '$source (основание $fromBase) = $converted (основание $toBase)',
    notes: const ['Поддерживаются целые числа и основания от 2 до 36. Дробные числа и отрицательные значения не поддерживаются.']);
  }
}

class MemoryBandwidthEngine {
  static SubjectEngineResult calculate({required double transferRateMt, required int channels, required int busWidthBits}) {
    if (!transferRateMt.isFinite || transferRateMt <= 0 || channels < 1 || channels > 16 || busWidthBits < 1 || busWidthBits > 1024) throw ArgumentError('Скорость передачи должна быть положительной; проверь число каналов и ширину шины.');
    final bandwidth = transferRateMt * 1000000 * channels * busWidthBits / 8 / 1e9;
    return SubjectEngineResult(title: 'Пропускная способность памяти', steps: [
      'Формула: скорость передачи × число каналов × ширина шины / 8.',
      'Подставляем: $transferRateMt млн передач/с × $channels × $busWidthBits бит / 8.',
      'Переводим байты в гигабайты в секунду.',
    ], answer: 'Теоретический максимум ≈ ${_n(bandwidth)} ГБ/с',
    notes: const ['Это теоретическая пиковая величина; реальные результаты ниже из-за накладных расходов. MT/s — скорость передачи, а не физическая тактовая частота.']);
  }
}

class PowerSupplyEngine {
  static SubjectEngineResult calculate({required double cpuWatts, required double gpuWatts, required double otherWatts, double headroomPercent = 30}) {
    if (![cpuWatts, gpuWatts, otherWatts, headroomPercent].every((v) => v.isFinite) || cpuWatts < 0 || gpuWatts < 0 || otherWatts < 0 || headroomPercent < 0 || headroomPercent > 200) throw ArgumentError('Мощности должны быть неотрицательными, запас — от 0 до 200%.');
    final base = cpuWatts + gpuWatts + otherWatts;
    final recommended = base * (1 + headroomPercent / 100);
    return SubjectEngineResult(title: 'Оценка мощности блока питания', steps: [
      'Складываем потребление CPU, GPU и остальных компонентов.',
      'Базовая нагрузка: ${_n(cpuWatts)} + ${_n(gpuWatts)} + ${_n(otherWatts)} = ${_n(base)} Вт.',
      'Добавляем запас $headroomPercent%.',
    ], answer: 'Нагрузка: ${_n(base)} Вт; ориентир по номиналу БП: не менее ${_n(recommended)} Вт.',
    notes: const ['Предварительная оценка, не гарантия совместимости. Учитывай рекомендации GPU, качество БП, разъёмы и пиковые нагрузки.']);
  }
}

class VoltageDividerEngine {
  static SubjectEngineResult calculate({required double inputVoltage, required double upperResistance, required double lowerResistance}) {
    if (![inputVoltage, upperResistance, lowerResistance].every((v) => v.isFinite) || inputVoltage < 0 || upperResistance <= 0 || lowerResistance <= 0) throw ArgumentError('Напряжение должно быть неотрицательным, сопротивления — положительными.');
    final output = inputVoltage * lowerResistance / (upperResistance + lowerResistance);
    final current = inputVoltage / (upperResistance + lowerResistance);
    return SubjectEngineResult(title: 'Делитель напряжения', steps: [
      'Формула: Uвых = Uвх × R₂ / (R₁ + R₂).',
      'Подставляем: Uвых = ${_n(inputVoltage)} × ${_n(lowerResistance)} / (${_n(upperResistance)} + ${_n(lowerResistance)}).',
      'Ток цепи: I = Uвх / (R₁ + R₂) = ${_n(current)} А.',
    ], answer: 'Uвых = ${_n(output)} В; I = ${_n(current)} А',
    notes: const ['Предполагается, что выход не нагружен или нагрузка почти не влияет на делитель.']);
  }
}

class ElectricalEnergyEngine {
  static SubjectEngineResult calculate({required double powerWatts, required double timeHours}) {
    if (![powerWatts, timeHours].every((v) => v.isFinite) || powerWatts < 0 || timeHours < 0) throw ArgumentError('Мощность и время должны быть неотрицательными.');
    final wh = powerWatts * timeHours;
    return SubjectEngineResult(title: 'Электрическая энергия', steps: [
      'Формула: E = P × t.',
      'Подставляем: E = ${_n(powerWatts)} Вт × ${_n(timeHours)} ч.',
      'Переводим ватт-часы в киловатт-часы делением на 1000.',
    ], answer: 'E = ${_n(wh)} Вт·ч = ${_n(wh / 1000)} кВт·ч',
    notes: const ['Предполагается постоянная мощность на всём интервале времени.']);
  }
}


class Matrix2x2Engine {
  static SubjectEngineResult calculate(String input, {required String operation}) {
    final rows = input.trim().split(';');
    if (rows.length != 2) throw ArgumentError('Введи две строки матрицы через точку с запятой: 1, 2; 3, 4.');
    final matrix = rows.map((row) => row.split(',').map((v) => double.tryParse(v.trim().replaceAll(',', '.'))).toList()).toList();
    if (matrix.any((row) => row.length != 2 || row.any((v) => v == null || !v.isFinite))) {
      throw ArgumentError('Матрица должна содержать ровно четыре конечных числа: a, b; c, d.');
    }
    final a = matrix[0][0]!, b = matrix[0][1]!, c = matrix[1][0]!, d = matrix[1][1]!;
    final determinant = a * d - b * c;
    if (operation == 'determinant') {
      return SubjectEngineResult(title: 'Определитель матрицы 2×2', steps: [
        'Матрица: [[${_n(a)}, ${_n(b)}], [${_n(c)}, ${_n(d)}]].',
        'Для матрицы 2×2: det(A) = ad − bc.',
        'Подставляем: ${_n(a)} × ${_n(d)} − ${_n(b)} × ${_n(c)} = ${_n(determinant)}.',
      ], answer: 'det(A) = ${_n(determinant)}');
    }
    if (operation == 'inverse') {
      if (determinant == 0) throw ArgumentError('Обратной матрицы не существует: определитель равен нулю.');
      final values = [d / determinant, -b / determinant, -c / determinant, a / determinant];
      return SubjectEngineResult(title: 'Обратная матрица 2×2', steps: [
        'Сначала находим определитель: det(A) = ad − bc = ${_n(determinant)}.',
        'Формула: A⁻¹ = 1/det(A) × [[d, −b], [−c, a]].',
        'Подставляем элементы и делим каждый на определитель.',
      ], answer: 'A⁻¹ = [[${_n(values[0])}, ${_n(values[1])}], [${_n(values[2])}, ${_n(values[3])}]]');
    }
    throw ArgumentError('Неизвестная операция с матрицей.');
  }
}

class ComplexNumberEngine {
  static SubjectEngineResult calculate({required double real1, required double imaginary1, required double real2, required double imaginary2, required String operation}) {
    if (![real1, imaginary1, real2, imaginary2].every((v) => v.isFinite)) throw ArgumentError('Все части комплексных чисел должны быть конечными.');
    final a = real1, b = imaginary1, c = real2, d = imaginary2;
    late final double real, imaginary;
    late final String formula, symbol;
    switch (operation) {
      case 'add':
        real = a + c; imaginary = b + d; formula = '(a + c) + (b + d)i'; symbol = 'сложение'; break;
      case 'subtract':
        real = a - c; imaginary = b - d; formula = '(a − c) + (b − d)i'; symbol = 'вычитание'; break;
      case 'multiply':
        real = a * c - b * d; imaginary = a * d + b * c; formula = '(ac − bd) + (ad + bc)i'; symbol = 'умножение'; break;
      case 'divide':
        final denominator = c * c + d * d;
        if (denominator == 0) throw ArgumentError('Деление на ноль: второе комплексное число равно 0 + 0i.');
        real = (a * c + b * d) / denominator;
        imaginary = (b * c - a * d) / denominator;
        formula = '((ac + bd) / (c² + d²)) + ((bc − ad) / (c² + d²))i'; symbol = 'деление'; break;
      default:
        throw ArgumentError('Неизвестная операция с комплексными числами.');
    }
    final sign = imaginary < 0 ? ' − ' : ' + ';
    return SubjectEngineResult(title: 'Комплексные числа: $symbol', steps: [
      'Первое число: z₁ = ${_n(a)} + (${_n(b)})i.',
      'Второе число: z₂ = ${_n(c)} + (${_n(d)})i.',
      'Используем формулу: $formula.',
      'Вычисляем действительную и мнимую части отдельно.',
    ], answer: 'z = ${_n(real)}$sign${_n(imaginary.abs())}i');
  }
}

class DataSizeEngine {
  static SubjectEngineResult calculate({required double bytes}) {
    if (!bytes.isFinite || bytes < 0) throw ArgumentError('Объём данных должен быть конечным и неотрицательным.');
    String fmt(double value) => _n(value);
    return SubjectEngineResult(title: 'Единицы измерения объёма данных', steps: [
      'Исходный объём: ${fmt(bytes)} байт.',
      'Десятичные единицы: 1 kB = 1000 B, 1 MB = 1000 kB, 1 GB = 1000 MB.',
      'Двоичные единицы: 1 KiB = 1024 B, 1 MiB = 1024 KiB, 1 GiB = 1024 MiB.',
    ], answer: '${fmt(bytes)} B\n${fmt(bytes / 1000)} kB · ${fmt(bytes / 1000000)} MB · ${fmt(bytes / 1000000000)} GB\n${fmt(bytes / 1024)} KiB · ${fmt(bytes / 1048576)} MiB · ${fmt(bytes / 1073741824)} GiB',
    notes: const ['kB/MB/GB — десятичные единицы SI; KiB/MiB/GiB — двоичные единицы IEC. В характеристиках накопителей обычно используют десятичные GB, а операционные системы могут показывать двоичные величины.']);
  }
}


class TrigonometryEngine {
  static SubjectEngineResult calculate({required double angleDegrees, required String operation}) {
    if (!angleDegrees.isFinite) throw ArgumentError('Угол должен быть конечным числом.');
    final r = angleDegrees * 3.141592653589793 / 180;
    final s = math.sin(r), c = math.cos(r);
    late final double value;
    late final String label;
    switch (operation) {
      case 'sin': value = s; label = 'sin'; break;
      case 'cos': value = c; label = 'cos'; break;
      case 'tan':
        if (c.abs() < 1e-12) throw ArgumentError('Тангенс не определён для этого угла.');
        value = s / c; label = 'tg'; break;
      default: throw ArgumentError('Неизвестная тригонометрическая функция.');
    }
    return SubjectEngineResult(title: 'Тригонометрия: $label', steps: [
      'Переводим градусы в радианы: α = $angleDegrees × π / 180 = ${_n(r)} рад.',
      'Вычисляем значение функции $label для угла α.',
    ], answer: '$label($angleDegrees°) = ${_n(value)}',
      notes: const ['Угол вводится в градусах. Результат округляется только для отображения.']);
  }

}

class Vector2DEngine {
  static SubjectEngineResult calculate(String input, {required String operation}) {
    final rows = input.trim().split(';');
    List<double> parse(String row) {
      final v = row.split(',').map((x) => double.tryParse(x.trim())).toList();
      if (v.length != 2 || v.any((x) => x == null || !x.isFinite)) {
        throw ArgumentError('Каждый вектор должен содержать два числа: x, y.');
      }
      return v.cast<double>();
    }
    final one = operation == 'magnitude';
    if (rows.length != (one ? 1 : 2)) {
      throw ArgumentError(one ? 'Введи один вектор: x, y.' : 'Введи два вектора: x₁, y₁; x₂, y₂.');
    }
    final a = parse(rows[0]), x = a[0], y = a[1];
    if (one) {
      final length = math.sqrt(x*x + y*y);
      return SubjectEngineResult(title: 'Длина вектора', steps: [
        'Формула: |a| = √(x² + y²).',
        '|a| = √(${_n(x*x)} + ${_n(y*y)}) = √${_n(x*x+y*y)}.',
      ], answer: '|a| = ${_n(length)}');
    }
    final b = parse(rows[1]), u = b[0], v = b[1];
    switch (operation) {
      case 'add':
        return SubjectEngineResult(title: 'Сумма векторов', steps: [
          'Складываем соответствующие координаты.',
          '(${_n(x)} + ${_n(u)}; ${_n(y)} + ${_n(v)}).',
        ], answer: 'a + b = (${_n(x+u)}; ${_n(y+v)})');
      case 'subtract':
        return SubjectEngineResult(title: 'Разность векторов', steps: [
          'Вычитаем соответствующие координаты.',
          '(${_n(x)} − ${_n(u)}; ${_n(y)} − ${_n(v)}).',
        ], answer: 'a − b = (${_n(x-u)}; ${_n(y-v)})');
      case 'dot':
        return SubjectEngineResult(title: 'Скалярное произведение', steps: [
          'Формула: a · b = x₁x₂ + y₁y₂.',
          'Подставляем координаты и складываем произведения.',
        ], answer: 'a · b = ${_n(x*u+y*v)}');
      default: throw ArgumentError('Неизвестная операция с векторами.');
    }
  }

}

class LogicTruthTableEngine {
  static SubjectEngineResult generate(String expression) {
    final source = expression.replaceAll(' ', '').toUpperCase();
    if (source.isEmpty) throw ArgumentError('Введи логическое выражение.');
    final variables = source.split('').where((c) => RegExp(r'^[A-Z]$').hasMatch(c)).toSet().toList()..sort();
    if (variables.isEmpty || variables.length > 4) throw ArgumentError('Используй от 1 до 4 переменных A–Z.');
    if (source.split('').any((c) => !RegExp(r'^[A-Z!&|^()]$').hasMatch(c))) {
      throw ArgumentError('Допустимы переменные A–Z, скобки и операции !, &, |, ^.');
    }
    final rows = <String>[];
    for (var mask = 0; mask < (1 << variables.length); mask++) {
      final values = <String, bool>{};
      for (var i = 0; i < variables.length; i++) {
        values[variables[i]] = (mask & (1 << (variables.length-i-1))) != 0;
      }
      final result = _BooleanParser(source, values).parse();
      rows.add('${variables.map((v) => values[v]! ? '1' : '0').join(' | ')} | ${result ? '1' : '0'}');
    }
    return SubjectEngineResult(title: 'Таблица истинности', steps: [
      'Переменные: ${variables.join(', ')}.',
      'Приоритет: ! (НЕ), & (И), ^ (исключающее ИЛИ), | (ИЛИ).',
      'Перебираем все ${1 << variables.length} возможных набора значений.',
    ], answer: '${variables.join(' | ')} | F\n${rows.join('\n')}',
      notes: const ['1 — истина, 0 — ложь. Поддерживаются выражения максимум с четырьмя переменными.']);
  }
}

class _BooleanParser {
  _BooleanParser(this.source, this.values);
  final String source;
  final Map<String, bool> values;
  int index = 0;
  bool parse() {
    final value = _or();
    if (index != source.length) throw ArgumentError('Проверь скобки и расположение операторов.');
    return value;
  }
  bool _or() {
    var value = _xor();
    while (_take('|')) { value = value | _xor(); }
    return value;
  }
  bool _xor() {
    var value = _and();
    while (_take('^')) { value = value ^ _and(); }
    return value;
  }
  bool _and() {
    var value = _unary();
    while (_take('&')) { value = value & _unary(); }
    return value;
  }
  bool _unary() {
    if (_take('!')) return !_unary();
    if (_take('(')) {
      final value = _or();
      if (!_take(')')) throw ArgumentError('Не закрыта круглая скобка.');
      return value;
    }
    if (index >= source.length) throw ArgumentError('Не хватает переменной.');
    final token = source[index++];
    if (!values.containsKey(token)) throw ArgumentError('Ожидалась переменная A–Z.');
    return values[token]!;
  }
  bool _take(String token) {
    if (index < source.length && source[index] == token) { index++; return true; }
    return false;
  }
}



class ArithmeticProgressionEngine {
  static SubjectEngineResult calculate({required double first, required double difference, required int count, required String operation}) {
    if (![first, difference].every((v) => v.isFinite) || count < 1 || count > 1000000000) {
      throw ArgumentError('Первый член и разность должны быть конечными, количество — целым положительным числом.');
    }
    final last = first + (count - 1) * difference;
    if (!last.isFinite) throw ArgumentError('Результат выходит за допустимый числовой диапазон.');
    if (operation == 'term') {
      return SubjectEngineResult(title: 'Арифметическая прогрессия', steps: [
        'Формула n-го члена: aₙ = a₁ + (n − 1)d.',
        'Подставляем: aₙ = $first + ($count − 1) × $difference.',
      ], answer: 'aₙ = ${_n(last)}');
    }
    if (operation == 'sum') {
      final sum = count * (first + last) / 2;
      if (!sum.isFinite) throw ArgumentError('Сумма выходит за допустимый числовой диапазон.');
      return SubjectEngineResult(title: 'Сумма арифметической прогрессии', steps: [
        'Сначала находим последний член: aₙ = a₁ + (n − 1)d = ${_n(last)}.',
        'Формула суммы: Sₙ = n(a₁ + aₙ) / 2.',
        'Подставляем: Sₙ = $count × ($first + ${_n(last)}) / 2.',
      ], answer: 'Sₙ = ${_n(sum)}');
    }
    throw ArgumentError('Неизвестная операция арифметической прогрессии.');
  }
}

class GeometricProgressionEngine {
  static SubjectEngineResult calculate({required double first, required double ratio, required int count, required String operation}) {
    if (![first, ratio].every((v) => v.isFinite) || count < 1 || count > 1000000000) {
      throw ArgumentError('Первый член и знаменатель должны быть конечными, количество — целым положительным числом.');
    }
    final exponent = count - 1;
    final last = first * math.pow(ratio, exponent).toDouble();
    if (!last.isFinite) throw ArgumentError('Последний член выходит за допустимый числовой диапазон.');
    if (operation == 'term') {
      return SubjectEngineResult(title: 'Геометрическая прогрессия', steps: [
        'Формула n-го члена: bₙ = b₁ × qⁿ⁻¹.',
        'Подставляем: bₙ = $first × $ratio^$exponent.',
      ], answer: 'bₙ = ${_n(last)}');
    }
    if (operation == 'sum') {
      final sum = ratio == 1 ? first * count : first * (math.pow(ratio, count).toDouble() - 1) / (ratio - 1);
      if (!sum.isFinite) throw ArgumentError('Сумма выходит за допустимый числовой диапазон.');
      return SubjectEngineResult(title: 'Сумма геометрической прогрессии', steps: [
        ratio == 1 ? 'Так как q = 1, все члены равны a₁.' : 'Формула: Sₙ = b₁(qⁿ − 1)/(q − 1).',
        'Первый член: $first; знаменатель: $ratio; число членов: $count.',
      ], answer: 'Sₙ = ${_n(sum)}');
    }
    throw ArgumentError('Неизвестная операция геометрической прогрессии.');
  }
}

class LogarithmEngine {
  static SubjectEngineResult calculate({required double base, required double argument}) {
    if (![base, argument].every((v) => v.isFinite) || base <= 0 || base == 1 || argument <= 0) {
      throw ArgumentError('Основание должно быть положительным и не равным 1, аргумент — положительным.');
    }
    final result = math.log(argument) / math.log(base);
    if (!result.isFinite) throw ArgumentError('Логарифм не удалось вычислить для этих значений.');
    return SubjectEngineResult(title: 'Логарифм по произвольному основанию', steps: [
      'Используем формулу перехода: logₐ(b) = ln(b) / ln(a).',
      'Подставляем: ln($argument) / ln($base).',
      'Вычисляем значение логарифма.',
    ], answer: 'logₐ(b) = ${_n(result)}',
      notes: const ['Область определения: a > 0, a ≠ 1; b > 0.']);
  }
}

class ExponentialEngine {
  static SubjectEngineResult calculate({required double base, required double exponent}) {
    if (![base, exponent].every((v) => v.isFinite) || (base < 0 && exponent != exponent.roundToDouble()) || (base == 0 && exponent <= 0)) {
      throw ArgumentError('Отрицательное основание допустимо только с целым показателем; 0 в нулевой или отрицательной степени не определён.');
    }
    final result = math.pow(base, exponent).toDouble();
    if (!result.isFinite) throw ArgumentError('Результат не является конечным числом.');
    return SubjectEngineResult(title: 'Показательное выражение', steps: [
      'Записываем выражение: aˣ.',
      'Подставляем: $base^$exponent.',
      'Вычисляем степень.',
    ], answer: '$base^$exponent = ${_n(result)}');
  }
}


class DefinitePolynomialIntegralEngine {
  static SubjectEngineResult calculate(List<double> coefficients, {required double lower, required double upper}) {
    if (coefficients.isEmpty || !coefficients.every((v) => v.isFinite) || !lower.isFinite || !upper.isFinite) {
      throw ArgumentError('Коэффициенты и пределы интегрирования должны быть конечными числами.');
    }
    double primitive(double x) {
      var sum = 0.0;
      var power = x;
      for (var index = 0; index < coefficients.length; index++) {
        sum += coefficients[index] * power / (index + 1);
        power *= x;
      }
      return sum;
    }
    final atUpper = primitive(upper);
    final atLower = primitive(lower);
    final value = atUpper - atLower;
    if (![atUpper, atLower, value].every((v) => v.isFinite)) {
      throw ArgumentError('Результат интегрирования выходит за числовой диапазон.');
    }
    final polynomial = coefficients.asMap().entries.map((entry) {
      final power = entry.key + 1;
      final coefficient = entry.value / power;
      return '${_n(coefficient)}x^$power';
    }).toList().reversed.join(' + ');
    return SubjectEngineResult(
      title: 'Определённый интеграл многочлена',
      steps: [
        'Записываем первообразную F(x) = $polynomial.',
        'Используем формулу Ньютона — Лейбница: ∫ₐᵇ f(x)dx = F(b) − F(a).',
        'F($upper) = ${_n(atUpper)}; F($lower) = ${_n(atLower)}.',
        'Вычитаем значение в нижнем пределе из значения в верхнем.',
      ],
      answer: '∫[${_n(lower)}; ${_n(upper)}] f(x)dx = ${_n(value)}',
      notes: const ['Коэффициенты многочлена вводятся от свободного члена к старшей степени. Интегрирование выполняется аналитически для многочлена.'],
    );
  }
}

class FreeFallEngine {
  static SubjectEngineResult calculate({required double initialHeight, required double initialVelocity, required double time, double gravity = 9.81}) {
    if (![initialHeight, initialVelocity, time, gravity].every((v) => v.isFinite) || initialHeight < 0 || time < 0 || gravity <= 0) {
      throw ArgumentError('Высота и время должны быть неотрицательными, g — положительным; все значения должны быть конечными.');
    }
    final height = initialHeight + initialVelocity * time - gravity * time * time / 2;
    final velocity = initialVelocity - gravity * time;
    if (!height.isFinite || !velocity.isFinite) throw ArgumentError('Результат выходит за числовой диапазон.');
    return SubjectEngineResult(
      title: 'Вертикальное движение под действием тяжести',
      steps: [
        'Выбираем направление вверх положительным; ускорение a = −g = −${_n(gravity)} м/с².',
        'Высота: h = h₀ + v₀t − gt²/2.',
        'Скорость: v = v₀ − gt.',
        'Подставляем h₀ = ${_n(initialHeight)} м, v₀ = ${_n(initialVelocity)} м/с, t = ${_n(time)} с.',
      ],
      answer: 'h = ${_n(height)} м; v = ${_n(velocity)} м/с',
      notes: const ['Модель без сопротивления воздуха. Отрицательная высота означает, что расчётное время позже момента достижения уровня h = 0.'],
    );
  }
}

class CircularMotionEngine {
  static SubjectEngineResult calculate({required double speed, required double radius}) {
    if (![speed, radius].every((v) => v.isFinite) || speed < 0 || radius <= 0) {
      throw ArgumentError('Скорость должна быть неотрицательной, радиус — положительным.');
    }
    final acceleration = speed * speed / radius;
    final angularVelocity = speed / radius;
    final frequency = angularVelocity / (2 * math.pi);
    if (![acceleration, angularVelocity, frequency].every((v) => v.isFinite)) {
      throw ArgumentError('Результат выходит за числовой диапазон.');
    }
    return SubjectEngineResult(
      title: 'Равномерное движение по окружности',
      steps: [
        'Центростремительное ускорение: aц = v² / r.',
        'Угловая скорость: ω = v / r.',
        'Частота вращения: ν = ω / (2π).',
        'Подставляем v = ${_n(speed)} м/с и r = ${_n(radius)} м.',
      ],
      answer: 'aц = ${_n(acceleration)} м/с²; ω = ${_n(angularVelocity)} рад/с; ν = ${_n(frequency)} Гц',
      notes: const ['Модель предполагает постоянную по модулю скорость и круговую траекторию.'],
    );
  }
}

class CacheAddressEngine {
  static SubjectEngineResult calculate({required int address, required int addressBits, required int cacheSizeBytes, required int lineSizeBytes, required int associativity}) {
    if (addressBits < 1 || addressBits > 62) throw ArgumentError('Разрядность адреса должна быть от 1 до 62 бит.');
    if (address < 0 || address >= (1 << addressBits)) throw ArgumentError('Адрес не помещается в выбранную разрядность.');
    bool powerOfTwo(int n) => n > 0 && (n & (n - 1)) == 0;
    if (!powerOfTwo(cacheSizeBytes) || !powerOfTwo(lineSizeBytes) || !powerOfTwo(associativity)) throw ArgumentError('Размер кэша, строки и ассоциативность должны быть степенями двойки.');
    if (cacheSizeBytes % (lineSizeBytes * associativity) != 0) throw ArgumentError('Размер кэша должен делиться на произведение размера строки и ассоциативности.');
    final sets = cacheSizeBytes ~/ (lineSizeBytes * associativity);
    if (!powerOfTwo(sets)) throw ArgumentError('Количество наборов кэша должно быть степенью двойки.');
    final offsetBits = _log2(lineSizeBytes), indexBits = _log2(sets), tagBits = addressBits - offsetBits - indexBits;
    if (tagBits < 0) throw ArgumentError('Параметры кэша требуют больше бит, чем содержит адрес.');
    final offset = address & (lineSizeBytes - 1);
    final index = (address >> offsetBits) & (sets - 1);
    final tag = address >> (offsetBits + indexBits);
    return SubjectEngineResult(title: 'Разбор адреса кэш-памяти', steps: [
      'Количество наборов: ${sets} = ${cacheSizeBytes} / (${lineSizeBytes} × ${associativity}).',
      'Смещение внутри строки: log₂(${lineSizeBytes}) = ${offsetBits} бит.',
      'Индекс набора: log₂(${sets}) = ${indexBits} бит.',
      'Тег: ${addressBits} − ${offsetBits} − ${indexBits} = ${tagBits} бит.',
      'Разбиваем адрес ${address} на тег, индекс и смещение.',
    ], answer: 'Тег: ${tag} (${tagBits} бит)\nИндекс набора: ${index} (${indexBits} бит)\nСмещение: ${offset} (${offsetBits} бит)',
      notes: const ['Модель: физический адрес, set-associative cache; виртуальная адресация и дополнительные биты состояния не учитываются.']);
  }
  static int _log2(int value) { var bits = 0; while (value > 1) { value >>= 1; bits++; } return bits; }
}

class CapacitorNetworkEngine {
  static SubjectEngineResult calculate(List<double> capacitances, {required String operation}) {
    if (capacitances.length < 2 || !capacitances.every((c) => c.isFinite && c > 0)) throw ArgumentError('Укажи не менее двух положительных ёмкостей в фарадах.');
    late final double result;
    late final String formula;
    if (operation == 'parallel') {
      result = capacitances.reduce((a, b) => a + b);
      formula = 'Cобщ = C₁ + C₂ + … + Cₙ';
    } else if (operation == 'series') {
      result = 1 / capacitances.map((c) => 1 / c).reduce((a, b) => a + b);
      formula = '1/Cобщ = 1/C₁ + 1/C₂ + … + 1/Cₙ';
    } else { throw ArgumentError('Неизвестный тип соединения конденсаторов.'); }
    return SubjectEngineResult(title: operation == 'parallel' ? 'Параллельное соединение конденсаторов' : 'Последовательное соединение конденсаторов',
      steps: [formula, 'Подставляем ёмкости: ${capacitances.map(_n).join(', ')} Ф.', 'Вычисляем эквивалентную ёмкость.'],
      answer: 'Cобщ = ${_n(result)} Ф (${_n(result * 1e6)} мкФ)',
      notes: const ['Предполагаются идеальные конденсаторы. Реальные допуски и паразитные параметры не учитываются.']);
  }
}

class CapacitorEnergyEngine {
  static SubjectEngineResult calculate({required double capacitanceFarads, required double voltage}) {
    if (![capacitanceFarads, voltage].every((v) => v.isFinite) || capacitanceFarads < 0) throw ArgumentError('Ёмкость должна быть неотрицательной, значения — конечными числами.');
    final energy = capacitanceFarads * voltage * voltage / 2;
    return SubjectEngineResult(title: 'Энергия заряженного конденсатора', steps: [
      'Формула: W = CU² / 2.',
      'Подставляем: W = ${_n(capacitanceFarads)} × ${_n(voltage)}² / 2.',
      'Вычисляем запасённую энергию.',
    ], answer: 'W = ${_n(energy)} Дж', notes: const ['Ёмкость вводится в фарадах, напряжение — в вольтах.']);
  }
}

class RcTimeConstantEngine {
  static SubjectEngineResult calculate({required double resistanceOhms, required double capacitanceFarads}) {
    if (![resistanceOhms, capacitanceFarads].every((v) => v.isFinite) || resistanceOhms < 0 || capacitanceFarads < 0) throw ArgumentError('Сопротивление и ёмкость должны быть неотрицательными конечными числами.');
    final tau = resistanceOhms * capacitanceFarads;
    return SubjectEngineResult(title: 'Постоянная времени RC-цепи', steps: [
      'Формула: τ = RC.',
      'Подставляем: τ = ${_n(resistanceOhms)} × ${_n(capacitanceFarads)}.',
      'Через одну постоянную времени переходный процесс проходит примерно 63,2% полного изменения.',
    ], answer: 'τ = ${_n(tau)} с; 5τ ≈ ${_n(5 * tau)} с',
      notes: const ['Оценка 5τ ≈ 99,3% установившегося изменения подходит для простой RC-цепи первого порядка.']);
  }
}
