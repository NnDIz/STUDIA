import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:studia/widgets/solution_content.dart';

void main() {
  testWidgets('renders inline and display LaTeX formulas', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: SolutionContent(
          content: r'Формула закона Ома: $I = \\frac{U}{R}$.' + '\n\n' + r'$P = U \\cdot I$',
        ),
      ),
    ));
    await tester.pumpAndSettle();

    expect(find.byType(Math), findsNWidgets(2));
    expect(find.textContaining('Формула закона Ома:'), findsOneWidget);
  });

  testWidgets('keeps ordinary answer text visible without formulas', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: SolutionContent(content: 'Шаг 1. Подставляем данные.\nОтвет: 42.')),
    ));
    expect(find.text('Шаг 1. Подставляем данные.'), findsOneWidget);
    expect(find.text('Ответ: 42.'), findsOneWidget);
  });
}
