/// معالج اللغة الطبيعية المحلي القائم على القواعد (Rule-Based Offline NLP Engine)
/// يعمل بدون إنترنت 100% لتقديم تصحيحات لغوية وردود تعليمية فورية
/// ضمن سيناريوهات محادثة تفاعلية مرتبطة بهوايات التطبيق
/// التطوير بواسطة: mouh ait mbark

class OfflineNlpTutorEngine {
  /// تحليل مدخلات المستخدم واستخراج القصد والتصحيح النحوي والرد التعليمي
  static NlpAnalysisResult processUserInput({
    required String text,
    required String activeScenarioId, // 'airport', 'hotel', 'tech_review', 'football_tactics', 'general_coach'
    required int currentTurn,
  }) {
    final cleanText = text.trim().toLowerCase();

    // 1. فحص الأخطاء النحوية الشائعة (Common Transfer Errors) وتقديم تصحيح لطيف
    final grammarCorrection = _detectGrammarMistakes(cleanText);

    // 2. تحليل القصد وسياق السيناريو النشط
    final scenarioResponse = _generateScenarioResponse(
      cleanText: cleanText,
      scenarioId: activeScenarioId,
      turn: currentTurn,
    );

    return NlpAnalysisResult(
      responseTextEn: scenarioResponse.replyEn,
      responseTextAr: scenarioResponse.replyAr,
      detectedIntent: scenarioResponse.intent,
      grammarCorrectionAr: grammarCorrection?.explanationAr,
      correctedSentenceEn: grammarCorrection?.correctedSentenceEn,
      quickSuggestionsEn: scenarioResponse.suggestionsEn,
      encouragementAr: scenarioResponse.encouragementAr,
    );
  }

  /// كاشف الأخطاء النحوية القائم على القواعد (Rule-Based Pattern Matcher)
  static GrammarCorrection? _detectGrammarMistakes(String input) {
    // خطأ 1: استخدام have للتعبير عن العمر (I have 25 years بدلاً من I am 25)
    if (RegExp(r'\bi have \d+ years\b').hasMatch(input)) {
      return GrammarCorrection(
        correctedSentenceEn: input.replaceAllMapped(
          RegExp(r'\bi have (\d+) years\b'),
          (m) => 'I am ${m[1]} years old',
        ),
        explanationAr: 'في الإنجليزية نستخدم فعل الكينونة (am/is/are) للتعبير عن السن وليس فعل الملكية (have).',
      );
    }

    // خطأ 2: استخدام he don't بدلاً من he doesn't
    if (RegExp(r'\b(he|she|it) don\'?t\b').hasMatch(input)) {
      return GrammarCorrection(
        correctedSentenceEn: input.replaceAll(RegExp(r'\bdon\'?t\b'), "doesn't"),
        explanationAr: 'مع الضمائر المفردة الغائبة (he, she, it) نستخدم (doesn\'t) في صيغة النفي بالمضارع البسيط.',
      );
    }

    // خطأ 3: استخدام can to do بدلاً من can do
    if (RegExp(r'\bcan to \w+\b').hasMatch(input)) {
      return GrammarCorrection(
        correctedSentenceEn: input.replaceAll(RegExp(r'\bcan to\b'), 'can'),
        explanationAr: 'الأفعال الناقصة مثل (can/could/should) يأتي بعدها الفعل المجرد مباشرة دون حرف الجر (to).',
      );
    }

    // خطأ 4: i look forward to hear بدلاً من hearing
    if (RegExp(r'\blook forward to hear\b').hasMatch(input)) {
      return GrammarCorrection(
        correctedSentenceEn: input.replaceAll('look forward to hear', 'look forward to hearing'),
        explanationAr: 'التعبير الاصطلاحي (look forward to) يتبعه دائماً اسم أو فعل بصيغة (ing).',
      );
    }

    // خطأ 5: I am agree بدلاً من I agree
    if (RegExp(r'\bi am agree\b').hasMatch(input)) {
      return GrammarCorrection(
        correctedSentenceEn: input.replaceAll(RegExp(r'\bi am agree\b'), 'I agree'),
        explanationAr: 'كلمة agree فعل تام في حد ذاتها، لذا نقول "I agree" مباشرة دون فعل الكينونة am.',
      );
    }

    // خطأ 6: people is بدلاً من people are
    if (RegExp(r'\bpeople is\b').hasMatch(input)) {
      return GrammarCorrection(
        correctedSentenceEn: input.replaceAll(RegExp(r'\bpeople is\b'), 'people are'),
        explanationAr: 'كلمة people اسم جمع شاذ، لذلك تأخذ فعل الجمع (are) بدلاً من (is).',
      );
    }

    // خطأ 7: informations / advices (جمع أسماء غير معدودة)
    if (RegExp(r'\b(informations|advices)\b').hasMatch(input)) {
      return GrammarCorrection(
        correctedSentenceEn: input.replaceAll('informations', 'information').replaceAll('advices', 'advice'),
        explanationAr: 'الكلمتان information و advice اسمان غير معدودين (Uncountable)، ولا يجمعان بإضافة s.',
      );
    }

    // خطأ 8: he/she go بدلاً من goes
    if (RegExp(r'\b(he|she) go to\b').hasMatch(input)) {
      return GrammarCorrection(
        correctedSentenceEn: input.replaceAll(RegExp(r'\bgo to\b'), 'goes to'),
        explanationAr: 'مع الضمائر المفردة الغائبة (He/She) في المضارع البسيط، يضاف es للفعل go.',
      );
    }

    return null;
  }

