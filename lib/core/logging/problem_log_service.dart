import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Uma entrada sanitizada do Registro de problemas local.
class ProblemLogEntry {
  const ProblemLogEntry({
    required this.timestamp,
    required this.source,
    required this.errorType,
    required this.message,
    this.stackPreview = '',
  });

  final DateTime timestamp;
  final String source;
  final String errorType;
  final String message;
  final String stackPreview;

  Map<String, dynamic> toJson() => {
        'ts': timestamp.toUtc().toIso8601String(),
        'src': source,
        'type': errorType,
        'msg': message,
        if (stackPreview.isNotEmpty) 'stack': stackPreview,
      };

  static ProblemLogEntry? fromJson(Map<String, dynamic> map) {
    final tsRaw = map['ts'] as String?;
    final src = map['src'] as String?;
    final type = map['type'] as String?;
    final msg = map['msg'] as String?;
    if (tsRaw == null || src == null || type == null || msg == null) {
      return null;
    }
    final ts = DateTime.tryParse(tsRaw);
    if (ts == null) return null;
    return ProblemLogEntry(
      timestamp: ts.toLocal(),
      source: src,
      errorType: type,
      message: msg,
      stackPreview: (map['stack'] as String?) ?? '',
    );
  }

  String formatLine() {
    final local = timestamp.toLocal();
    final yyyy = local.year.toString().padLeft(4, '0');
    final mm = local.month.toString().padLeft(2, '0');
    final dd = local.day.toString().padLeft(2, '0');
    final hh = local.hour.toString().padLeft(2, '0');
    final min = local.minute.toString().padLeft(2, '0');
    final ss = local.second.toString().padLeft(2, '0');
    final header = '[$yyyy-$mm-$dd $hh:$min:$ss] [$source] $errorType: $message';
    if (stackPreview.isEmpty) return header;
    return '$header\n$stackPreview';
  }
}

/// Registro local de problemas do Prumo (100% offline, nunca enviado à rede).
///
/// Mantém até [maxEntries] entradas sanitizadas em arquivo privado do app.
/// Nunca grava chaves, segredos, tokens, URLs, caminhos locais nem letras/bios.
class ProblemLogService {
  ProblemLogService._();

  /// Instância global usada pelo app.
  static final ProblemLogService instance = ProblemLogService._();

  /// Construtor para testes isolados com diretório próprio.
  ProblemLogService.forTest();

  static const int maxEntries = 200;
  static const int _maxMessageLength = 220;
  static const int _maxStackLines = 5;
  static const int _maxStackLineLength = 160;
  static const String _fileName = 'prumo_problem_log.jsonl';

  File? _file;
  Future<void> _writeQueue = Future<void>.value();
  final _changeController = StreamController<int>.broadcast();

  Stream<int> get countStream => _changeController.stream;

