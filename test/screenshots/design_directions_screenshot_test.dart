import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// مقارنة اتجاهين تصميميين على 3 شاشات (الرئيسية، الإعدادات، بطاقة درس).
/// رندر فقط: ما كاين حتى تبديل فكود التطبيق.

const Color _bg = Color(0xFF131521);
const Color _surface = Color(0xFF222530);
const Color _primary = Color(0xFFF89808);
const Color _text = Color(0xFFFFFFFF);
const Color _muted = Color(0xFF9AA0B4);

const String _plex = 'PlexAr';
const String _cairo = 'CairoAr';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await _load('PlexAr', const [
      'assets/fonts/candidates/IBMPlexSansArabic-Regular.ttf',
      'assets/fonts/candidates/IBMPlexSansArabic-Bold.ttf',
    ]);
    // Cairo فـgoogle/fonts غير variable font، إذن الوزن كيتحدد بـfontVariations.
    await _load('CairoAr', const ['assets/fonts/candidates/CairoVar.ttf']);
    await _icons();
  });

  testWidgets('direction A: editorial', (tester) async {
    await _shot(tester, 'design_A_home', const _HomeA());
    await _shot(tester, 'design_A_settings', const _SettingsA());
    await _shot(tester, 'design_A_lesson_card', const _LessonCardA());
  });

  testWidgets('direction B: modern app', (tester) async {
    await _shot(tester, 'design_B_home', const _HomeB());
    await _shot(tester, 'design_B_settings', const _SettingsB());
    await _shot(tester, 'design_B_lesson_card', const _LessonCardB());
  });
}

// ---------------------------------------------------------------- الاتجاه A

/// «تحريري هادي»: بلا كارطات، فواصل رقيقة، عنوان كبير، مساحة بيضاء، بلا أيقونات.
class _HomeA extends StatelessWidget {
  const _HomeA();

  @override
  Widget build(BuildContext context) {
    return _Canvas(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _aScreenTitle('صباح الخير، موح'),
          const SizedBox(height: 6),
          _aCaption('الاثنين 22 دجنبر · اليوم 12 من خطتك'),
          const SizedBox(height: 28),
          _aSectionTitle('خطتك اليومية'),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text('3 / 5', style: _aNum()),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: _aCaption('دروس مكملة'),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _aBar(0.6),
          const SizedBox(height: 10),
          _aBody('بقى ليك درسين. 25 دقيقة تقريباً.'),
          const SizedBox(height: 28),
          _aHairline(),
          const SizedBox(height: 20),
          _aSectionTitle('مراجعة الآن'),
          const SizedBox(height: 12),
          _aBody('18 كلمة مستحقة اليوم · 6 كلمات جديدة'),
          const SizedBox(height: 16),
          _aTextButton('ابدا المراجعة'),
          const SizedBox(height: 24),
          _aHairline(),
          const SizedBox(height: 20),
          _aSectionTitle('دروس اليوم'),
          _aRow('المطار والتنقل', 'A2', '40%'),
          _aRow('الفندق والحجز', 'A2', '15%'),
          _aRow('الطعام والمطاعم', 'B1', '0%'),
          const SizedBox(height: 24),
          _aHairline(),
          const SizedBox(height: 20),
          _aSectionTitle('كلمة اليوم'),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text('passport', style: _aNum().copyWith(fontSize: 22)),
              const SizedBox(width: 12),
              _aCaption('جواز سفر'),
            ],
          ),
        ],
      ),
    );
  }
}

class _SettingsA extends StatelessWidget {
  const _SettingsA();