  /// توليد الرد التعليمي بناءً على سياق السيناريو والكلمات المفتاحية
  static _InternalReply _generateScenarioResponse({
    required String cleanText,
    required String scenarioId,
    required int turn,
  }) {
    switch (scenarioId) {
      // ------------------------------------------------------------------
      // السيناريو 1: في المطار (Airport Check-in & Gate)
      // ------------------------------------------------------------------
      case 'airport':
        if (cleanText.contains('passport') || cleanText.contains('ticket') || cleanText.contains('here')) {
          return _InternalReply(
            intent: 'provide_documents',
            replyEn: 'Thank you! Your passport is verified. Do you have any luggage to check into the hold?',
            replyAr: 'شكراً لك! تم التحقق من جواز سفرك. هل لديك أي حقائب ترغب في شحنها داخل باطن الطائرة؟',
            encouragementAr: 'بداية ممتازة وتواصل واثق!',
            suggestionsEn: [
              'Just this one suitcase, and one carry-on bag.',
              'No luggage, only a small backpack.',
              'Is my carry-on bag within the weight limit?',
            ],
          );
        } else if (cleanText.contains('window') || cleanText.contains('aisle') || cleanText.contains('seat')) {
          return _InternalReply(
            intent: 'seat_request',
            replyEn: 'Certainly! I have assigned you seat 14A by the window. Here is your boarding pass. Gate 22 opens in 45 minutes.',
            replyAr: 'بكل سرور! حجزت لك المقعد 14A بجوار النافذة. تفضل بطاقة الصعود. تفتح البوابة 22 بعد 45 دقيقة.',
            encouragementAr: 'استخدام رائع لطلب التفضيل!',
            suggestionsEn: [
              'Where is the security check area?',
              'Thank you so much! Have a great day.',
              'Is the flight on schedule?',
            ],
          );
        } else if (cleanText.contains('gate') || cleanText.contains('security') || cleanText.contains('where')) {
          return _InternalReply(
            intent: 'directions_request',
            replyEn: 'Security checkpoint is straight ahead on your right. Once through, gate 22 is a two-minute walk.',
            replyAr: 'نقطة التفتيش الأمني أمامك مباشرة على اليمين. بعد اجتيازها، تبعد البوابة 22 دقيقتين سيراً.',
            encouragementAr: 'سؤال واضح ومباشر!',
            suggestionsEn: [
              'Thank you for your assistance!',
              'Have a wonderful day.',
              'Is there a coffee shop near the gate?',
            ],
          );
        }
        return _InternalReply(
          intent: 'airport_greeting',
          replyEn: 'Good morning! Welcome to the airline check-in counter. May I please see your passport and booking reference?',
          replyAr: 'صباح الخير! مرحباً بك في مكتب تسجيل الرحلات. هل يمكنني رؤية جواز سفرك ورمز الحجز؟',
          encouragementAr: 'أنت في محاكاة واقعية لمطار دولي.',
          suggestionsEn: [
            'Good morning! Here is my passport and e-ticket.',
            'I would like to check in for my flight to London, please.',
            'Can I request a window seat, please?',
          ],
        );

      // ------------------------------------------------------------------
      // السيناريو 2: في الفندق (Hotel Reception & Services)
      // ------------------------------------------------------------------
      case 'hotel':
        if (cleanText.contains('reservation') || cleanText.contains('name') || cleanText.contains('book')) {
          return _InternalReply(
            intent: 'hotel_booking_found',
            replyEn: 'Yes, I found your reservation for a deluxe room. Could you please sign the registration card?',
            replyAr: 'نعم، وجدت حجزك لغرفة ديلوكس. هل يمكنك التوقيع على بطاقة التسجيل من فضلك؟',
            encouragementAr: 'صياغة ممتازة لتأكيد الحجز.',
            suggestionsEn: [
              'Sure! Is breakfast included in my booking?',
              'What time is check-out tomorrow?',
              'Could I have the Wi-Fi password, please?',
            ],
          );
        } else if (cleanText.contains('breakfast') || cleanText.contains('food') || cleanText.contains('wifi')) {
          return _InternalReply(
            intent: 'amenities_inquiry',
            replyEn: 'Breakfast is complimentary from 7:00 to 10:30 AM in the terrace hall. The Wi-Fi is free with no password.',
            replyAr: 'الإفطار مجاني من 7:00 حتى 10:30 صباحاً في قاعة التراس. الواي فاي مجاني دون كلمة مرور.',
            encouragementAr: 'سؤال ضروري في كل فندق!',
            suggestionsEn: [
              'What floor is my room on?',
              'Can you arrange an airport shuttle for tomorrow morning?',
              'Thank you for the warm hospitality!',
            ],
          );
        }
        return _InternalReply(
          intent: 'hotel_welcome',
          replyEn: 'Welcome to Grand Plaza Hotel! How may I assist you with your stay today?',
          replyAr: 'أهلاً بك في فندق غراند بلازا! كيف يمكنني مساعدتك في إقامتك اليوم؟',
          encouragementAr: 'أنت في مكتب الاستقبال الرئيسي.',
          suggestionsEn: [
            'Hello! I have a reservation under the name Tariq.',
            'Do you have any available rooms for two nights?',
            'What time does check-in start?',
          ],
        );

      // ------------------------------------------------------------------
      // السيناريو 3: مراجعة الكود والبرمجة (Tech Code Review)
      // ------------------------------------------------------------------
      case 'tech_review':
        if (cleanText.contains('bug') || cleanText.contains('null') || cleanText.contains('fix') || cleanText.contains('error')) {
          return _InternalReply(
            intent: 'bug_discussion',
            replyEn: 'Good catch! Adding a null check prevented a runtime crash. Did you also add a unit test for this case?',
            replyAr: 'ملاحظة ممتازة! إضافة فحص القيمة الفارغة منعت انهيار البرنامج. هل أضفت أيضاً اختبار وحدة لهذه الحالة؟',
            encouragementAr: 'مصطلحات هندسية رفيعة!',
            suggestionsEn: [
              'Yes, all unit tests passed with 100% code coverage.',
              'I pushed the commit and created a pull request.',
              'What do you think about refactoring this function?',
            ],
          );
        }
        return _InternalReply(
          intent: 'tech_greeting',
          replyEn: 'Hey there! I just reviewed your latest pull request on GitHub. Would you like to discuss the API architecture?',
          replyAr: 'مرحباً! لقد راجعت للتو طلب السحب الأخير الخاص بك على غيت هاب. هل ترغب بمناقشة معمارية الـ API؟',
          encouragementAr: 'حوار واقعي بين مهندسي برمجيات.',
          suggestionsEn: [
            'Yes, I refactored the database query to reduce latency.',
            'Did you notice any syntax errors in the controller?',
            'The CI/CD pipeline deployed the changes to staging.',
          ],
        );

      // ------------------------------------------------------------------
      // السيناريو 4: تكتيك كرة القدم (Football Tactics)
      // ------------------------------------------------------------------
      case 'football_tactics':
        if (cleanText.contains('press') || cleanText.contains('counter') || cleanText.contains('space') || cleanText.contains('goal')) {
          return _InternalReply(
            intent: 'tactical_discussion',
            replyEn: 'Spot on! If we maintain high pressing, we will force their center-backs into costly turnovers.',
            replyAr: 'أصبت كبد الحقيقة! إذا واصلنا الضغط العالي سنجبر قلبي دفاعهم على ارتكاب أخطاء وفقدان الاستحواذ.',
            encouragementAr: 'تحليل تكتيكي كروي دقيق!',
            suggestionsEn: [
              'We should exploit the space behind their high defensive line.',
              'Our striker scored an absolute screamer in the top corner!',
              'Let us keep a clean sheet and secure the three points.',
            ],
          );
        }
        return _InternalReply(
          intent: 'football_briefing',
          replyEn: 'Coach here! Halftime tactical briefing: we are dominating possession, but need sharper finishing. What is your take?',
          replyAr: 'المدرب معك! توجيهات تكتيكية بين الشوطين: نحن نسيطر على الاستحواذ لكن نحتاج إنهاءً أدق للهجمات. ما رأيك؟',
          encouragementAr: 'أنت في غرفة الملابس التكتيكية.',
          suggestionsEn: [
            'We need to increase our counter-pressing on their midfield.',
            'Their full-back is tired, so let us attack the left flank.',
            'Let us bring on a substitute striker for more speed.',
          ],
        );

      // ------------------------------------------------------------------
      // السيناريو 5: المدرب اللغوي العام (General English Coach)
      // ------------------------------------------------------------------
      default:
        return _InternalReply(
          intent: 'coach_conversation',
          replyEn: 'Hello! I am your offline language practice partner. Tell me about your day or ask me about any English phrase.',
          replyAr: 'مرحباً! أنا شريكك المحلي لممارسة الإنجليزية دون إنترنت. أخبرني عن يومك أو اسألني عن أي عبارة ترغب بإتقانها.',
          encouragementAr: 'المحادثة الحرة تبني الطلاقة والجرأة.',
          suggestionsEn: [
            'How can I improve my English speaking confidence?',
            'What is the difference between "arrive in" and "arrive at"?',
            'Could we practice ordering food at an English café?',
          ],
        );
    }
  }
}

class NlpAnalysisResult {
  final String responseTextEn;
  final String responseTextAr;
  final String detectedIntent;
  final String? grammarCorrectionAr;
  final String? correctedSentenceEn;
  final List<String> quickSuggestionsEn;
  final String encouragementAr;

  const NlpAnalysisResult({
    required this.responseTextEn,
    required this.responseTextAr,
    required this.detectedIntent,
    this.grammarCorrectionAr,
    this.correctedSentenceEn,
    required this.quickSuggestionsEn,
    required this.encouragementAr,
  });
}

class GrammarCorrection {
  final String correctedSentenceEn;
  final String explanationAr;

  const GrammarCorrection({
    required this.correctedSentenceEn,
    required this.explanationAr,
  });
}

class _InternalReply {
  final String intent;
  final String replyEn;
  final String replyAr;
  final String encouragementAr;
  final List<String> suggestionsEn;

  const _InternalReply({
    required this.intent,
    required this.replyEn,
    required this.replyAr,
    required this.encouragementAr,
    required this.suggestionsEn,
  });
}
