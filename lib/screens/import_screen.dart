import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:pdfrx/pdfrx.dart';

import '../services/ai_solver_service.dart';
import '../studia_app.dart';

class ImportScreen extends StatefulWidget {
  const ImportScreen({super.key});

  @override
  State<ImportScreen> createState() => _ImportScreenState();
}

class _ImportScreenState extends State<ImportScreen> {
  final _ai = AiSolverService();
  final _text = TextEditingController();
  String _fileName = '';
  String _kind = '';
  Uint8List? _imageBytes;
  bool _busy = false;
  String? _error;
  int? _pdfPages;

  static const _maxFileBytes = 12 * 1024 * 1024;
  static const _maxImageBytes = 4 * 1024 * 1024;
  static const _maxPdfPages = 30;
  static const _maxTextChars = 28000;

  @override
  void dispose() {
    _text.dispose();
    _ai.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    if (_busy) return;
    setState(() { _error = null; });
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'txt', 'md', 'csv', 'json', 'log', 'png', 'jpg', 'jpeg', 'webp'],
        allowMultiple: false,
        withData: true,
      );
      if (result == null || result.files.isEmpty) return;
      final file = result.files.single;
      final bytes = file.bytes;
      if (bytes == null || bytes.isEmpty) {
        throw const FormatException('Не удалось прочитать файл. Попробуй выбрать его ещё раз.');
      }
      if (bytes.length > _maxFileBytes) {
        throw const FormatException('Файл больше 12 МБ. Уменьши его размер и повтори импорт.');
      }
      final extension = (file.extension ?? '').toLowerCase();
      setState(() {
        _fileName = file.name;
        _kind = extension.toUpperCase();
        _imageBytes = null;
        _pdfPages = null;
        _text.clear();
      });

      if (extension == 'pdf') {
        await _extractPdf(bytes, file.name);
      } else if (['png', 'jpg', 'jpeg', 'webp'].contains(extension)) {
        await _recognizeImage(bytes, extension);
      } else {
        final decoded = utf8.decode(bytes, allowMalformed: true).trim();
        if (decoded.isEmpty) throw const FormatException('В файле не найден текст.');
        _setExtractedText(decoded, 'Текстовый документ');
      }
    } catch (error) {
      if (mounted) setState(() { _busy = false; _error = _friendlyError(error); });
    }
  }

  Future<void> _extractPdf(Uint8List bytes, String name) async {
    setState(() { _busy = true; _error = null; });
    PdfDocument? document;
    try {
      await pdfrxFlutterInitialize();
      document = await PdfDocument.openData(bytes, sourceName: name);
      final pageCount = document.pages.length;
      if (pageCount == 0) throw const FormatException('PDF не содержит страниц.');
      if (pageCount > _maxPdfPages) {
        throw FormatException('В документе $pageCount страниц. Максимум для одного импорта — $_maxPdfPages.');
      }
      final pages = <String>[];
      for (var index = 0; index < pageCount; index++) {
        if (!mounted) return;
        final raw = await document.pages[index].loadText();
        final pageText = raw?.fullText.trim() ?? '';
        if (pageText.isNotEmpty) pages.add('Страница ${index + 1}\n$pageText');
      }
      final extracted = pages.join('\n\n');
      if (extracted.trim().isEmpty) {
        throw const FormatException('В PDF нет текстового слоя. Похоже, это скан или фотография страниц. Сначала сохрани страницы как изображения и импортируй их по отдельности.');
      }
      _pdfPages = pageCount;
      _setExtractedText(extracted, 'PDF · $pageCount стр.');
    } finally {
      await document?.dispose();
      if (mounted) setState(() { _busy = false; });
    }
  }

  Future<void> _recognizeImage(Uint8List bytes, String extension) async {
    if (bytes.length > _maxImageBytes) {
      throw const FormatException('Изображение больше 5 МБ. Сожми фото и повтори импорт.');
    }
    final mime = switch (extension) {
      'png' => 'image/png',
      'webp' => 'image/webp',
      _ => 'image/jpeg',
    };
    setState(() { _busy = true; _imageBytes = bytes; _error = null; });
    try {
      final extracted = await _ai.recognizeImage(bytes: bytes, mimeType: mime);
      if (extracted.trim().isEmpty) {
        throw const FormatException('Не удалось распознать текст на изображении. Попробуй более чёткое фото.');
      }
      _setExtractedText(extracted, 'Распознано с изображения');
    } finally {
      if (mounted) setState(() { _busy = false; });
    }
  }

  void _setExtractedText(String value, String kind) {
    final trimmed = value.trim();
    final limited = trimmed.length > _maxTextChars
        ? trimmed.substring(0, _maxTextChars)
        : trimmed;
    if (!mounted) return;
    setState(() {
      _text.text = limited;
      _kind = kind;
      _error = trimmed.length > _maxTextChars
          ? 'Текст длиннее лимита. Показаны первые $_maxTextChars символов.'
          : null;
    });
  }

  String _friendlyError(Object error) {
    final value = error.toString();
    if (value.contains('AI_ENDPOINT_NOT_CONFIGURED')) {
      return 'Распознавание фото пока недоступно: AI Gateway ещё не подключён. Текстовые файлы и PDF с текстовым слоем можно импортировать без ИИ.';
    }
    if (value.contains('SocketException') || value.contains('ClientException')) {
      return 'Нет соединения с сервером распознавания. Проверь интернет и попробуй снова.';
    }
    return value.replaceFirst('FormatException: ', '');
  }

  void _useText() {
    final value = _text.text.trim();
    if (value.isEmpty) return;
    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Импорт задания'),
      leading: IconButton(
        tooltip: 'Назад',
        onPressed: _busy ? null : () => Navigator.of(context).pop(),
        icon: const Icon(Icons.arrow_back_rounded),
      ),
    ),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF29204F), Color(0xFF172B40)],
              ),
              border: Border.all(color: const Color(0xFF49416F)),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('STUDIA IMPORT', style: TextStyle(color: StudiaApp.cyan, fontSize: 10, letterSpacing: 1.8, fontWeight: FontWeight.w900)),
                SizedBox(height: 9),
                Text('Загрузи материал — продолжи решать.', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900)),
                SizedBox(height: 7),
                Text('Поддерживаются фотографии, PDF с текстовым слоем и обычные текстовые документы. Перед отправкой можно проверить и исправить результат.', style: TextStyle(color: Colors.white70, height: 1.5, fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: _busy ? null : _pickFile,
            icon: const Icon(Icons.upload_file_rounded),
            label: const Text('Выбрать файл'),
          ),
          if (_fileName.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: const Color(0xFF14192A), borderRadius: BorderRadius.circular(13), border: Border.all(color: const Color(0xFF303957))),
              child: Row(children: [
                Icon(_kind == 'PDF' ? Icons.picture_as_pdf_rounded : Icons.insert_drive_file_outlined, color: StudiaApp.cyan),
                const SizedBox(width: 10),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(_fileName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                  Text(_kind, style: const TextStyle(color: Colors.white54, fontSize: 10)),
                ])),
                if (_pdfPages != null) Text('$_pdfPages стр.', style: const TextStyle(color: Colors.white54, fontSize: 10)),
              ]),
            ),
          ],
          if (_imageBytes != null) ...[
            const SizedBox(height: 12),
            ClipRRect(borderRadius: BorderRadius.circular(14), child: Image.memory(_imageBytes!, height: 180, fit: BoxFit.contain)),
          ],
          if (_busy) const Padding(
            padding: EdgeInsets.symmetric(vertical: 22),
            child: Column(children: [
              CircularProgressIndicator(),
              SizedBox(height: 10),
              Text('Обрабатываю файл…', style: TextStyle(color: Colors.white70, fontSize: 12)),
            ]),
          ),
          if (_error != null) Container(
            margin: const EdgeInsets.only(top: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: const Color(0xFF35202A), borderRadius: BorderRadius.circular(12)),
            child: Text(_error!, style: const TextStyle(color: Color(0xFFFFB8C5), fontSize: 11, height: 1.45)),
          ),
          const SizedBox(height: 18),
          const Text('ПРЕДПРОСМОТР И РЕДАКТИРОВАНИЕ', style: TextStyle(color: Colors.white54, fontSize: 10, letterSpacing: 1.3, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          TextField(
            controller: _text,
            minLines: 10,
            maxLines: 22,
            maxLength: _maxTextChars,
            enabled: !_busy,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              hintText: 'После импорта здесь появится извлечённый текст. Его можно отредактировать перед передачей в решатель.',
              alignLabelWithHint: true,
              counterText: '',
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 50,
            child: FilledButton.icon(
              onPressed: _busy || _text.text.trim().isEmpty ? null : _useText,
              icon: const Icon(Icons.arrow_forward_rounded),
              label: const Text('Передать в решатель'),
            ),
          ),
          const SizedBox(height: 8),
          const Text('Файлы обрабатываются на устройстве, кроме фотографий: для распознавания изображения отправляется в настроенный AI Gateway. Не загружай конфиденциальные документы.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white38, fontSize: 10, height: 1.45)),
        ],
      ),
    ),
  );
}