  @override
  Widget build(BuildContext context) {
    return _Canvas(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _aScreenTitle('الإعدادات'),
          const SizedBox(height: 6),
          _aCaption('الصوت، المساعد، والبيانات'),
          const SizedBox(height: 26),
          _aSectionTitle('الصوت والعرض'),
          _aSwitchRow('تشغيل النطق التلقائي في البطاقات', true),
          _aSwitchRow('المؤثرات الصوتية', true),
          _aRow('سرعة النطق', '', '1.0x'),
          _aSwitchRow('المظهر الداكن المريح للعين', true),
          const SizedBox(height: 24),
          _aSectionTitle('المساعد الذكي'),
          _aSwitchRow('تفعيل المساعد عند توفر الإنترنت', true),
          _aSwitchRow('وضع بلا اتصالات خارجية', false),
          const SizedBox(height: 24),
          _aSectionTitle('البيانات والخصوصية'),
          _aRow('نسخة احتياطية', '', 'آخر نسخة: اليوم'),
          _aRow('حذف جلسات الصوت', '', ''),
          _aRow('حذف محاولات النطق', '', ''),
          _aRow('إعادة اختبار تحديد المستوى', '', ''),
          const SizedBox(height: 24),
          _aSectionTitle('المطورين'),
          _aRow('الموقع', 'oustoura.ma', ''),
          _aRow('البريد', 'hello@oustoura.ma', ''),
          _aRow('قناة واتساب', '', ''),
          const SizedBox(height: 24),
          _aHairline(),
          const SizedBox(height: 18),
          Text('تسجيل الخروج', style: _aBodyStyle().copyWith(color: _primary)),
        ],
      ),
    );
  }
}

class _LessonCardA extends StatelessWidget {
  const _LessonCardA();

  @override
  Widget build(BuildContext context) {
    return _Canvas(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _aCaption('الوحدة 3 · المطار والتنقل'),
          const SizedBox(height: 8),
          _aScreenTitle('في المطار: من الكونتر حتى البوابة'),
          const SizedBox(height: 16),
          _aBody('12 كلمة جديدة · 10 دقايق · مستوى A2'),
          const SizedBox(height: 20),
          _aBar(0.4),
          const SizedBox(height: 8),
          _aCaption('40% مكمل'),
          const SizedBox(height: 26),
          _aHairline(),
          const SizedBox(height: 18),
          _aSectionTitle('المهارات'),
          _aRow('المفردات', '12/12', ''),
          _aRow('الاستماع', '0/8', ''),
          _aRow('النطق', '0/6', ''),
          _aRow('القراءة', '0/4', ''),
          const SizedBox(height: 24),
          _aHairline(),
          const SizedBox(height: 20),
          _aTextButton('ابدا الدرس'),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- الاتجاه B

/// «تطبيق عصري»: كارطات ناعمة بحواف مستديرة وظل خفيف، أيقونات خط رقيقة.
class _HomeB extends StatelessWidget {
  const _HomeB();

  @override
  Widget build(BuildContext context) {
    return _Canvas(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('صباح الخير، موح', style: _bTitle()),
                    const SizedBox(height: 4),
                    Text('اليوم 12 من خطتك', style: _bCaption()),
                  ],
                ),
              ),
              _bChip('12 يوم', Icons.local_fire_department_outlined),
            ],
          ),
          const SizedBox(height: 20),
          _bCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.auto_awesome_outlined, size: 18, color: _primary),
                    const SizedBox(width: 8),
                    Text('خطتك اليومية', style: _bSection()),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text('3 / 5', style: _bNum()),
                    ),
                    const SizedBox(width: 8),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text('دروس مكملة', style: _bCaption()),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _bBar(0.6),
                const SizedBox(height: 14),
                _bButton('كمّل الدرس'),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _bCard(
            child: Row(
              children: [
                const Icon(Icons.refresh_rounded, size: 20, color: _primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('مراجعة الآن', style: _bRowTitle()),
                      const SizedBox(height: 2),
                      Text('18 كلمة مستحقة اليوم', style: _bCaption()),
                    ],
                  ),
                ),
                _bChip('ابدا', null),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text('دروس اليوم', style: _bSection()),
          const SizedBox(height: 10),
          _bLessonRow('المطار والتنقل', 'A2', 0.4),
          const SizedBox(height: 10),
          _bLessonRow('الفندق والحجز', 'A2', 0.15),
          const SizedBox(height: 10),
          _bLessonRow('الطعام والمطاعم', 'B1', 0.0),
          const SizedBox(height: 18),
          _bCard(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('كلمة اليوم', style: _bCaption()),
                      const SizedBox(height: 6),
                      Text('passport', style: _bNum().copyWith(fontSize: 20)),
                      const SizedBox(height: 2),
                      Text('جواز سفر', style: _bCaption()),
                    ],
                  ),
                ),
                const Icon(Icons.volume_up_outlined, size: 20, color: _muted),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsB extends StatelessWidget {
  const _SettingsB();

  @override
  Widget build(BuildContext context) {
    return _Canvas(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('الإعدادات', style: _bTitle()),
          const SizedBox(height: 4),
          Text('الصوت، المساعد، والبيانات', style: _bCaption()),
          const SizedBox(height: 18),
          _bGroup('الصوت والعرض', [
            _bSwitchRow('تشغيل النطق التلقائي', true),
            _bSwitchRow('المؤثرات الصوتية', true),
            _bValueRow('سرعة النطق', '1.0x'),
            _bSwitchRow('المظهر الداكن المريح', true),
          ]),
          const SizedBox(height: 14),
          _bGroup('المساعد الذكي', [
            _bSwitchRow('تفعيل المساعد أونلاين', true),
            _bSwitchRow('وضع بلا اتصالات خارجية', false),
          ]),
          const SizedBox(height: 14),
          _bGroup('البيانات والخصوصية', [
            _bValueRow('نسخة احتياطية', 'اليوم'),
            _bValueRow('حذف جلسات الصوت', ''),
            _bValueRow('إعادة اختبار تحديد المستوى', ''),
          ]),
          const SizedBox(height: 14),
          _bGroup('المطورين', [
            _bValueRow('الموقع', 'oustoura.ma'),
            _bValueRow('البريد', 'hello@oustoura.ma'),
            _bValueRow('قناة واتساب', ''),
          ]),
          const SizedBox(height: 16),
          Center(child: Text('تسجيل الخروج', style: _bRowTitle().copyWith(color: _primary))),
        ],
      ),
    );
  }
}

