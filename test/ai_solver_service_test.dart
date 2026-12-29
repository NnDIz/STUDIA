import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:studia/services/ai_solver_service.dart';

void main() {
  test('streams text deltas from the gateway SSE response', () async {
    late http.Request captured;
    final client = MockClient((request) async {
      captured = request;
      const body = 'event: delta\ndata: {"type":"delta","text":"Привет"}\n\n'
          'event: delta\ndata: {"type":"delta","text":" STUDIA"}\n\n'
          'event: done\ndata: {"type":"done"}\n\n';
      return http.StreamedResponse(
        Stream.value(utf8.encode(body)),
        200,
        headers: {'content-type': 'text/event-stream'},
      );
    });
    final service = AiSolverService(
      client: client,
      baseUrlOverride: 'https://gateway.example/',
    );

    final chunks = await service.solve(
      question: 'Объясни закон Ома',
      subject: 'Физика',
      mode: 'Пошаговое решение',
    ).toList();

    expect(chunks.join(), 'Привет STUDIA');
    expect(captured.url.toString(), 'https://gateway.example/v1/solve');
    expect(captured.body, contains('Объясни закон Ома'));
    service.dispose();
  });

  test('fails clearly when no gateway endpoint is configured', () async {
    final service = AiSolverService(baseUrlOverride: '');
    expect(service.isConfigured, isFalse);
    await expectLater(
      service.solve(question: 'x', subject: 'x', mode: 'x').toList(),
      throwsA(isA<StateError>()),
    );
    service.dispose();
  });
}
