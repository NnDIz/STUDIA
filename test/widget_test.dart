import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studia/studia_app.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('renders the redesigned STUDIA workspace and subjects', (tester) async {
    await tester.view.setPhysicalSize(const Size(1200, 900));
    await tester.view.setDevicePixelRatio(1);
    await tester.pumpWidget(const StudiaApp());
    await tester.pumpAndSettle();

    expect(find.text('STUDIA'), findsOneWidget);
    expect(find.text('ТВОЙ УЧЕБНЫЙ ЦЕНТР'), findsOneWidget);

    await tester.tap(find.text('Предметы').first);
    await tester.pumpAndSettle();
    expect(find.text('Математика'), findsOneWidget);

    await tester.view.resetPhysicalSize();
    await tester.view.resetDevicePixelRatio();
  });

  testWidgets('solver clearly reports that AI integration is not connected', (tester) async {
    await tester.pumpWidget(const StudiaApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Решатель').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('Подключение ИИ и распознавания фото ещё в разработке.'), findsOneWidget);
  });

  testWidgets('creates and persists a planner task', (tester) async {
    await tester.pumpWidget(const StudiaApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Планировщик').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Добавить'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).last, 'Подготовить конспект');
    await tester.tap(find.text('Сохранить'));
    await tester.pumpAndSettle();

    expect(find.text('Подготовить конспект'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('studia.tasks.v2'), contains('Подготовить конспект'));
  });
}