class _LessonCardB extends StatelessWidget {
  const _LessonCardB();

  @override
  Widget build(BuildContext context) {
    return _Canvas(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('الوحدة 3 · المطار والتنقل', style: _bCaption()),
          const SizedBox(height: 6),
          Text('في المطار: من الكونتر حتى البوابة', style: _bTitle()),
          const SizedBox(height: 16),
          _bCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _bChip('A2', null),
                    const SizedBox(width: 8),
                    _bChip('10 دقايق', null),
                    const SizedBox(width: 8),
                    _bChip('12 كلمة', null),
                  ],
                ),
                const SizedBox(height: 16),
                _bBar(0.4),
                const SizedBox(height: 8),
                Text('40% مكمل', style: _bCaption()),
                const SizedBox(height: 16),
                _bButton('ابدا الدرس'),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text('المهارات', style: _bSection()),
          const SizedBox(height: 10),
          _bSkillRow('المفردات', 1.0),
          const SizedBox(height: 10),
          _bSkillRow('الاستماع', 0.0),
          const SizedBox(height: 10),
          _bSkillRow('النطق', 0.0),
          const SizedBox(height: 10),
          _bSkillRow('القراءة', 0.0),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- عناصر A

Widget _aScreenTitle(String text) => Text(
      text,
      style: const TextStyle(
        fontFamily: _plex,
        fontSize: 26,
        fontWeight: FontWeight.w700,
        height: 1.35,
        color: _text,
      ),
    );

Widget _aSectionTitle(String text) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text,
        style: const TextStyle(
          fontFamily: _plex,
          fontSize: 19,
          fontWeight: FontWeight.w600,
          height: 1.4,
          color: _text,
        ),
      ),
    );

TextStyle _aBodyStyle() => const TextStyle(
      fontFamily: _plex,
      fontSize: 15,
      fontWeight: FontWeight.w400,
      height: 1.7,
      color: Color(0xFFE6E8F0),
    );

Widget _aBody(String text) => Text(text, style: _aBodyStyle());

