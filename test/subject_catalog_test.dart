import 'package:flutter_test/flutter_test.dart';
import 'package:studia/data/subject_catalog.dart';

void main() {
  test('college curriculum subjects are present in the catalogue', () {
    final names = SubjectCatalog.groups
        .expand((group) => group['subjects'] as List)
        .map((subject) => (subject as Map)['name'] as String)
        .toSet();

    expect(names, containsAll([
      'Элементы высшей математики',
      'Основы электротехники',
      'Информационные технологии',
      'Архитектура аппаратных средств',
      'Операционные системы и среды',
      'Инженерная компьютерная графика',
      'Иностранный язык в профессиональной деятельности',
      'Физическая культура',
    ]));
  });

  test('every catalogue subject has topics and task types', () {
    for (final group in SubjectCatalog.groups) {
      for (final rawSubject in group['subjects'] as List) {
        final subject = rawSubject as Map;
        expect((subject['name'] as String).trim(), isNotEmpty);
        expect((subject['topics'] as String).trim(), isNotEmpty);
        expect(subject['tasks'], isA<List<String>>());
        expect((subject['tasks'] as List<String>), isNotEmpty);
      }
    }
  });
}