  /// Inicializa o arquivo local. Em caso de falha de I/O, mantém o serviço
  /// inerte sem nunca derrubar o app.
  Future<void> init({Directory? directory}) async {
    try {
      final dir = directory ?? await getApplicationSupportDirectory();
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }
      _file = File(p.join(dir.path, _fileName));
    } catch (_) {
      _file = null;
    }
  }

  /// Registra um erro de forma assíncrona, sanitizada e segura.
  void record({
    required String source,
    required Object error,
    StackTrace? stackTrace,
    String? context,
  }) {
    final file = _file;
    if (file == null) return;

    final rawMsg = context == null || context.isEmpty
        ? error.toString()
        : '$context — ${error.toString()}';

    final entry = ProblemLogEntry(
      timestamp: DateTime.now(),
      source: _sanitizeSource(source),
      errorType: sanitize(error.runtimeType.toString(), maxLength: 64),
      message: sanitize(rawMsg, maxLength: _maxMessageLength),
      stackPreview: stackTrace == null ? '' : sanitizeStackTrace(stackTrace),
    );

    _writeQueue = _writeQueue.then((_) => _appendEntry(file, entry)).catchError((_) {});
  }

  /// Aguarda todas as gravações pendentes (útil em testes).
  Future<void> flush() => _writeQueue;

  Future<void> _appendEntry(File file, ProblemLogEntry entry) async {
    try {
      final existing = await _readEntriesFromFile(file);
      existing.add(entry);
      final trimmed = existing.length > maxEntries
          ? existing.sublist(existing.length - maxEntries)
          : existing;

      final buffer = StringBuffer();
      for (final item in trimmed) {
        buffer.writeln(jsonEncode(item.toJson()));
      }
      await file.writeAsString(buffer.toString(), flush: true);
      if (!_changeController.isClosed) {
        _changeController.add(trimmed.length);
      }
    } catch (_) {
      // Nunca deixar o logger derrubar o app.
    }
  }

  Future<List<ProblemLogEntry>> loadEntries() async {
    await _writeQueue;
    final file = _file;
    if (file == null) return const [];
    return _readEntriesFromFile(file);
  }

  Future<int> entryCount() async {
    final entries = await loadEntries();
    return entries.length;
  }

  Future<void> clear() async {
    final file = _file;
    if (file == null) return;
    _writeQueue = _writeQueue.then((_) async {
      try {
        if (await file.exists()) {
          await file.writeAsString('', flush: true);
        }
        if (!_changeController.isClosed) {
          _changeController.add(0);
        }
      } catch (_) {}
    }).catchError((_) {});
    await _writeQueue;
  }

  Future<String> buildReport({
    required String appVersion,
    String? platformSummary,
  }) async {
    final entries = await loadEntries();
    final now = DateTime.now();
    final buf = StringBuffer()
      ..writeln('Prumo — Registro de problemas')
      ..writeln('Versão: $appVersion')
      ..writeln(
        'Plataforma: ${platformSummary ?? Platform.operatingSystem}',
      )
      ..writeln('Gerado em: ${now.toIso8601String()}')
      ..writeln('Entradas: ${entries.length}')
      ..writeln('---');

    if (entries.isEmpty) {
      buf.writeln('Nenhum problema registrado.');
    } else {
      // Mais recentes primeiro para facilitar a leitura ao colar.
      for (final entry in entries.reversed) {
        buf.writeln(entry.formatLine());
        buf.writeln();
      }
    }
    return buf.toString().trimRight();
  }

  static Future<List<ProblemLogEntry>> _readEntriesFromFile(File file) async {
    try {
      if (!await file.exists()) return [];
      final lines = await file.readAsLines();
      final result = <ProblemLogEntry>[];
      for (final line in lines) {
        final trimmed = line.trim();
        if (trimmed.isEmpty) continue;
        try {
          final decoded = jsonDecode(trimmed);
          if (decoded is Map<String, dynamic>) {
            final parsed = ProblemLogEntry.fromJson(decoded);
            if (parsed != null) result.add(parsed);
          }
        } catch (_) {
          // Ignora linhas corrompidas.
        }
      }
      return result;
    } catch (_) {
      return [];
    }
  }

  static String _sanitizeSource(String source) {
    final clean = source.replaceAll(RegExp(r'[^a-zA-Z0-9_\-. ]'), '').trim();
    return clean.isEmpty ? 'app' : clean.substring(0, clean.length.clamp(0, 32));
  }

  // --- Regras de privacidade ---

  static final _urlPattern = RegExp(
    r'(?:https?|ftp|content|file)://[^\s\)\]"' "'" r'<>]+',
    caseSensitive: false,
  );

  static final _sensitiveParamPattern = RegExp(
    r'\b(api[_-]?key|api[_-]?sig|secret|shared[_-]?secret|session[_-]?key|sk|token|access[_-]?token|refresh[_-]?token|password|passwd|authorization|bearer|cookie|client[_-]?id)\s*[:=]\s*[^\s,&;)\]"' "'" r']+',
    caseSensitive: false,
  );

  static final _unixPathPattern = RegExp(
    r'(?:/(?:storage|sdcard|data|mnt|emulated|Android|Music|Download|Downloads|Documents|DCIM|Internal|external)[^\s\)\]"' "'" r',;<>]*)',
    caseSensitive: false,
  );

  static final _windowsPathPattern = RegExp(
    r'[A-Za-z]:\\[^\s\)\]"' "'" r',;<>]+',
  );

  static final _mediaFilePattern = RegExp(
    r'[^\s/\\"' "'" r'<>()]+\.(?:mp3|flac|m4a|ogg|opus|wav|aac|wma|alac|aiff|lrc|jpg|jpeg|png|webp)\b',
    caseSensitive: false,
  );

  static final _longHexPattern = RegExp(r'\b[a-fA-F0-9]{20,}\b');

  // Sequências longas de letras/números (chaves, tokens, base64) fora de nomes de classes Dart.
  static final _longSecretTokenPattern = RegExp(
    r'(?<![A-Za-z0-9_./:])[A-Za-z0-9_\-+/=]{24,}(?![A-Za-z0-9_./:])',
  );

  /// Remove URLs, chaves, tokens, caminhos locais e nomes de arquivos de mídia.
  static String sanitize(String input, {int maxLength = _maxMessageLength}) {
    var text = input.replaceAll(RegExp(r'[\r\n]+'), ' ').trim();
    text = text.replaceAll(_urlPattern, '[removido]');
    text = text.replaceAllMapped(
      _sensitiveParamPattern,
      (m) => '${m.group(1)}=[removido]',
    );
    text = text.replaceAll(_unixPathPattern, '[removido]');
    text = text.replaceAll(_windowsPathPattern, '[removido]');
    text = text.replaceAll(_mediaFilePattern, '[removido]');
    text = text.replaceAll(_longHexPattern, '[removido]');
    text = text.replaceAll(_longSecretTokenPattern, '[removido]');
    text = text.replaceAll(RegExp(r'\s{2,}'), ' ').trim();

    if (text.length > maxLength) {
      text = '${text.substring(0, maxLength - 1)}…';
    }
    return text.isEmpty ? '(sem detalhe)' : text;
  }

  /// Mantém apenas as primeiras [_maxStackLines] linhas da pilha, sanitizadas.
  static String sanitizeStackTrace(StackTrace stack) {
    final lines = stack
        .toString()
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .take(_maxStackLines)
        .map((l) => sanitize(l, maxLength: _maxStackLineLength))
        .toList();
    return lines.join('\n');
  }
}
