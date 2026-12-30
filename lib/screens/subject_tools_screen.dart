import 'package:flutter/material.dart';
import '../engines/subject_engines.dart';
import '../studia_app.dart';

class SubjectToolsScreen extends StatefulWidget {
  const SubjectToolsScreen({super.key});

  @override
  State<SubjectToolsScreen> createState() => _SubjectToolsScreenState();
}

class _SubjectToolsScreenState extends State<SubjectToolsScreen> {
  String _tool = 'Математика · линейное уравнение';
  final _a = TextEditingController(text: '2');
  final _b = TextEditingController(text: '5');
  final _c = TextEditingController(text: '13');
  final _u = TextEditingController(text: '12');
  final _i = TextEditingController(text: '2');
  final _r = TextEditingController();
  final _cidr = TextEditingController(text: '192.168.1.10/24');
  final _a2 = TextEditingController(text: '1');
  final _b2 = TextEditingController(text: '-1');
  final _c2 = TextEditingController(text: '1');
  final _poly = TextEditingController(text: '1, 2, 3');
  SubjectEngineResult? _result;
  String? _error;

  bool get _math => _tool == 'Математика · линейное уравнение';
  bool get _ohm => _tool == 'Электротехника · закон Ома';
  bool get _power => _tool == 'Электротехника · мощность';
  bool get _series => _tool == 'Электротехника · последовательное соединение';
  bool get _parallel => _tool == 'Электротехника · параллельное соединение';
  bool get _kirchhoff => _tool == 'Электротехника · первый закон Кирхгофа';
  bool get _divider => _tool == 'Электротехника · делитель напряжения';
  bool get _electricEnergy => _tool == 'Электротехника · энергия';
  bool get _numberBase => _tool == 'ИТ · системы счисления';
  bool get _bandwidth => _tool == 'Аппаратная часть · пропускная способность памяти';
  bool get _psu => _tool == 'Аппаратная часть · мощность БП';
  bool get _cache => _tool == 'Аппаратная часть · разбор адреса кэша';
  bool get _capacitorNetwork => _tool == 'Электротехника · конденсаторы · последовательное' || _tool == 'Электротехника · конденсаторы · параллельное';
  bool get _capacitorEnergy => _tool == 'Электротехника · энергия конденсатора';
  bool get _rc => _tool == 'Электротехника · постоянная времени RC';
  bool get _matrix => _tool.startsWith('Математика · матрица');
  bool get _complex => _tool.startsWith('Математика · комплексные числа');
  bool get _trigonometry => _tool.startsWith('Математика · тригонометрия');
  bool get _vectors => _tool.startsWith('Математика · векторы');
  bool get _logic => _tool == 'Логика · таблица истинности';
  bool get _arithmeticProgression => _tool.startsWith('Математика · арифметическая прогрессия');
  bool get _geometricProgression => _tool.startsWith('Математика · геометрическая прогрессия');
  bool get _logarithm => _tool == 'Математика · логарифм';
  bool get _exponential => _tool == 'Математика · степень';
  bool get _definiteIntegral => _tool == 'Математика · определённый интеграл';
  bool get _freeFall => _tool == 'Физика · вертикальное движение';
  bool get _circularMotion => _tool == 'Физика · движение по окружности';
  bool get _dataSize => _tool == 'Аппаратная часть · объём данных';
  bool get _chemMolar => _tool == 'Химия · молярная масса';
  bool get _chemAmount => _tool == 'Химия · количество вещества';
  bool get _chemFraction => _tool == 'Химия · массовая доля раствора';
  bool get _kinematics => _tool.startsWith('Физика · кинематика');
  bool get _newton => _tool.startsWith('Физика · второй закон');
  bool get _energy => _tool.startsWith('Физика · кинетическая энергия');
  bool get _momentum => _tool.startsWith('Физика · импульс');
  bool get _physics => _kinematics || _newton || _energy || _momentum;
  bool get _quadratic => _tool.startsWith('Математика · квадратное');
  bool get _system => _tool.startsWith('Математика · система');
  bool get _polynomial => _tool.startsWith('Математика · производная') || _tool.startsWith('Математика · интеграл');
  @override
  void dispose() {
    _a.dispose(); _b.dispose(); _c.dispose();
    _u.dispose(); _i.dispose(); _r.dispose(); _cidr.dispose(); _a2.dispose(); _b2.dispose(); _c2.dispose(); _poly.dispose();
    super.dispose();
  }

