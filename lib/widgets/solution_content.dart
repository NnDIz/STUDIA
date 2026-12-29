import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';

/// Renders plain answer text together with inline ($...$) and display ($$...$$)
/// LaTeX formulas. Plain text stays selectable; malformed formulas fall back
/// to their original source instead of hiding part of the answer.
class SolutionContent extends StatelessWidget {
  const SolutionContent({super.key, required this.content});

  final String content;

  static final _displayFormula = RegExp(r'\$\$([\s\S]+?)\$\$');
  static final _inlineFormula = RegExp(r'\$([^$\n]+)\$');

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    var cursor = 0;
    for (final match in _displayFormula.allMatches(content)) {
      final before = content.substring(cursor, match.start);
      children.addAll(_plainBlocks(before));
      final latex = (match.group(1) ?? '').trim();
      if (latex.isNotEmpty) {
        children.add(
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 9),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Math.tex(
                latex,
                mathStyle: MathStyle.display,
                textStyle: const TextStyle(fontSize: 18, color: Colors.white),
                onErrorFallback: (error) => SelectableText(latex),
              ),
            ),
          ),
        );
      }
      cursor = match.end;
    }
    children.addAll(_plainBlocks(content.substring(cursor)));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    );
  }

  List<Widget> _plainBlocks(String value) {
    if (value.isEmpty) return const [];
    return value.split('\n').where((line) => line.trim().isNotEmpty).map((line) {
      final parts = <Widget>[];
      var cursor = 0;
      for (final match in _inlineFormula.allMatches(line)) {
        final before = line.substring(cursor, match.start);
        if (before.isNotEmpty) {
          parts.add(SelectableText(before, style: const TextStyle(color: Colors.white70, fontSize: 13, height: 1.55)));
        }
        final latex = (match.group(1) ?? '').trim();
        if (latex.isNotEmpty) {
          parts.add(
            Math.tex(
              latex,
              mathStyle: MathStyle.text,
              textStyle: const TextStyle(fontSize: 14, color: Colors.white70),
              onErrorFallback: (error) => SelectableText('\$$latex\$', style: const TextStyle(color: Colors.white70)),
            ),
          );
        }
        cursor = match.end;
      }
      final tail = line.substring(cursor);
      if (tail.isNotEmpty) {
        parts.add(SelectableText(tail, style: const TextStyle(color: Colors.white70, fontSize: 13, height: 1.55)));
      }
      if (parts.isEmpty) {
        parts.add(SelectableText(line, style: const TextStyle(color: Colors.white70, fontSize: 13, height: 1.55)));
      }
      return Padding(
        padding: const EdgeInsets.only(bottom: 5),
        child: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 2,
          runSpacing: 3,
          children: parts,
        ),
      );
    }).toList();
  }
}
