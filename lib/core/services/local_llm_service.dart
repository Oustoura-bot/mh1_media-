import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_edge_ai/flutter_edge_ai.dart' as edge;
import 'package:flutter_edge_ai_llama/flutter_edge_ai_llama.dart';
import 'package:path_provider/path_provider.dart';

/// حالة المدرب المحلي (الموديل المدمج فالتطبيق، بلا إنترنت).
enum LocalLlmState { idle, preparing, ready, unavailable }

/// مدرب محلي كيدور على الموديل المدمج (Gemma 3 270M GGUF) بلا إنترنت.
///
/// الموديل كيتحط فـ`assets/models/` وقت البناء (CI كيحملو)، ومن بعد كيتنسخ
/// لمساحة التطبيق مرة وحدة حيت محرك llama.cpp كيقرا من ملف.
class LocalLlmService {
  LocalLlmService._();

  static final LocalLlmService instance = LocalLlmService._();

  /// مسار الموديل داخل الـassets (كيتزاد وقت البناء).
  static const String modelAsset = 'assets/models/gemma-3-270m-it-Q4_K_M.gguf';

  /// اسم الملف فمساحة التطبيق.
  static const String modelFileName = 'local_coach.gguf';

  LocalLlmState _state = LocalLlmState.idle;
  String? _error;
  edge.InferenceModel? _model;
  edge.InferenceChat? _chat;
  int _tokensPerSecond = 0;
  int _lastFirstTokenMs = 0;

  LocalLlmState get state => _state;
  bool get isReady => _state == LocalLlmState.ready && _chat != null;
  String? get error => _error;
  int get tokensPerSecond => _tokensPerSecond;
  int get lastFirstTokenMs => _lastFirstTokenMs;

  /// واش الموديل موجود فالـassets (كيبان غير إلا حمّلوه وقت البناء).
  Future<bool> isModelBundled() async {
    try {
      await rootBundle.load(modelAsset);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// حجم الموديل بالبايت (من الـassets).
  Future<int> bundledModelSize() async {
    try {
      final data = await rootBundle.load(modelAsset);
      return data.lengthInBytes;
    } catch (_) {
      return 0;
    }
  }

  Future<File> _ensureModelFile() async {
    final dir = await getApplicationSupportDirectory();
    final file = File('${dir.path}/$modelFileName');
    if (await file.exists() && await file.length() > 1024 * 1024) {
      return file;
    }
    final data = await rootBundle.load(modelAsset);
    await file.parent.create(recursive: true);
    await file.writeAsBytes(
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      flush: true,
    );
    return file;
  }

  /// كتحمّل الموديل وكتوجد محادثة. كترجع true إلا ولّى واجد.
  Future<bool> ensureReady() async {
    if (isReady) return true;
    if (_state == LocalLlmState.preparing) return false;
    _state = LocalLlmState.preparing;
    _error = null;
    try {
      await edge.FlutterEdgeAi.initialize(
        inferenceEngines: const [LlamaEngineProvider()],
      );

      final file = await _ensureModelFile();
      await edge.FlutterEdgeAi.installModel(
        modelType: edge.ModelType.general,
      ).fromFile(file.path).install();

      final model = await edge.FlutterEdgeAi.getActiveModel(maxTokens: 2048);
      _model = model;
      _chat = await model.openChat(
        systemInstruction: _systemPrompt,
        modelType: edge.ModelType.general,
        temperature: 0.6,
        topK: 40,
        topP: 0.9,
        maxOutputTokens: 120,
      );
      _state = LocalLlmState.ready;
      return true;
    } catch (e) {
      _error = e.toString();
      _state = LocalLlmState.unavailable;
      debugPrint('LocalLlmService: $e');
      return false;
    }
  }

  /// برومبت المدرب: فصحى، جواب قصير، كيصحح الإنجليزية.
  static const String _systemPrompt =
      'أنت مدرب لغة إنجليزية لمتعلم مغربي. تتكلم بالعربية الفصحى فقط، '
      'وتعطي جملة إنجليزية واحدة قصيرة للتمرين. '
      'صحح أخطاء المتعلم بلطف واذكر الصواب. '
      'أجب في جملتين أو ثلاث كحد أقصى، بلا شرح طويل.';

  /// كتولد رد على نص المتعلم. كترجع النص، ولا null إلا الموديل ما خدمش.
  Future<String?> generate(String userText) async {
    final chat = _chat;
    if (chat == null || userText.trim().isEmpty) return null;
    final buffer = StringBuffer();
    final watch = Stopwatch()..start();
    var firstTokenMs = 0;
    var tokens = 0;
    try {
      await chat.addQueryChunk(
        edge.Message.text(text: userText.trim(), isUser: true),
      );
      await for (final response in chat.generateChatResponseAsync()) {
        if (response is edge.TextResponse) {
          if (firstTokenMs == 0) firstTokenMs = watch.elapsedMilliseconds;
          buffer.write(response.token);
          tokens++;
        }
      }
      watch.stop();
      _lastFirstTokenMs = firstTokenMs;
      if (tokens > 1 && watch.elapsedMilliseconds > 0) {
        final genMs = watch.elapsedMilliseconds - firstTokenMs;
        if (genMs > 0) {
          _tokensPerSecond = (tokens * 1000 / genMs).round();
        }
      }
      final text = buffer.toString().trim();
      return text.isEmpty ? null : text;
    } catch (e) {
      _error = e.toString();
      debugPrint('LocalLlmService.generate: $e');
      return null;
    }
  }

  /// كتحيد الموديل من الذاكرة (الملف كيبقى، حيت مدمج).
  Future<void> dispose() async {
    try {
      await _chat?.close();
    } catch (_) {}
    try {
      await _model?.close();
    } catch (_) {}
    _chat = null;
    _model = null;
    _state = LocalLlmState.idle;
  }
}