  double _number(TextEditingController controller, String label) {
    final value = double.tryParse(controller.text.trim().replaceAll(',', '.'));
    if (value == null || !value.isFinite) throw ArgumentError('Проверь значение «$label». Введи число.');
    return value;
  }

  List<double> _listNumbers(TextEditingController controller, String label) {
    final values = controller.text.split(',').map((part) => double.tryParse(part.trim().replaceAll(',', '.'))).toList();
    if (values.isEmpty || values.any((v) => v == null || !v.isFinite)) throw ArgumentError('Проверь список «$label». Используй числа через запятую.');
    return values.cast<double>();
  }

  void _calculate() {
    try {
      late final SubjectEngineResult result;
      if (_math) {
        result = LinearEquationEngine.solve(_number(_a, 'a'), _number(_b, 'b'), _number(_c, 'c'));
      } else if (_quadratic) {
        result = QuadraticEquationEngine.solve(_number(_a, 'a'), _number(_b, 'b'), _number(_c, 'c'));
      } else if (_system) {
        result = LinearSystem2x2Engine.solve(_number(_a, 'a₁'), _number(_b, 'b₁'), _number(_c, 'c₁'), _number(_a2, 'a₂'), _number(_b2, 'b₂'), _number(_c2, 'c₂'));
      } else if (_definiteIntegral) {
        final coefficients = _listNumbers(_poly, 'коэффициенты многочлена');
        result = DefinitePolynomialIntegralEngine.calculate(coefficients, lower: _number(_a, 'нижний предел'), upper: _number(_b, 'верхний предел'));
      } else if (_polynomial) {
        final coefficients = _poly.text.split(',').map((part) => double.tryParse(part.trim().replaceAll(',', '.'))).toList();
        if (coefficients.isEmpty || coefficients.any((v) => v == null || !v.isFinite)) throw ArgumentError('Введи коэффициенты через запятую, например 1, 2, 3.');
        final values = coefficients.cast<double>();
        result = _tool.startsWith('Математика · производная') ? PolynomialEngine.derivative(values) : PolynomialEngine.integral(values);
      } else if (_arithmeticProgression || _geometricProgression) {
        final operation = _tool.endsWith('сумма') ? 'sum' : 'term';
        final count = int.tryParse(_c.text.trim());
        if (count == null) throw ArgumentError('Количество членов n должно быть целым числом.');
        result = _arithmeticProgression
          ? ArithmeticProgressionEngine.calculate(first: _number(_a, 'первый член'), difference: _number(_b, 'разность'), count: count, operation: operation)
          : GeometricProgressionEngine.calculate(first: _number(_a, 'первый член'), ratio: _number(_b, 'знаменатель'), count: count, operation: operation);
      } else if (_logarithm) {
        result = LogarithmEngine.calculate(base: _number(_a, 'основание'), argument: _number(_b, 'аргумент'));
      } else if (_exponential) {
        result = ExponentialEngine.calculate(base: _number(_a, 'основание'), exponent: _number(_b, 'показатель'));
      } else if (_trigonometry) {
        final operation = _tool.endsWith('синус') ? 'sin' : _tool.endsWith('косинус') ? 'cos' : 'tan';
        result = TrigonometryEngine.calculate(angleDegrees: _number(_a, 'угол · градусы'), operation: operation);
      } else if (_vectors) {
        final operation = _tool.endsWith('длина') ? 'magnitude' : _tool.endsWith('сумма') ? 'add' : _tool.endsWith('разность') ? 'subtract' : 'dot';
        result = Vector2DEngine.calculate(_poly.text, operation: operation);
      } else if (_logic) {
        result = LogicTruthTableEngine.generate(_poly.text);
      } else if (_matrix) {
        result = Matrix2x2Engine.calculate(_poly.text, operation: _tool.endsWith('определитель') ? 'determinant' : 'inverse');
      } else if (_complex) {
        final operation = _tool.endsWith('сложение') ? 'add' : _tool.endsWith('вычитание') ? 'subtract' : _tool.endsWith('умножение') ? 'multiply' : 'divide';
        result = ComplexNumberEngine.calculate(real1: _number(_a, 'Re z₁'), imaginary1: _number(_b, 'Im z₁'), real2: _number(_c, 'Re z₂'), imaginary2: _number(_a2, 'Im z₂'), operation: operation);
      } else if (_cache) {
        result = CacheAddressEngine.calculate(address: int.parse(_a.text), addressBits: int.parse(_b.text), cacheSizeBytes: int.parse(_c.text) * 1024, lineSizeBytes: int.parse(_a2.text), associativity: int.parse(_b2.text));
      } else if (_capacitorNetwork) {
        final values = _listNumbers(_poly, 'Ёмкости').map((v) => v / 1e6).toList();
        result = CapacitorNetworkEngine.calculate(values, operation: _tool.endsWith('последовательное') ? 'series' : 'parallel');
      } else if (_capacitorEnergy) {
        result = CapacitorEnergyEngine.calculate(capacitanceFarads: _number(_a, 'C · мкФ') / 1e6, voltage: _number(_b, 'U · В'));
      } else if (_rc) {
        result = RcTimeConstantEngine.calculate(resistanceOhms: _number(_a, 'R · Ом'), capacitanceFarads: _number(_b, 'C · мкФ') / 1e6);
      } else if (_dataSize) {
        result = DataSizeEngine.calculate(bytes: _number(_a, 'байты'));
      } else if (_chemMolar) {
        result = ChemistryEngine.molarMass(_poly.text);
      } else if (_chemAmount) {
        result = ChemistryEngine.amountOfSubstance(mass: _number(_a, 'm · г'), molarMass: _number(_b, 'M · г/моль'));
      } else if (_chemFraction) {
        result = ChemistryEngine.massFraction(soluteMass: _number(_a, 'масса вещества · г'), solutionMass: _number(_b, 'масса раствора · г'));
      } else if (_freeFall) {
        result = FreeFallEngine.calculate(initialHeight: _number(_a, 'h₀'), initialVelocity: _number(_b, 'v₀'), time: _number(_c, 't'));
      } else if (_circularMotion) {
        result = CircularMotionEngine.calculate(speed: _number(_a, 'v'), radius: _number(_b, 'r'));
      } else if (_kinematics) {
        result = KinematicsEngine.calculate(initialVelocity: _number(_a, 'v₀'), acceleration: _number(_b, 'a'), time: _number(_c, 't'));
      } else if (_newton) {
        result = NewtonSecondLawEngine.calculate(mass: _number(_a, 'm'), acceleration: _number(_b, 'a'));
      } else if (_energy) {
        result = WorkEnergyEngine.calculate(mass: _number(_a, 'm'), velocity: _number(_b, 'v'));
      } else if (_momentum) {
        result = MomentumEngine.calculate(mass: _number(_a, 'm'), velocity: _number(_b, 'v'));
      } else if (_divider) {
        result = VoltageDividerEngine.calculate(inputVoltage: _number(_a, 'Uвх'), upperResistance: _number(_b, 'R₁'), lowerResistance: _number(_c, 'R₂'));
      } else if (_electricEnergy) {
        result = ElectricalEnergyEngine.calculate(powerWatts: _number(_a, 'P · Вт'), timeHours: _number(_b, 't · ч'));
      } else if (_numberBase) {
        result = NumberBaseEngine.convert(_poly.text, fromBase: int.parse(_a.text), toBase: int.parse(_b.text));
      } else if (_bandwidth) {
        result = MemoryBandwidthEngine.calculate(transferRateMt: _number(_a, 'MT/s'), channels: int.parse(_b.text), busWidthBits: int.parse(_c.text));
      } else if (_psu) {
        result = PowerSupplyEngine.calculate(cpuWatts: _number(_a, 'CPU · Вт'), gpuWatts: _number(_b, 'GPU · Вт'), otherWatts: _number(_c, 'Прочее · Вт'));
      } else if (_power) {
        result = ElectricalPowerEngine.calculate(voltage: _number(_a, 'U'), current: _number(_b, 'I'));
      } else if (_series || _parallel) {
        final values = _listNumbers(_poly, 'Сопротивления');
        result = _series ? ResistorNetworkEngine.series(values) : ResistorNetworkEngine.parallel(values);
      } else if (_kirchhoff) {
        final parts = _poly.text.split(';');
        if (parts.length != 2) throw ArgumentError('Введи токи через запятую в формате: входящие; выходящие.');
        List<double> parseSide(String part) {
          final parsed = part.split(',').map((v) => double.tryParse(v.trim())).toList();
          if (parsed.isEmpty || parsed.any((v) => v == null || !v.isFinite)) {
            throw ArgumentError('В каждой группе токи должны быть числами через запятую.');
          }
          return parsed.cast<double>();
        }
        result = KirchhoffCurrentEngine.calculate(entering: parseSide(parts[0]), leaving: parseSide(parts[1]));
      } else if (_ohm) {
        result = OhmsLawEngine.calculate(
          voltage: _u.text.trim().isEmpty ? null : _number(_u, 'U'),
          current: _i.text.trim().isEmpty ? null : _number(_i, 'I'),
          resistance: _r.text.trim().isEmpty ? null : _number(_r, 'R'),
        );
      } else {
        result = Ipv4SubnetEngine.calculate(_cidr.text);
      }
      setState(() { _result = result; _error = null; });
    } catch (error) {
      setState(() { _result = null; _error = error.toString().replaceFirst('Invalid argument(s): ', ''); });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Предметные инструменты')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(colors: [Color(0xFF29204F), Color(0xFF182A40)]),
              border: Border.all(color: const Color(0xFF49416F)),
            ),
            child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('РАСЧЁТЫ БЕЗ ИИ', style: TextStyle(color: StudiaApp.cyan, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
              SizedBox(height: 8),
              Text('Точный результат и понятный ход вычислений.', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              SizedBox(height: 5),
              Text('Инструменты работают локально. Никакие введённые значения не отправляются на сервер.', style: TextStyle(color: Colors.white70, fontSize: 12, height: 1.45)),
            ]),
          ),
          const SizedBox(height: 18),
          DropdownButtonFormField<String>(
            isExpanded: true,
            initialValue: _tool,
            decoration: const InputDecoration(labelText: 'Инструмент'),
            items: const [
              DropdownMenuItem(value: 'Математика · линейное уравнение', child: Text('Математика · линейное уравнение')),
              DropdownMenuItem(value: 'Математика · арифметическая прогрессия · член', child: Text('Математика · арифметическая прогрессия · n-й член')),
              DropdownMenuItem(value: 'Математика · арифметическая прогрессия · сумма', child: Text('Математика · арифметическая прогрессия · сумма')),
              DropdownMenuItem(value: 'Математика · геометрическая прогрессия · член', child: Text('Математика · геометрическая прогрессия · n-й член')),
              DropdownMenuItem(value: 'Математика · геометрическая прогрессия · сумма', child: Text('Математика · геометрическая прогрессия · сумма')),
              DropdownMenuItem(value: 'Математика · логарифм', child: Text('Математика · логарифм')),
              DropdownMenuItem(value: 'Математика · степень', child: Text('Математика · возведение в степень')),
              DropdownMenuItem(value: 'Математика · квадратное уравнение', child: Text('Математика · квадратное уравнение')),
              DropdownMenuItem(value: 'Математика · система уравнений', child: Text('Математика · система 2×2')),
              DropdownMenuItem(value: 'Математика · производная многочлена', child: Text('Математика · производная')),
              DropdownMenuItem(value: 'Математика · интеграл многочлена', child: Text('Математика · первообразная')),
              DropdownMenuItem(value: 'Математика · определённый интеграл', child: Text('Математика · определённый интеграл многочлена')),
              DropdownMenuItem(value: 'Математика · матрица · определитель', child: Text('Математика · определитель матрицы 2×2')),
              DropdownMenuItem(value: 'Математика · матрица · обратная', child: Text('Математика · обратная матрица 2×2')),
              DropdownMenuItem(value: 'Математика · комплексные числа · сложение', child: Text('Математика · комплексные числа · сложение')),
              DropdownMenuItem(value: 'Математика · комплексные числа · вычитание', child: Text('Математика · комплексные числа · вычитание')),
              DropdownMenuItem(value: 'Математика · комплексные числа · умножение', child: Text('Математика · комплексные числа · умножение')),
              DropdownMenuItem(value: 'Математика · комплексные числа · деление', child: Text('Математика · комплексные числа · деление')),
              DropdownMenuItem(value: 'Математика · тригонометрия · синус', child: Text('Математика · синус угла')),
              DropdownMenuItem(value: 'Математика · тригонометрия · косинус', child: Text('Математика · косинус угла')),
              DropdownMenuItem(value: 'Математика · тригонометрия · тангенс', child: Text('Математика · тангенс угла')),
              DropdownMenuItem(value: 'Математика · векторы · длина', child: Text('Математика · длина вектора')),
              DropdownMenuItem(value: 'Математика · векторы · сумма', child: Text('Математика · сумма векторов')),
              DropdownMenuItem(value: 'Математика · векторы · разность', child: Text('Математика · разность векторов')),
              DropdownMenuItem(value: 'Математика · векторы · скалярное произведение', child: Text('Математика · скалярное произведение')),
              DropdownMenuItem(value: 'Логика · таблица истинности', child: Text('Логика · таблица истинности')),
              DropdownMenuItem(value: 'Физика · кинематика', child: Text('Физика · равноускоренное движение')),
              DropdownMenuItem(value: 'Физика · вертикальное движение', child: Text('Физика · свободное падение и бросок вверх')),
              DropdownMenuItem(value: 'Физика · движение по окружности', child: Text('Физика · движение по окружности')),
              DropdownMenuItem(value: 'Физика · второй закон Ньютона', child: Text('Физика · второй закон Ньютона')),
              DropdownMenuItem(value: 'Физика · кинетическая энергия', child: Text('Физика · кинетическая энергия')),
              DropdownMenuItem(value: 'Физика · импульс', child: Text('Физика · импульс тела')),
              DropdownMenuItem(value: 'Электротехника · закон Ома', child: Text('Электротехника · закон Ома')),
              DropdownMenuItem(value: 'Электротехника · мощность', child: Text('Электротехника · мощность')),
              DropdownMenuItem(value: 'Электротехника · последовательное соединение', child: Text('Электротехника · последовательное соединение')),
              DropdownMenuItem(value: 'Электротехника · параллельное соединение', child: Text('Электротехника · параллельное соединение')),
              DropdownMenuItem(value: 'Электротехника · первый закон Кирхгофа', child: Text('Электротехника · первый закон Кирхгофа')),
              DropdownMenuItem(value: 'Электротехника · делитель напряжения', child: Text('Электротехника · делитель напряжения')),
              DropdownMenuItem(value: 'Электротехника · энергия', child: Text('Электротехника · электрическая энергия')),
              DropdownMenuItem(value: 'ИТ · системы счисления', child: Text('ИТ · перевод систем счисления')),
              DropdownMenuItem(value: 'Аппаратная часть · пропускная способность памяти', child: Text('Аппаратная часть · пропускная способность памяти')),
              DropdownMenuItem(value: 'Аппаратная часть · мощность БП', child: Text('Аппаратная часть · оценка мощности БП')),
              DropdownMenuItem(value: 'Аппаратная часть · объём данных', child: Text('Аппаратная часть · единицы объёма данных')),
              DropdownMenuItem(value: 'Аппаратная часть · разбор адреса кэша', child: Text('Архитектура · разбор адреса кэш-памяти')),
              DropdownMenuItem(value: 'Электротехника · конденсаторы · последовательное', child: Text('Электротехника · конденсаторы последовательно')),
              DropdownMenuItem(value: 'Электротехника · конденсаторы · параллельное', child: Text('Электротехника · конденсаторы параллельно')),
              DropdownMenuItem(value: 'Электротехника · энергия конденсатора', child: Text('Электротехника · энергия конденсатора')),
              DropdownMenuItem(value: 'Электротехника · постоянная времени RC', child: Text('Электротехника · постоянная времени RC')),
              DropdownMenuItem(value: 'Химия · молярная масса', child: Text('Химия · молярная масса вещества')),
              DropdownMenuItem(value: 'Химия · количество вещества', child: Text('Химия · количество вещества')),
              DropdownMenuItem(value: 'Химия · массовая доля раствора', child: Text('Химия · массовая доля раствора')),
              DropdownMenuItem(value: 'Сети · IPv4-подсеть', child: Text('Сети · IPv4-подсеть')),
            ],
            onChanged: (value) => setState(() { _tool = value ?? _tool; _result = null; _error = null; }),
          ),
          const SizedBox(height: 16),
          if (_definiteIntegral) ...[
            const Text('Коэффициенты многочлена и пределы интегрирования', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            Row(children: [Expanded(child: _field(_a, 'Нижний предел a')), const SizedBox(width: 8), Expanded(child: _field(_b, 'Верхний предел b'))]),
            const SizedBox(height: 8),
            _field(_poly, 'Коэффициенты: 1, 2, 3', numeric: false),
          ] else if (_freeFall) ...[
            const Text('Вертикальное движение: начальная высота, скорость и время', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            Row(children: [Expanded(child: _field(_a, 'h₀ · м')), const SizedBox(width: 8), Expanded(child: _field(_b, 'v₀ · м/с')), const SizedBox(width: 8), Expanded(child: _field(_c, 't · с'))]),
          ] else if (_circularMotion) ...[
            const Text('Скорость движения и радиус траектории', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            Row(children: [Expanded(child: _field(_a, 'v · м/с')), const SizedBox(width: 8), Expanded(child: _field(_b, 'r · м'))]),
          ] else if (_arithmeticProgression || _geometricProgression) ...[
            Text(_arithmeticProgression ? 'Арифметическая прогрессия: a₁, разность d и номер n' : 'Геометрическая прогрессия: b₁, знаменатель q и номер n', style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            Row(children: [Expanded(child: _field(_a, 'Первый член')), const SizedBox(width: 8), Expanded(child: _field(_b, _arithmeticProgression ? 'Разность d' : 'Знаменатель q')), const SizedBox(width: 8), Expanded(child: _field(_c, 'Количество n'))]),
          ] else if (_logarithm || _exponential) ...[
            Text(_logarithm ? 'Вычислить logₐ(b)' : 'Вычислить aˣ', style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            Row(children: [Expanded(child: _field(_a, 'Основание a')), const SizedBox(width: 8), Expanded(child: _field(_b, _logarithm ? 'Аргумент b' : 'Показатель x'))]),
          ] else if (_math) ...[
            const Text('Решаем уравнение ax + b = c', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(child: _field(_a, 'a')),
              const SizedBox(width: 8),
              Expanded(child: _field(_b, 'b')),
              const SizedBox(width: 8),
              Expanded(child: _field(_c, 'c')),
            ]),
          ] else if (_quadratic) ...[
            const Text('Решаем ax² + bx + c = 0', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            Row(children: [Expanded(child: _field(_a, 'a')), const SizedBox(width: 8), Expanded(child: _field(_b, 'b')), const SizedBox(width: 8), Expanded(child: _field(_c, 'c'))]),
          ] else if (_system) ...[
            const Text('Система: a₁x + b₁y = c₁; a₂x + b₂y = c₂', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            Row(children: [Expanded(child: _field(_a, 'a₁')), const SizedBox(width: 6), Expanded(child: _field(_b, 'b₁')), const SizedBox(width: 6), Expanded(child: _field(_c, 'c₁'))]),
            const SizedBox(height: 8),
            Row(children: [Expanded(child: _field(_a2, 'a₂')), const SizedBox(width: 6), Expanded(child: _field(_b2, 'b₂')), const SizedBox(width: 6), Expanded(child: _field(_c2, 'c₂'))]),
          ] else if (_polynomial) ...[
            const Text('Коэффициенты от свободного члена к старшей степени', style: TextStyle(color: Colors.white70, fontSize: 12)),
            const SizedBox(height: 10),
            _field(_poly, 'Например: 1, 2, 3', numeric: false),
          ] else if (_cache) ...[
            const Text('Параметры кэша и адрес в десятичном виде', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            Row(children: [Expanded(child: _field(_a, 'Адрес')), const SizedBox(width: 8), Expanded(child: _field(_b, 'Бит адреса'))]),
            const SizedBox(height: 8),
            Row(children: [Expanded(child: _field(_c, 'Кэш · КиБ')), const SizedBox(width: 8), Expanded(child: _field(_a2, 'Строка · байт')), const SizedBox(width: 8), Expanded(child: _field(_b2, 'Ways'))]),
          ] else if (_capacitorNetwork) ...[
            const Text('Ёмкости конденсаторов через запятую (мкФ)', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            _field(_poly, 'Например: 10, 20, 30', numeric: false),
          ] else if (_capacitorEnergy || _rc) ...[
            Text(_rc ? 'Сопротивление и ёмкость RC-цепи' : 'Ёмкость и напряжение на конденсаторе', style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            Row(children: [Expanded(child: _field(_a, _rc ? 'R · Ом' : 'C · мкФ')), const SizedBox(width: 8), Expanded(child: _field(_b, _rc ? 'C · мкФ' : 'U · В'))]),
          ] else if (_trigonometry) ...[
            const Text('Введи угол в градусах', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            _field(_a, 'Угол · °'),
          ] else if (_vectors) ...[
            Text(_tool.endsWith('длина') ? 'Один вектор: x, y' : 'Два вектора: x₁, y₁; x₂, y₂', style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            _field(_poly, _tool.endsWith('длина') ? 'Например: 3, 4' : 'Например: 1, 2; 3, 4', numeric: false),
          ] else if (_logic) ...[
            const Text('Логическое выражение: ! НЕ, & И, | ИЛИ, ^ XOR', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            _field(_poly, 'Например: (A & B) | !C', numeric: false),
          ] else if (_matrix) ...[
            const Text('Введи матрицу 2×2: две строки, элементы через запятую', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            _field(_poly, 'Например: 1, 2; 3, 4', numeric: false),
          ] else if (_complex) ...[
            const Text('Два комплексных числа z = a + bi', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            Row(children: [Expanded(child: _field(_a, 'Re z₁')), const SizedBox(width: 8), Expanded(child: _field(_b, 'Im z₁'))]),
            const SizedBox(height: 8),
            Row(children: [Expanded(child: _field(_c, 'Re z₂')), const SizedBox(width: 8), Expanded(child: _field(_a2, 'Im z₂'))]),
          ] else if (_dataSize) ...[
            const Text('Введи объём в байтах — получи значения в десятичных и двоичных единицах', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            _field(_a, 'Байт'),
          ] else if (_chemMolar) ...[
            const Text('Введи формулу вещества с индексами цифрами', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            const Text('Поддерживаются формулы и круглые скобки: H2SO4, Ca(OH)2, Al2(SO4)3.', style: TextStyle(color: Colors.white60, fontSize: 11)),
            const SizedBox(height: 10),
            _field(_poly, 'Химическая формула', numeric: false),
          ] else if (_chemAmount) ...[
            const Text('Найди количество вещества по массе и молярной массе', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            Row(children: [Expanded(child: _field(_a, 'm · г')), const SizedBox(width: 8), Expanded(child: _field(_b, 'M · г/моль'))]),
          ] else if (_chemFraction) ...[
            const Text('Массовая доля растворённого вещества', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            Row(children: [Expanded(child: _field(_a, 'Вещество · г')), const SizedBox(width: 8), Expanded(child: _field(_b, 'Раствор · г'))]),
          ] else if (_physics) ...[
            Text(_kinematics ? 'Начальная скорость, ускорение и время' : _newton ? 'Масса и ускорение' : _energy ? 'Масса и скорость' : 'Масса и скорость', style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(child: _field(_a, _kinematics ? 'v₀ · м/с' : 'm · кг')),
              const SizedBox(width: 8),
              Expanded(child: _field(_b, _kinematics || _newton ? 'a · м/с²' : 'v · м/с')),
              if (_kinematics) ...[const SizedBox(width: 8), Expanded(child: _field(_c, 't · с'))],
            ]),
          ] else if (_divider || _bandwidth || _psu) ...[
            Text(_divider ? 'Параметры делителя напряжения' : _bandwidth ? 'Скорость передачи, каналы и ширина шины' : 'Ориентировочная мощность компонентов ПК', style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(child: _field(_a, _divider ? 'Uвх · В' : _bandwidth ? 'MT/s' : 'CPU · Вт')),
              const SizedBox(width: 8),
              Expanded(child: _field(_b, _divider ? 'R₁ · Ом' : _bandwidth ? 'Каналы' : 'GPU · Вт')),
              const SizedBox(width: 8),
              Expanded(child: _field(_c, _divider ? 'R₂ · Ом' : _bandwidth ? 'Шина · бит' : 'Прочее · Вт')),
            ]),
          ] else if (_electricEnergy) ...[
            const Text('Мощность устройства и время работы', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            Row(children: [Expanded(child: _field(_a, 'P · Вт')), const SizedBox(width: 8), Expanded(child: _field(_b, 't · ч'))]),
          ] else if (_numberBase) ...[
            const Text('Целое число и основания систем счисления (2–36)', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            _field(_poly, 'Например: 11111111', numeric: false),
            const SizedBox(height: 8),
            Row(children: [Expanded(child: _field(_a, 'Из основания')), const SizedBox(width: 8), Expanded(child: _field(_b, 'В основание'))]),
          ] else if (_power) ...[
            const Text('Напряжение и сила тока', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            Row(children: [Expanded(child: _field(_a, 'U · В')), const SizedBox(width: 8), Expanded(child: _field(_b, 'I · А'))]),
          ] else if (_series || _parallel) ...[
            const Text('Сопротивления элементов через запятую', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            _field(_poly, 'Например: 10, 20, 30', numeric: false),
          ] else if (_kirchhoff) ...[
            const Text('Введи входящие токи; выходящие токи через точку с запятой', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            _field(_poly, 'Например: 2, 1; 1, 2', numeric: false),
          ] else if (_ohm) ...[
            const Text('Заполни ровно две известные величины. Третья будет рассчитана.', style: TextStyle(color: Colors.white70, fontSize: 12)),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(child: _field(_u, 'U · В', allowEmpty: true)),
              const SizedBox(width: 8),
              Expanded(child: _field(_i, 'I · А', allowEmpty: true)),
              const SizedBox(width: 8),
              Expanded(child: _field(_r, 'R · Ом', allowEmpty: true)),
            ]),
          ] else ...[
            const Text('Введи IPv4-адрес с префиксом CIDR.', style: TextStyle(color: Colors.white70, fontSize: 12)),
            const SizedBox(height: 10),
            _field(_cidr, 'Например, 192.168.1.10/24', numeric: false),
          ],
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _calculate,
            icon: const Icon(Icons.calculate_rounded),
            label: const Text('Вычислить'),
          ),
          if (_error != null) ...[
            const SizedBox(height: 14),
            _message(_error!, Colors.redAccent),
          ],
          if (_result != null) ...[
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(17),
              decoration: BoxDecoration(color: const Color(0xFF14192A), borderRadius: BorderRadius.circular(18), border: Border.all(color: StudiaApp.cyan.withValues(alpha: .3))),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(_result!.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                const SizedBox(height: 12),
                const Text('ХОД РЕШЕНИЯ', style: TextStyle(color: StudiaApp.cyan, fontSize: 9, letterSpacing: 1.3, fontWeight: FontWeight.w900)),
                const SizedBox(height: 8),
                ..._result!.steps.asMap().entries.map((entry) => Padding(
                  padding: const EdgeInsets.only(bottom: 9),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('${entry.key + 1}. ', style: const TextStyle(color: StudiaApp.cyan, fontWeight: FontWeight.w800)),
                    Expanded(child: SelectableText(entry.value, style: const TextStyle(color: Color(0xCCFFFFFF), fontSize: 12, height: 1.45))),
                  ]),
                )),
                const Divider(height: 22),
                const Text('ОТВЕТ', style: TextStyle(color: StudiaApp.cyan, fontSize: 9, letterSpacing: 1.3, fontWeight: FontWeight.w900)),
                const SizedBox(height: 7),
                SelectableText(_result!.answer, style: const TextStyle(fontSize: 14, height: 1.6, fontWeight: FontWeight.w700)),
                for (final note in _result!.notes) Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(note, style: const TextStyle(color: Colors.white54, fontSize: 11, height: 1.4)),
                ),
              ]),
            ),
          ],
        ],
      ),
    );
  }

  Widget _field(TextEditingController controller, String label, {bool allowEmpty = false, bool numeric = true}) => TextField(
    controller: controller,
    keyboardType: numeric ? const TextInputType.numberWithOptions(decimal: true, signed: true) : TextInputType.text,
    decoration: InputDecoration(labelText: label, hintText: allowEmpty ? 'Неизвестно' : null),
  );

  Widget _message(String value, Color color) => Container(
    padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(color: color.withValues(alpha: .10), borderRadius: BorderRadius.circular(12), border: Border.all(color: color.withValues(alpha: .3))),
    child: Text(value, style: TextStyle(color: color, fontSize: 12)),
  );
}
