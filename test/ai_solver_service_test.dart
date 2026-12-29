import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:studia/services/ai_solver_service.dart';

class SseTestClient extends http.BaseClient {
  final String payload;
  http.Request? captured;

  SseTestClient(this.payload);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    captured = request as http.Request;
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(payload)),
      200,
      headers: {'content-type': 'text/event-stream'},
    );
  }
}

void main() {
  test('streams text deltas from the gateway SSE response', () async {
    final client = SseTestClient(
      'event: delta\ndata: {"type":"delta","text":"Привет"}\n\n'
      'event: delta\ndata: {"type":"delta","text":" STUDIA"}\n\n'
      'event: done\ndata: {"type":"done"}\n\n',
    );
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
    expect(client.captured!.url.toString(), 'https://gateway.example/v1/solve');
    expect(client.captured!.body, contains('Объясни закон Ома'));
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