Widget _aCaption(String text) => Text(
      text,
      style: const TextStyle(
        fontFamily: _plex,
        fontSize: 12.5,
        fontWeight: FontWeight.w400,
        height: 1.6,
        color: _muted,
      ),
    );

TextStyle _aNum() => const TextStyle(
      fontFamily: _plex,
      fontSize: 28,
      fontWeight: FontWeight.w700,
      height: 1.2,
      color: _text,
      fontFeatures: [ui.FontFeature.tabularFigures()],
    );

Widget _aHairline() => Container(height: 1, color: const Color(0x14FFFFFF));

Widget _aBar(double value) => SizedBox(
      height: 2,
      child: LinearProgressIndicator(
        value: value,
        backgroundColor: const Color(0x1AFFFFFF),
        valueColor: const AlwaysStoppedAnimation<Color>(_primary),
      ),
    );

Widget _aRow(String label, String trailing, String value) {
  return Column(
    children: [
      _aHairline(),
      SizedBox(
        height: 52,
        child: Row(
          children: [
            Expanded(child: Text(label, style: _aBodyStyle())),
            if (trailing.isNotEmpty) _aCaption(trailing),
            if (value.isNotEmpty) ...[
              const SizedBox(width: 10),
              _aCaption(value),
            ],
          ],
        ),
      ),
    ],
  );
}

Widget _aSwitchRow(String label, bool on) {
  return Column(
    children: [
      _aHairline(),
      SizedBox(
        height: 52,
        child: Row(
          children: [
            Expanded(child: Text(label, style: _aBodyStyle())),
            Container(
              width: 38,
              height: 2,
              color: on ? _primary : const Color(0x33FFFFFF),
            ),
            const SizedBox(width: 8),
            _aCaption(on ? 'مفعّل' : 'متوقف'),
          ],
        ),
      ),
    ],
  );
}

Widget _aTextButton(String label) => Text(
      label,
      style: const TextStyle(
        fontFamily: _plex,
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: _primary,
        height: 1.6,
      ),
    );

// ---------------------------------------------------------------- عناصر B

TextStyle _bTitle() => const TextStyle(
      fontFamily: _cairo,
      fontSize: 24,
      fontWeight: FontWeight.w700,
      fontVariations: [ui.FontVariation('wght', 700)],
      height: 1.35,
      color: _text,
    );

TextStyle _bSection() => const TextStyle(
      fontFamily: _cairo,
      fontSize: 17,
      fontWeight: FontWeight.w600,
      fontVariations: [ui.FontVariation('wght', 600)],
      height: 1.4,
      color: _text,
    );

TextStyle _bRowTitle() => const TextStyle(
      fontFamily: _cairo,
      fontSize: 14.5,
      fontWeight: FontWeight.w500,
      fontVariations: [ui.FontVariation('wght', 500)],
      height: 1.5,
      color: _text,
    );

TextStyle _bCaption() => const TextStyle(
      fontFamily: _cairo,
      fontSize: 11.5,
      fontWeight: FontWeight.w500,
      fontVariations: [ui.FontVariation('wght', 500)],
      height: 1.6,
      letterSpacing: 0.2,
      color: _muted,
    );

TextStyle _bNum() => const TextStyle(
      fontFamily: _cairo,
      fontSize: 26,
      fontWeight: FontWeight.w700,
      fontVariations: [ui.FontVariation('wght', 700)],
      height: 1.2,
      color: _text,
      fontFeatures: [ui.FontFeature.tabularFigures()],
    );

Widget _bCard({required Widget child}) => Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0x0FFFFFFF)),
        boxShadow: const [
          BoxShadow(color: Color(0x33000000), blurRadius: 18, offset: Offset(0, 6)),
        ],
      ),
      child: child,
    );

