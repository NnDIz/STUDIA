import 'package:flutter_test/flutter_test.dart';
import 'package:studia/engines/subject_engines.dart';

void main() {
  group('LinearEquationEngine', () {
    test('solves a normal equation and shows a check', () {
      final result = LinearEquationEngine.solve(2, 5, 13);
      expect(result.answer, 'x = 4');
      expect(result.steps.last, contains('13'));
    });
    test('handles infinitely many solutions', () {
      expect(LinearEquationEngine.solve(0, 3, 3).answer, contains('Бесконечно'));
    });
    test('handles no solution', () {
      expect(LinearEquationEngine.solve(0, 3, 4).answer, 'Решений нет.');
    });
  });

  group('OhmsLawEngine', () {
    test('calculates voltage', () {
      expect(OhmsLawEngine.calculate(current: 2, resistance: 5).answer, contains('U = 10 В'));
    });
    test('calculates resistance', () {
      expect(OhmsLawEngine.calculate(voltage: 12, current: 2).answer, contains('R = 6 Ом'));
    });
    test('rejects ambiguous or invalid input', () {
      expect(() => OhmsLawEngine.calculate(voltage: 12), throwsArgumentError);
      expect(() => OhmsLawEngine.calculate(voltage: 12, current: 0), throwsArgumentError);
      expect(() => OhmsLawEngine.calculate(voltage: 0, resistance: 0), throwsArgumentError);
    });
  });

  group('Ipv4SubnetEngine', () {
    test('calculates a /24 network', () {
      final result = Ipv4SubnetEngine.calculate('192.168.1.10/24');
      expect(result.answer, contains('Сеть: 192.168.1.0/24'));
      expect(result.answer, contains('Broadcast: 192.168.1.255'));
      expect(result.answer, contains('192.168.1.1 – 192.168.1.254'));
      expect(result.answer, contains('Адресов узлов: 254'));
    });
    test('supports /31 and /32', () {
      expect(Ipv4SubnetEngine.calculate('10.0.0.0/31').answer, contains('Адресов узлов: 2'));
      expect(Ipv4SubnetEngine.calculate('10.0.0.1/32').answer, contains('Адресов узлов: 1'));
    });
    test('rejects malformed addresses', () {
      expect(() => Ipv4SubnetEngine.calculate('300.1.1.1/24'), throwsArgumentError);
      expect(() => Ipv4SubnetEngine.calculate('192.168.1.1/33'), throwsArgumentError);
    });
  });
  group('Advanced mathematics engines', () {
    test('solves quadratic equation with two roots', () {
      expect(QuadraticEquationEngine.solve(1, -3, 2).answer, 'x₁ = 1; x₂ = 2');
    });
    test('handles repeated and non-real roots', () {
      expect(QuadraticEquationEngine.solve(1, 2, 1).answer, 'x = -1');
      expect(QuadraticEquationEngine.solve(1, 0, 1).answer, 'Действительных корней нет.');
    });
    test('solves a 2x2 system using Cramer rule', () {
      expect(LinearSystem2x2Engine.solve(2, 1, 5, 1, -1, 1).answer, 'x = 2; y = 1');
    });
    test('detects an inconsistent system', () {
      expect(LinearSystem2x2Engine.solve(1, 1, 2, 2, 2, 5).answer, contains('решений нет'));
    });
    test('calculates polynomial derivative', () {
      expect(PolynomialEngine.derivative([1, 2, 3]).answer, 'f′(x) = 6x + 2');
    });
    test('calculates polynomial antiderivative', () {
      expect(PolynomialEngine.integral([2, 2]).answer, 'F(x) = 1x^2 + 2x + C');
    });
  });


  group('Calculus and extended physics engines', () {
    test('calculates definite polynomial integral with Newton-Leibniz', () {
      final result = DefinitePolynomialIntegralEngine.calculate([0, 0, 1], lower: 0, upper: 3);
      expect(result.answer, '∫[0; 3] f(x)dx = 9');
      expect(result.steps[1], contains('Ньютона — Лейбница'));
    });
    test('supports reversed integration bounds', () {
      expect(DefinitePolynomialIntegralEngine.calculate([0, 1], lower: 3, upper: 1).answer, '∫[3; 1] f(x)dx = -4');
    });
    test('rejects invalid integration bounds and coefficients', () {
      expect(() => DefinitePolynomialIntegralEngine.calculate([double.nan], lower: 0, upper: 1), throwsArgumentError);
    });
    test('calculates vertical motion', () {
      final result = FreeFallEngine.calculate(initialHeight: 20, initialVelocity: 0, time: 1);
      expect(result.answer, 'h = 15.095 м; v = -9.81 м/с');
    });
    test('calculates circular motion', () {
      final result = CircularMotionEngine.calculate(speed: 10, radius: 5);
      expect(result.answer, contains('aц = 20 м/с²; ω = 2 рад/с'));
    });
    test('rejects negative radius and negative time', () {
      expect(() => CircularMotionEngine.calculate(speed: 2, radius: 0), throwsArgumentError);
      expect(() => FreeFallEngine.calculate(initialHeight: 2, initialVelocity: 0, time: -1), throwsArgumentError);
    });
  });

  group('Physics engines', () {
    test('calculates uniformly accelerated motion', () {
      final result = KinematicsEngine.calculate(initialVelocity: 2, acceleration: 3, time: 4);
      expect(result.answer, 'Скорость: 14 м/с; перемещение: 32 м.');
    });
    test('calculates Newton force', () {
      expect(NewtonSecondLawEngine.calculate(mass: 5, acceleration: 2).answer, 'F = 10 Н');
    });
    test('calculates kinetic energy', () {
      expect(WorkEnergyEngine.calculate(mass: 2, velocity: 3).answer, 'Eₖ = 9 Дж');
    });
    test('calculates signed momentum', () {
      expect(MomentumEngine.calculate(mass: 2, velocity: -3).answer, 'p = -6 кг·м/с');
    });
    test('rejects negative mass and negative time', () {
      expect(() => NewtonSecondLawEngine.calculate(mass: -1, acceleration: 2), throwsArgumentError);
      expect(() => KinematicsEngine.calculate(initialVelocity: 0, acceleration: 1, time: -1), throwsArgumentError);
    });
  });


  group('Electrical engineering engines', () {
    test('calculates electrical power', () {
      expect(ElectricalPowerEngine.calculate(voltage: 12, current: 2).answer, 'P = 24 Вт');
    });
    test('calculates series resistance', () {
      expect(ResistorNetworkEngine.series([10, 20, 30]).answer, 'Rобщ = 60 Ом');
    });
    test('calculates parallel resistance', () {
      expect(ResistorNetworkEngine.parallel([10, 10]).answer, 'Rобщ = 5 Ом');
    });
    test('checks Kirchhoff current balance', () {
      expect(KirchhoffCurrentEngine.calculate(entering: [2, 1], leaving: [1, 2]).answer, 'Баланс соблюдён: токи равны.');
    });
    test('reports unbalanced currents', () {
      expect(KirchhoffCurrentEngine.calculate(entering: [3], leaving: [2]).answer, contains('не соблюдён'));
    });
    test('rejects invalid resistor values', () {
      expect(() => ResistorNetworkEngine.series([10, 0]), throwsArgumentError);
      expect(() => ResistorNetworkEngine.parallel([10]), throwsArgumentError);
    });
  });


  group('Chemistry engines', () {
    test('calculates molar mass from a chemical formula', () {
      expect(ChemistryEngine.molarMass('H2SO4').answer, 'M(H2SO4) = 98.072 г/моль');
    });
    test('supports nested formula groups', () {
      expect(ChemistryEngine.molarMass('Al2(SO4)3').answer, 'M(Al2(SO4)3) = 342.132 г/моль');
      expect(ChemistryEngine.molarMass('Ca(OH)2').answer, 'M(Ca(OH)2) = 74.092 г/моль');
      expect(ChemistryEngine.molarMass('Ca(OH)').answer, 'M(Ca(OH)) = 57.085 г/моль');
    });
    test('rejects malformed and unsupported formulas', () {
      expect(() => ChemistryEngine.molarMass('Ca(OH2'), throwsArgumentError);
      expect(() => ChemistryEngine.molarMass('Xx2'), throwsArgumentError);
    });
    test('calculates amount of substance', () {
      expect(ChemistryEngine.amountOfSubstance(mass: 18, molarMass: 18).answer, 'n = 1 моль');
    });
    test('calculates solution mass fraction', () {
      expect(ChemistryEngine.massFraction(soluteMass: 10, solutionMass: 200).answer, 'ω = 5 %');
    });
    test('rejects impossible solution composition', () {
      expect(() => ChemistryEngine.massFraction(soluteMass: 201, solutionMass: 200), throwsArgumentError);
      expect(() => ChemistryEngine.amountOfSubstance(mass: 2, molarMass: 0), throwsArgumentError);
    });
  });

  group('IT and hardware calculation engines', () {
    test('converts binary to hexadecimal', () => expect(NumberBaseEngine.convert('11111111', fromBase: 2, toBase: 16).answer, contains('FF')));
    test('rejects digits outside the selected base', () => expect(() => NumberBaseEngine.convert('102', fromBase: 2, toBase: 10), throwsArgumentError));
    test('calculates dual-channel DDR4-3200 bandwidth', () => expect(MemoryBandwidthEngine.calculate(transferRateMt: 3200, channels: 2, busWidthBits: 64).answer, contains('51.2 ГБ/с')));
    test('estimates PSU capacity with headroom', () => expect(PowerSupplyEngine.calculate(cpuWatts: 125, gpuWatts: 250, otherWatts: 75).answer, contains('585 Вт')));
  });
  group('Additional electrical engineering engines', () {
    test('calculates voltage divider', () => expect(VoltageDividerEngine.calculate(inputVoltage: 12, upperResistance: 1000, lowerResistance: 1000).answer, contains('Uвых = 6 В')));
    test('calculates energy in kWh', () => expect(ElectricalEnergyEngine.calculate(powerWatts: 100, timeHours: 10).answer, contains('1 кВт·ч')));
    test('rejects invalid values', () {
      expect(() => VoltageDividerEngine.calculate(inputVoltage: 12, upperResistance: 0, lowerResistance: 100), throwsArgumentError);
      expect(() => ElectricalEnergyEngine.calculate(powerWatts: -1, timeHours: 2), throwsArgumentError);
    });
  });
  group('Linear algebra engines', () {
    test('calculates a 2x2 determinant', () {
      expect(Matrix2x2Engine.calculate('1, 2; 3, 4', operation: 'determinant').answer, 'det(A) = -2');
    });
    test('calculates inverse matrix', () {
      expect(Matrix2x2Engine.calculate('1, 2; 3, 4', operation: 'inverse').answer, contains('A⁻¹ = [[-2, 1], [1.5, -0.5]]'));
    });
    test('rejects singular inverse and malformed matrix', () {
      expect(() => Matrix2x2Engine.calculate('1, 2; 2, 4', operation: 'inverse'), throwsArgumentError);
      expect(() => Matrix2x2Engine.calculate('1, 2, 3', operation: 'determinant'), throwsArgumentError);
    });
  });
  group('Complex number engine', () {
    test('adds complex numbers', () {
      expect(ComplexNumberEngine.calculate(real1: 2, imaginary1: 3, real2: 4, imaginary2: -1, operation: 'add').answer, 'z = 6 + 2i');
    });
    test('multiplies complex numbers', () {
      expect(ComplexNumberEngine.calculate(real1: 1, imaginary1: 2, real2: 3, imaginary2: 4, operation: 'multiply').answer, 'z = -5 + 10i');
    });
    test('rejects division by zero complex number', () {
      expect(() => ComplexNumberEngine.calculate(real1: 1, imaginary1: 2, real2: 0, imaginary2: 0, operation: 'divide'), throwsArgumentError);
    });
  });
  group('Data size engine', () {
    test('converts bytes to decimal and binary units', () {
      final result = DataSizeEngine.calculate(bytes: 1073741824);
      expect(result.answer, contains('1.0737418 GB'));
      expect(result.answer, contains('1 GiB'));
    });
    test('rejects negative data size', () {
      expect(() => DataSizeEngine.calculate(bytes: -1), throwsArgumentError);
    });
  });

  group('Progression and logarithm engines', () {
    test('calculates arithmetic progression term and sum', () {
      expect(ArithmeticProgressionEngine.calculate(first: 2, difference: 3, count: 5, operation: 'term').answer, 'aₙ = 14');
      expect(ArithmeticProgressionEngine.calculate(first: 2, difference: 3, count: 5, operation: 'sum').answer, 'Sₙ = 40');
    });
    test('calculates geometric progression including ratio one', () {
      expect(GeometricProgressionEngine.calculate(first: 3, ratio: 2, count: 4, operation: 'term').answer, 'bₙ = 24');
      expect(GeometricProgressionEngine.calculate(first: 3, ratio: 1, count: 4, operation: 'sum').answer, 'Sₙ = 12');
    });
    test('calculates logarithms and powers', () {
      expect(LogarithmEngine.calculate(base: 2, argument: 8).answer, 'logₐ(b) = 3');
      expect(ExponentialEngine.calculate(base: 2, exponent: 5).answer, '2.0^5.0 = 32');
      expect(ExponentialEngine.calculate(base: -2, exponent: 3).answer, '-2.0^3.0 = -8');
    });
    test('rejects invalid logarithm and progression inputs', () {
      expect(() => LogarithmEngine.calculate(base: 1, argument: 8), throwsArgumentError);
      expect(() => LogarithmEngine.calculate(base: 2, argument: 0), throwsArgumentError);
      expect(() => ArithmeticProgressionEngine.calculate(first: 1, difference: 2, count: 0, operation: 'sum'), throwsArgumentError);
    });
  });

  group('Trigonometry engine', () {
    test('calculates sine and cosine in degrees', () {
      expect(TrigonometryEngine.calculate(angleDegrees: 30, operation: 'sin').answer, contains('0.5'));
      expect(TrigonometryEngine.calculate(angleDegrees: 60, operation: 'cos').answer, contains('0.5'));
    });
    test('rejects tangent at 90 degrees', () {
      expect(() => TrigonometryEngine.calculate(angleDegrees: 90, operation: 'tan'), throwsArgumentError);
    });
  });
  group('Vector engine', () {
    test('calculates vector magnitude', () {
      expect(Vector2DEngine.calculate('3, 4', operation: 'magnitude').answer, '|a| = 5');
    });
    test('calculates vector sum and dot product', () {
      expect(Vector2DEngine.calculate('1, 2; 3, 4', operation: 'add').answer, 'a + b = (4; 6)');
      expect(Vector2DEngine.calculate('1, 2; 3, 4', operation: 'dot').answer, 'a · b = 11');
    });
    test('rejects malformed vectors', () {
      expect(() => Vector2DEngine.calculate('1, 2; 3', operation: 'add'), throwsArgumentError);
    });
  });
  group('Logic truth table engine', () {
    test('generates a table for conjunction', () {
      final result = LogicTruthTableEngine.generate('A & B');
      expect(result.answer, contains('0 | 0 | 0'));
      expect(result.answer, contains('1 | 1 | 1'));
    });
    test('supports negation and parentheses', () {
      expect(LogicTruthTableEngine.generate('!(A & B)').answer, contains('1 | 1 | 0'));
    });
    test('rejects unsupported variable count and malformed expression', () {
      expect(() => LogicTruthTableEngine.generate('A & B & C & D & E'), throwsArgumentError);
      expect(() => LogicTruthTableEngine.generate('(A & B'), throwsArgumentError);
    });
  });
}
