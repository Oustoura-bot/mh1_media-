import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/services/coach_voice_service.dart';
import '../../core/services/local_llm_service.dart';
import '../../core/services/tts_router.dart';
import '../../core/theme/app_theme.dart';

/// شاشة تجريبية: المدرب المحلي (الموديل المدمج، بلا إنترنت).
///
/// إلا الموديل ما تحمّلش ولا خرج من الذاكرة، كترجع لرسالة واضحة + المدرب
/// السكريبت العادي من الشاشة الرئيسية (بلا crash).
class LocalCoachScreen extends StatefulWidget {
  const LocalCoachScreen({super.key});

  @override
  State<LocalCoachScreen> createState() => _LocalCoachScreenState();
}

class _LocalCoachScreenState extends State<LocalCoachScreen> {
  final LocalLlmService _llm = LocalLlmService.instance;
  final TtsRouter _tts = TtsRouter.instance;
  final TextEditingController _input = TextEditingController();
  final List<_Turn> _turns = <_Turn>[];

  bool _loading = true;
  bool _busy = false;
  int _sizeBytes = 0;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final bundled = await _llm.isModelBundled();
    _sizeBytes = bundled ? await _llm.bundledModelSize() : 0;
    if (!bundled) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    await _llm.ensureReady();
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _send() async {
    final text = _input.text.trim();
    if (text.isEmpty || _busy) return;
    setState(() {
      _busy = true;
      _turns.add(_Turn(user: true, text: text));
      _input.clear();
    });
    final reply = await _llm.generate(text);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _turns.add(_Turn(
        user: false,
        text: reply ??
            'المدرب المحلي ما قدرش يجاوب. جرّب عاود، ولا استعمل المدرب العادي.',
      ));
    });
    if (reply != null && reply.isNotEmpty) {
      // نفس التوجيه: عربي → محرك عربي، إنجليزي → محرك إنجليزي.
      await _tts.speak(reply);
    }
  }

  @override
  void dispose() {
    _input.dispose();
    unawaited(_tts.stop());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ready = _llm.isReady;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('المدرب المحلي (تجريبي)'),
        backgroundColor: AppColors.surface,
      ),
      body: SafeArea(
        child: Column(
          children: [
            _statusCard(ready),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _turns.length,
                itemBuilder: (context, i) => _bubble(_turns[i]),
              ),
            ),
            if (ready) _composer(),
          ],
        ),
      ),
    );
  }

  Widget _statusCard(bool ready) {
    final mb = (_sizeBytes / (1024 * 1024)).toStringAsFixed(0);
    final String text;
    if (_loading) {
      text = 'كنحمّل الموديل المحلي...';
    } else if (ready) {
      final tps = _llm.tokensPerSecond;
      final first = _llm.lastFirstTokenMs;
      text = 'الموديل جاهز · $mb MB · بلا إنترنت'
          '${tps > 0 ? ' · $tps tokens/s' : ''}'
          '${first > 0 ? ' · أول رد ${first}ms' : ''}';
    } else if (_sizeBytes == 0) {
      text = 'الموديل ما كاينش فهاد النسخة. استعمل المدرب العادي.';
    } else {
      text = 'الموديل ما تحمّلش (${_llm.error ?? 'سبب غير معروف'}). '
          'استعمل المدرب العادي.';
    }
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        text,
        style: const TextStyle(color: AppColors.textWhite, fontSize: 12),
      ),
    );
  }

  Widget _bubble(_Turn turn) {
    final isUser = turn.user;
    return Align(
      alignment: isUser
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.all(12),
        constraints: const BoxConstraints(maxWidth: 320),
        decoration: BoxDecoration(
          color: isUser ? AppColors.primaryTurquoiseGlow : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          turn.text,
          style: const TextStyle(color: AppColors.textWhite, fontSize: 14),
        ),
      ),
    );
  }

  Widget _composer() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _input,
              style: const TextStyle(color: AppColors.textWhite),
              decoration: const InputDecoration(
                hintText: 'كتب هنا...',
                hintStyle: TextStyle(color: AppColors.textSecondary),
              ),
              onSubmitted: (_) => _send(),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: _busy ? null : _send,
            icon: Icon(
              _busy ? Icons.hourglass_top : Icons.send,
              color: AppColors.primaryTurquoise,
            ),
          ),
        ],
      ),
    );
  }
}

class _Turn {
  _Turn({required this.user, required this.text});
  final bool user;
  final String text;
}
