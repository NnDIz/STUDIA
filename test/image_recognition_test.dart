import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:studia/services/ai_solver_service.dart';

class JsonTestClient extends http.BaseClient {
  final int statusCode;
  final String responseBody;
  http.Request? captured;

  JsonTestClient(this.responseBody, {this.statusCode = 200});

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    captured = request as http.Request;
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(responseBody)),
      statusCode,
      headers: {'content-type': 'application/json'},
    );
  }
}

void main() {
  test('sends an image to the recognition endpoint and returns extracted text', () async {
    final client = JsonTestClient('{"text":"Решить уравнение 2x + 5 = 13"}');
    final service = AiSolverService(client: client, baseUrlOverride: 'https://gateway.example/');

    final result = await service.recognizeImage(
      bytes: [1, 2, 3, 4],
      mimeType: 'image/png',
    );

    expect(result, 'Решить уравнение 2x + 5 = 13');
    expect(client.captured!.url.toString(), 'https://gateway.example/v1/recognize-image');
    expect(client.captured!.headers['content-type'], 'application/json');
    expect(client.captured!.body, contains('"mimeType":"image/png"'));
    expect(client.captured!.body, contains('"image":"AQIDBA=="'));
    service.dispose();
  });

  test('surfaces a readable recognition gateway error', () async {
    final client = JsonTestClient(
      '{"error":"RATE_LIMITED","message":"Подожди минуту."}',
      statusCode: 429,
    );
    final service = AiSolverService(client: client, baseUrlOverride: 'https://gateway.example');

    await expectLater(
      service.recognizeImage(bytes: [1], mimeType: 'image/jpeg'),
      throwsA(isA<AiSolverException>().having((error) => error.message, 'message', 'Подожди минуту.')),
    );
    service.dispose();
  });
}
