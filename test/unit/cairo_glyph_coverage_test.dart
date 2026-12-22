import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

/// حماية من «المربع الخاوي»: كل حرف فسلسلة كيبان للمستخدم خاصو يكون
/// موجود فـcmap ديال خطوط Cairo، إلا كان إيموجي (كيتعرض بخط الإيموجي
/// ديال النظام) ولا رمز IPA (كيتعرض بـNotoSansIPA كـfallback).
void main() {
  test('كل الرموز فـlib موجودة فـCairo (ولا fallback معروف)', () {
    final covered = <int>{};
    for (final f in const [
      'assets/fonts/Cairo-Regular.ttf',
      'assets/fonts/Cairo-SemiBold.ttf',
      'assets/fonts/Cairo-Bold.ttf',
    ]) {
      covered.addAll(_codepoints(f));
    }
    expect(covered.length, greaterThan(500), reason: 'cmap ديال Cairo ما تقراش');

    final ipa = _codepoints('assets/fonts/NotoSansIPA-Regular.ttf');

    final violations = <String>[];
    final files = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .toList()
      ..sort((a, b) => a.path.compareTo(b.path));

    for (final file in files) {
      final lines = file.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        final line = lines[i];
        final trimmed = line.trimLeft();
        if (trimmed.startsWith('//')) continue;
        for (final literal in _stringLiterals(line)) {
          for (final rune in literal.runes) {
            if (rune < 0x20 || rune == 0x7F) continue;
            if (covered.contains(rune)) continue;
            if (ipa.contains(rune)) continue; // fallback: NotoSansIPA
            if (_zeroWidth.contains(rune)) continue;
            if (_emoji.contains(rune) || _inEmojiBlock(rune)) continue;
            violations.add(
              'U+${rune.toRadixString(16).toUpperCase().padLeft(4, '0')} '
              '${file.path}:${i + 1}',
            );
          }
        }
      }
    }

    expect(
      violations,
      isEmpty,
      reason: 'رموز ما كايناش فـCairo (غادي تبان مربع خاوي):\n'
          '${violations.toSet().join('\n')}',
    );
  });
}

/// إيموجيات قديمة (emoji presentation) كيتعرضو بخط الإيموجي ديال النظام.
const Set<int> _emoji = {
  0x2139, // ℹ information
  0x21A9, // ↩
  0x2328, // ⌨
  0x23E9, 0x23EA, // ⏩ ⏪
  0x23F0, 0x23F1, 0x23F3, // ⏰ ⏱ ⏳
  0x2764, // ❤
  0x2713, 0x2717, // ✓ ✗
  0x2728, 0x2B50, 0x2B55, // ✨ ⭐ ⭕
};

const Set<int> _zeroWidth = {0x200B, 0x200C, 0x200D, 0x200E, 0x200F, 0xFE0F, 0x20E3};

bool _inEmojiBlock(int cp) =>
    (cp >= 0x1F000 && cp <= 0x1FAFF) ||
    (cp >= 0x2600 && cp <= 0x27BF) ||
    (cp >= 0x2B00 && cp <= 0x2BFF) ||
    (cp >= 0x1F1E6 && cp <= 0x1F1FF);

/// كنستخرجو السلاسل النصية من سطر ديال Dart (بلا التعليقات).
Iterable<String> _stringLiterals(String line) sync* {
  var i = 0;
  while (i < line.length) {
    final ch = line[i];
    if (ch == '/' && i + 1 < line.length && line[i + 1] == '/') return;
    if (ch == "'" || ch == '"') {
      final quote = ch;
      final buf = StringBuffer();
      i++;
      while (i < line.length) {
        final c = line[i];
        if (c == r'\' && i + 1 < line.length) {
          buf.write(line[i + 1]);
          i += 2;
          continue;
        }
        if (c == quote) break;
        buf.write(c);
        i++;
      }
      yield buf.toString();
    }
    i++;
  }
}

/// كتقرا cmap (format 4 و 12) من ملف TTF وترجع كل الرموز المغطاة.
Set<int> _codepoints(String path) {
  final out = <int>{};
  final bytes = File(path).readAsBytesSync();
  final data = ByteData.sublistView(bytes);
  int u16(int o) => data.getUint16(o);
  int u32(int o) => data.getUint32(o);

  final numTables = u16(4);
  int? cmapOff;
  for (var i = 0; i < numTables; i++) {
    final rec = 12 + i * 16;
    final tag = String.fromCharCodes(bytes.sublist(rec, rec + 4));
    if (tag == 'cmap') cmapOff = u32(rec + 8);
  }
  if (cmapOff == null) return out;

  final subCount = u16(cmapOff + 2);
  for (var j = 0; j < subCount; j++) {
    final rec = cmapOff + 4 + j * 8;
    final platform = u16(rec);
    final encoding = u16(rec + 2);
    final sub = cmapOff + u32(rec + 4);
    final format = u16(sub);
    final unicode = platform == 0 || (platform == 3 && (encoding == 1 || encoding == 10));
    if (!unicode) continue;

    if (format == 4) {
      final segX2 = u16(sub + 6);
      final endBase = sub + 14;
      final startBase = endBase + segX2 + 2;
      final rangeBase = startBase + segX2 * 2;
      for (var s = 0; s < segX2 ~/ 2; s++) {
        final end = u16(endBase + s * 2);
        final start = u16(startBase + s * 2);
        if (start == 0xFFFF) continue;
        final rangeOffset = u16(rangeBase + s * 2);
        for (var c = start; c <= end; c++) {
          if (rangeOffset != 0) {
            out.add(c); // mapping غير مباشر: كنفترضو موجود
          } else {
            out.add(c);
          }
        }
      }
    } else if (format == 12) {
      final groups = u32(sub + 12);
      for (var g = 0; g < groups; g++) {
        final r = sub + 16 + g * 12;
        final start = u32(r);
        final end = u32(r + 4);
        for (var c = start; c <= end; c++) {
          out.add(c);
        }
      }
    }
  }
  return out;
}
