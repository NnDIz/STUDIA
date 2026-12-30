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
}