Widget _bGroup(String title, List<Widget> rows) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.only(right: 4, bottom: 8),
        child: Row(
          children: [
            Container(
              width: 5,
              height: 5,
              decoration: const BoxDecoration(color: _primary, shape: BoxShape.circle),
            ),
            const SizedBox(width: 8),
            Text(title, style: _bCaption().copyWith(color: _text, fontSize: 12.5)),
          ],
        ),
      ),
      _bCard(
        child: Column(
          children: [
            for (var i = 0; i < rows.length; i++) ...[
              if (i > 0) const Divider(height: 18, color: Color(0x14FFFFFF)),
              rows[i],
            ],
          ],
        ),
      ),
    ],
  );
}

Widget _bSwitchRow(String label, bool on) => Row(
      children: [
        Expanded(child: Text(label, style: _bRowTitle())),
        const SizedBox(width: 8),
        Container(
          width: 34,
          height: 20,
          decoration: BoxDecoration(
            color: on ? const Color(0x33F89808) : const Color(0x1AFFFFFF),
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: on ? Alignment.centerRight : Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(horizontal: 3),
          child: Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              color: on ? _primary : _muted,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ],
    );

Widget _bValueRow(String label, String value) => Row(
      children: [
        Expanded(child: Text(label, style: _bRowTitle())),
        if (value.isNotEmpty) Text(value, style: _bCaption()),
        const SizedBox(width: 6),
        const Icon(Icons.chevron_left_rounded, size: 18, color: _muted),
      ],
    );

Widget _bChip(String label, IconData? icon) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0x1AF89808),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: _primary),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: _bCaption().copyWith(color: _primary, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );

Widget _bBar(double value) => ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: SizedBox(
        height: 6,
        child: LinearProgressIndicator(
          value: value,
          backgroundColor: const Color(0x1AFFFFFF),
          valueColor: const AlwaysStoppedAnimation<Color>(_primary),
        ),
      ),
    );

Widget _bButton(String label) => Container(
      width: double.infinity,
      height: 46,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: _primary,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontFamily: _cairo,
          fontSize: 15,
          fontWeight: FontWeight.w700,
          fontVariations: [ui.FontVariation('wght', 700)],
          color: Color(0xFF131521),
        ),
      ),
    );

Widget _bLessonRow(String title, String level, double progress) => _bCard(
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0x1AF89808),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              level,
              style: _bCaption().copyWith(color: _primary, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: _bRowTitle()),
                const SizedBox(height: 8),
                _bBar(progress),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text('${(progress * 100).round()}%', style: _bCaption()),
        ],
      ),
    );

Widget _bSkillRow(String label, double progress) => _bCard(
      child: Row(
        children: [
          Expanded(child: Text(label, style: _bRowTitle())),
          SizedBox(width: 120, child: _bBar(progress)),
        ],
      ),
    );

// ---------------------------------------------------------------- إطار الرندر

class _Canvas extends StatelessWidget {
  const _Canvas({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _bg,
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: SizedBox(
          width: 411,
          height: 891,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
            child: child,
          ),
        ),
      ),
    );
  }
}

Future<void> _shot(WidgetTester tester, String name, Widget screen) async {
  tester.view.physicalSize = const Size(411, 891) * 2.0;
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.reset);

  final key = GlobalKey();
  await tester.runAsync(() async {
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          home: screen,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
  });

  late Uint8List bytes;
  await tester.runAsync(() async {
    final boundary = key.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 2.0);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    bytes = Uint8List.view(data!.buffer);
  });
  final dir = Directory('build/screenshots')..createSync(recursive: true);
  File('${dir.path}/$name.png').writeAsBytesSync(bytes);
  expect(bytes.length, greaterThan(5000));
}

Future<void> _load(String family, List<String> files) async {
  final loader = FontLoader(family);
  var loaded = false;
  for (final f in files) {
    final file = File(f);
    if (!file.existsSync()) continue;
    loader.addFont(Future.value(ByteData.view(file.readAsBytesSync().buffer)));
    loaded = true;
  }
  if (loaded) await loader.load();
}

Future<void> _icons() async {
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root == null) return;
  final file = File('$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  if (!file.existsSync()) return;
  final loader = FontLoader('MaterialIcons')
    ..addFont(Future.value(ByteData.view(file.readAsBytesSync().buffer)));
  await loader.load();
}
