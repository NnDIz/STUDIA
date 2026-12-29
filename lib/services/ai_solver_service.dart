import 'dart:convert';

import 'package:http/http.dart' as http;

class AiSolverService {
  static const String _defaultBaseUrl = String.fromEnvironment('STUDIA_API_BASE_URL');
  final http.Client _client;
  final String _baseUrl;

  AiSolverService({http.Client? client, String? baseUrlOverride})
      : _client = client ?? http.Client(),
        _baseUrl = baseUrlOverride ?? _defaultBaseUrl;

  bool get isConfigured => _baseUrl.trim().isNotEmpty;

  Stream<String> solve({
    required String question,
    required String subject,
    required String mode,
  }) async* {
    if (!isConfigured) throw StateError('AI_ENDPOINT_NOT_CONFIGURED');

    final root = _baseUrl.replaceFirst(RegExp(r'/+$'), '');
    final endpoint = Uri.parse(root + '/v1/solve');
    final request = http.Request('POST', endpoint)
      ..headers['content-type'] = 'application/json'
      ..headers['accept'] = 'text/event-stream'
      ..body = jsonEncode({
        'question': question,
        'subject': subject,
        'mode': mode,
      });

    final response = await _client.send(request).timeout(const Duration(seconds: 30));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final raw = await response.stream.bytesToString();
      var message = 'AI gateway returned HTTP ' + response.statusCode.toString() + '.';
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map && decoded['message'] is String) {
          message = decoded['message'] as String;
        } else if (decoded is Map && decoded['error'] is String) {
          message = decoded['error'] as String;
        }
      } catch (_) {
        if (raw.trim().isNotEmpty) message = raw.trim();
      }
      throw AiSolverException(message, response.statusCode);
    }

    var data = StringBuffer();
    await for (final line in response.stream
        .transform(utf8.decoder)
        .transform(const LineSplitter())) {
      if (line.isEmpty) {
        final payload = data.toString().trim();
        data = StringBuffer();
        if (payload.isEmpty || payload == '[DONE]') continue;
        final decoded = jsonDecode(payload);
        if (decoded is Map) {
          if (decoded['type'] == 'error') {
            throw AiSolverException(
              decoded['message']?.toString() ?? 'Поток ответа завершился ошибкой.',
              null,
            );
          }
          if (decoded['type'] == 'delta' && decoded['text'] is String) {
            yield decoded['text'] as String;
          }
        }
        continue;
      }
      if (line.startsWith('data:')) {
        if (data.length > 0) data.write('\n');
        data.write(line.substring(5).trimLeft());
      }
    }

    final trailing = data.toString().trim();
    if (trailing.isNotEmpty && trailing != '[DONE]') {
      final decoded = jsonDecode(trailing);
      if (decoded is Map && decoded['type'] == 'delta' && decoded['text'] is String) {
        yield decoded['text'] as String;
      } else if (decoded is Map && decoded['type'] == 'error') {
        throw AiSolverException(
          decoded['message']?.toString() ?? 'Ошибка потока ответа.',
          null,
        );
      }
    }
  }

  Future<String> recognizeImage({required List<int> bytes, required String mimeType}) async {
    if (!isConfigured) throw StateError('AI_ENDPOINT_NOT_CONFIGURED');
    final root = _baseUrl.replaceFirst(RegExp(r'/+
}

class AiSolverException implements Exception {
  final String message;
  final int? statusCode;

  const AiSolverException(this.message, this.statusCode);

  @override
  String toString() => message;
}
), '');
    final response = await _client.post(
      Uri.parse(root + '/v1/recognize-image'),
      headers: {'content-type': 'application/json', 'accept': 'application/json'},
      body: jsonEncode({
        'image': base64Encode(bytes),
        'mimeType': mimeType,
      }),
    ).timeout(const Duration(seconds: 90));
    final dynamic decoded;
    try { decoded = jsonDecode(response.body); }
    catch (_) { throw AiSolverException('Сервер распознавания вернул некорректный ответ.', response.statusCode); }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = decoded is Map ? (decoded['message'] ?? decoded['error'])?.toString() : null;
      throw AiSolverException(message ?? 'Ошибка распознавания изображения (HTTP ${response.statusCode}).', response.statusCode);
    }
    if (decoded is! Map || decoded['text'] is! String) {
      throw const AiSolverException('Сервер не вернул распознанный текст.', null);
    }
    return decoded['text'] as String;
  }

  void dispose() => _client.close();
}

class AiSolverException implements Exception {
  final String message;
  final int? statusCode;

  const AiSolverException(this.message, this.statusCode);

  @override
  String toString() => message;
}
