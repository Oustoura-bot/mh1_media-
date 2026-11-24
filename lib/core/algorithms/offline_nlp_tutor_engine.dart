/// معالج اللغة الطبيعية المحلي القائم على القواعد (Rule-Based Offline NLP Engine)
/// يعمل بدون إنترنت 100% لتقديم تصحيحات لغوية لطيفة وردود تعليمية فورية
/// ضمن سيناريوهات الحياة اليومية والهوايات داخل التطبيق.
class OfflineNlpTutorEngine {
  /// تحليل مدخلات المستخدم واستخراج القصد والتصحيح النحوي اللطيف وأفضل عبارة مقترحة
  static NlpAnalysisResult processUserInput({
    required String text,
    required String activeScenarioId,
    required int currentTurn,
    String cefrLevel = 'A1',
    List<String> recentReplies = const [],
  }) {
    final originalText = text.trim();
    final cleanText = originalText.toLowerCase();

    // 1. فحص الأخطاء النحوية الشائعة وتقديم تصحيح لطيف
    final grammarCorrection = _detectGrammarMistakes(originalText);

    // 2. تحليل القصد وسياق السيناريو النشط
    var scenarioResponse = _generateScenarioResponse(
      cleanText: cleanText,
      scenarioId: activeScenarioId,
      turn: currentTurn,
    );

    // 3. منع تكرار الرد نفسه حرفياً عند إرسال رسائل متتابعة
    if (recentReplies.contains(scenarioResponse.replyEn)) {
      scenarioResponse = _buildNonRepetitiveVariation(
        scenarioResponse: scenarioResponse,
        turn: currentTurn,
      );
    }

    final levelHint = _cefrGuidanceSuffix(cefrLevel);

    return NlpAnalysisResult(
      responseTextEn: scenarioResponse.replyEn,
      responseTextAr: scenarioResponse.replyAr,
      detectedIntent: scenarioResponse.intent,
      grammarCorrectionAr: grammarCorrection?.explanationAr,
      correctedSentenceEn: grammarCorrection?.correctedSentenceEn,
      quickSuggestionsEn: scenarioResponse.suggestionsEn,
      encouragementAr: '${scenarioResponse.encouragementAr} $levelHint'.trim(),
      bestPhraseEn: scenarioResponse.bestPhraseEn,
      bestPhraseAr: scenarioResponse.bestPhraseAr,
    );
  }

  static _InternalReply _buildNonRepetitiveVariation({
    required _InternalReply scenarioResponse,
    required int turn,
  }) {
    const followUps = [
      'Great follow-up! Could you add one more detail about what you prefer next?',
      'That sounds very natural! How would you answer if the situation required a follow-up question?',
      'Nice phrasing! Try using a polite follow-up question to keep the conversation flowing.',
    ];
    const followUpsAr = [
      'متابعة رائعة! هل يمكنك إضافة تفصيل إضافي لما تفضله في الخطوة التالية؟',
      'تعبير طبيعي جداً! كيف سترد إذا تطلب الموقف سؤال متابعة؟',
      'صياغة جميلة! جرّب طرح سؤال متابعة مهذب لاستمرار المحادثة.',
    ];
    final idx = turn.abs() % followUps.length;
    return _InternalReply(
      intent: '${scenarioResponse.intent}_turn_$turn',
      replyEn: followUps[idx],
      replyAr: followUpsAr[idx],
      encouragementAr: scenarioResponse.encouragementAr,
      bestPhraseEn: scenarioResponse.bestPhraseEn,
      bestPhraseAr: scenarioResponse.bestPhraseAr,
      suggestionsEn: scenarioResponse.suggestionsEn,
    );
  }

  static String _cefrGuidanceSuffix(String cefrLevel) {
    final normalized = cefrLevel.toUpperCase();
    if (normalized == 'PRE-A1' || normalized == 'A1') {
      return '(مناسب لمستوى $normalized: جمل قصيرة وواضحة)';
    }
    if (normalized == 'A2') {
      return '(مناسب لمستوى A2: ركّز على الربط السلس والأسئلة المهذبة)';
    }
    return '(مناسب لمستوى $normalized: استخدم تعابير طبيعية وأكثر تفصيلاً)';
  }

  /// كاشف الأخطاء النحوية القائم على القواعد (Rule-Based Pattern Matcher)
  static GrammarCorrection? _detectGrammarMistakes(String input) {
    // خطأ 1: استخدام have للتعبير عن العمر (I have 25 years بدلاً من I am 25 years old)
    final ageRegex = RegExp(r'\bi have (\d+) years\b', caseSensitive: false);
    if (ageRegex.hasMatch(input)) {
      return GrammarCorrection(
        correctedSentenceEn: input.replaceAllMapped(
          ageRegex,
          (m) => 'I am ${m[1]} years old',
        ),
        explanationAr:
            'في الإنجليزية نستخدم فعل الكينونة (am/is/are) للتعبير عن السن وليس فعل الملكية (have).',
      );
    }

    // خطأ 2: استخدام he/she/it don't بدلاً من doesn't
    final doesntRegex = RegExp(r"\b(he|she|it)\s+don'?t\b", caseSensitive: false);
    if (doesntRegex.hasMatch(input)) {
      return GrammarCorrection(
        correctedSentenceEn: input.replaceAllMapped(
          doesntRegex,
          (m) => "${m[1]} doesn't",
        ),
        explanationAr:
            "مع الضمائر المفردة الغائبة (he, she, it) نستخدم (doesn't) في صيغة النفي بالمضارع البسيط.",
      );
    }

    // خطأ 3: استخدام can to do بدلاً من can do
    final canToRegex = RegExp(r'\b(can|could|should|must|will)\s+to\s+(\w+)\b', caseSensitive: false);
    if (canToRegex.hasMatch(input)) {
      return GrammarCorrection(
        correctedSentenceEn: input.replaceAllMapped(
          canToRegex,
          (m) => '${m[1]} ${m[2]}',
        ),
        explanationAr:
            'الأفعال الناقصة مثل (can/could/should) يأتي بعدها الفعل المجرد مباشرة دون حرف الجر (to).',
      );
    }

    // خطأ 4: look forward to hear بدلاً من hearing
    final lookForwardRegex = RegExp(r'\blook forward to hear\b', caseSensitive: false);
    if (lookForwardRegex.hasMatch(input)) {
      return GrammarCorrection(
        correctedSentenceEn: input.replaceAll(lookForwardRegex, 'look forward to hearing'),
        explanationAr:
            'التعبير الاصطلاحي (look forward to) يتبعه دائماً اسم أو فعل بصيغة (ing).',
      );
    }

    // خطأ 5: I am agree بدلاً من I agree
    final agreeRegex = RegExp(r'\bi\s+am\s+agree\b', caseSensitive: false);
    if (agreeRegex.hasMatch(input)) {
      return GrammarCorrection(
        correctedSentenceEn: input.replaceAll(agreeRegex, 'I agree'),
        explanationAr:
            'كلمة agree فعل تام في حد ذاتها، لذا نقول "I agree" مباشرة دون فعل الكينونة am.',
      );
    }

    // خطأ 6: people is بدلاً من people are
    final peopleRegex = RegExp(r'\bpeople\s+is\b', caseSensitive: false);
    if (peopleRegex.hasMatch(input)) {
      return GrammarCorrection(
        correctedSentenceEn: input.replaceAll(peopleRegex, 'people are'),
        explanationAr:
            'كلمة people اسم جمع، لذلك تأخذ فعل الجمع (are) بدلاً من (is).',
      );
    }

    // خطأ 7: informations / advices (جمع أسماء غير معدودة)
    final uncountableRegex = RegExp(r'\b(informations|advices)\b', caseSensitive: false);
    if (uncountableRegex.hasMatch(input)) {
      return GrammarCorrection(
        correctedSentenceEn: input
            .replaceAll(RegExp(r'\binformations\b', caseSensitive: false), 'information')
            .replaceAll(RegExp(r'\badvices\b', caseSensitive: false), 'advice'),
        explanationAr:
            'الكلمتان information و advice اسمان غير معدودين (Uncountable)، ولا يجمعان بإضافة s.',
      );
    }

    // خطأ 8: he/she/it go بدلاً من goes (يحافظ على الحرف الكبير الأول مثل He)
    final heGoRegex = RegExp(r'\b(he|she|it)\s+go\b', caseSensitive: false);
    if (heGoRegex.hasMatch(input)) {
      return GrammarCorrection(
        correctedSentenceEn: input.replaceAllMapped(
          heGoRegex,
          (m) => '${m[1]} goes',
        ),
        explanationAr:
            'مع الضمائر المفردة الغائبة (He/She/It) في المضارع البسيط، يأخذ الفعل go اللاحقة es ليصبح goes.',
      );
    }

    // خطأ 9: I very like بدلاً من I really like
    final veryLikeRegex = RegExp(r'\bvery\s+like\b', caseSensitive: false);
    if (veryLikeRegex.hasMatch(input)) {
      return GrammarCorrection(
        correctedSentenceEn: input.replaceAll(veryLikeRegex, 'really like'),
        explanationAr:
            'لتقوية الأفعال مثل like نستخدم (really) أو (very much) في نهاية الجملة بدلاً من very قبل الفعل.',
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
      // 1. السفر والمطار (Airport / Travel)
      // ------------------------------------------------------------------
      case 'airport':
      case 'travel':
        if (cleanText.contains('passport') || cleanText.contains('ticket') || cleanText.contains('here')) {
          return const _InternalReply(
            intent: 'provide_documents',
            replyEn:
                'Thank you! Your passport is verified. Do you have any luggage to check into the hold?',
            replyAr:
                'شكراً لك! تم التحقق من جواز سفرك. هل لديك أي حقائب ترغب في شحنها؟',
            encouragementAr: 'تواصل واضح وبداية ممتازة!',
            bestPhraseEn: 'I have one suitcase to check in and one carry-on bag.',
            bestPhraseAr: 'عبارة احترافية لوصف حقائبك عند موظف الطيران.',
            suggestionsEn: [
              'Just this one suitcase, and one carry-on bag.',
              'No luggage, only a small backpack.',
              'Can I request a window seat, please?',
            ],
          );
        } else if (cleanText.contains('window') || cleanText.contains('aisle') || cleanText.contains('seat')) {
          return const _InternalReply(
            intent: 'seat_request',
            replyEn:
                'Certainly! I have assigned you seat 14A by the window. Here is your boarding pass. Gate 22 opens in 45 minutes.',
            replyAr:
                'بكل سرور! خصصت لك المقعد 14A بجانب النافذة. تفضل بطاقة الصعود. البوابة 22 تفتح خلال 45 دقيقة.',
            encouragementAr: 'طلب مهذب وصياغة ممتازة!',
            bestPhraseEn: 'Could you tell me where the security checkpoint is?',
            bestPhraseAr: 'طريقة مهذبة للسؤال عن موقع التفتيش الأمني.',
            suggestionsEn: [
              'Where is the security check area?',
              'Thank you so much! Have a great day.',
              'Is the flight on schedule?',
            ],
          );
        } else if (cleanText.contains('gate') || cleanText.contains('security') || cleanText.contains('where')) {
          return const _InternalReply(
            intent: 'directions_request',
            replyEn:
                'Security checkpoint is straight ahead on your right. Once through, gate 22 is a two-minute walk.',
            replyAr:
                'نقطة التفتيش الأمني أمامك مباشرة على اليمين. بعد اجتيازها، البوابة 22 على بعد دقيقتين سيراً.',
            encouragementAr: 'سؤال مباشر ومفيد في المطار!',
            bestPhraseEn: 'Thank you for your assistance!',
            bestPhraseAr: 'عبارة شكر أنيقة لموظفي الخدمة.',
            suggestionsEn: [
              'Thank you for your assistance!',
              'Is there a coffee shop near the gate?',
              'What time does boarding start?',
            ],
          );
        }
        return const _InternalReply(
          intent: 'airport_greeting',
          replyEn:
              'Good morning! Welcome to the airline check-in counter. May I please see your passport and booking reference?',
          replyAr:
              'صباح الخير! مرحباً بك في مكتب تسجيل الرحلات. هل يمكنني رؤية جواز سفرك ومرجع الحجز؟',
          encouragementAr: 'أنت الآن في محاكاة واقعية لمطار دولي.',
          bestPhraseEn: 'Good morning! Here is my passport and e-ticket.',
          bestPhraseAr: 'رد طبيعي ومؤدب عند الوصول لمكتب التسجيل.',
          suggestionsEn: [
            'Good morning! Here is my passport and e-ticket.',
            'I would like to check in for my flight to London, please.',
            'Can I request a window seat, please?',
          ],
        );

      // ------------------------------------------------------------------
      // 2. الفندق والإقامة (Hotel Reception)
      // ------------------------------------------------------------------
      case 'hotel':
        if ((cleanText.contains('reservation') || cleanText.contains('name') || cleanText.contains('book')) &&
            !cleanText.contains('breakfast') &&
            !cleanText.contains('wifi') &&
            !cleanText.contains('check-out')) {
          return const _InternalReply(
            intent: 'hotel_booking_found',
            replyEn:
                'Yes, I found your reservation for a deluxe room. Could you please sign the registration card?',
            replyAr:
                'نعم، وجدت حجزك لغرفة ديلوكس. هل يمكنك التوقيع على بطاقة التسجيل من فضلك؟',
            encouragementAr: 'صياغة ممتازة لتأكيد الحجز الفندقي.',
            bestPhraseEn: 'Is breakfast included in my booking?',
            bestPhraseAr: 'سؤال مهم للتحقق من الخدمات المشمولة في الإقامة.',
            suggestionsEn: [
              'Sure! Is breakfast included in my booking?',
              'What time is check-out tomorrow?',
              'Could I have the Wi-Fi password, please?',
            ],
          );
        } else if (cleanText.contains('breakfast') || cleanText.contains('wifi') || cleanText.contains('check-out')) {
          return const _InternalReply(
            intent: 'amenities_inquiry',
            replyEn:
                'Breakfast is complimentary from 7:00 to 10:30 AM in the terrace hall. The Wi-Fi password is on your key card folder.',
            replyAr:
                'الإفطار مجاني من 7:00 إلى 10:30 صباحاً في قاعة التراس. كلمة مرور الواي فاي مدونة على غلاف بطاقة الغرفة.',
            encouragementAr: 'سؤال عملي رائع!',
            bestPhraseEn: 'Thank you for the warm hospitality!',
            bestPhraseAr: 'عبارة شكر رائعة للاستقبال.',
            suggestionsEn: [
              'What floor is my room on?',
              'Can you arrange an airport shuttle for tomorrow?',
              'Thank you for the warm hospitality!',
            ],
          );
        }
        return const _InternalReply(
          intent: 'hotel_welcome',
          replyEn: 'Welcome to Grand Plaza Hotel! How may I assist you with your stay today?',
          replyAr: 'أهلاً بك في فندق غراند بلازا! كيف يمكنني مساعدتك في إقامتك اليوم؟',
          encouragementAr: 'تدرّب على عبارات حجز الفنادق.',
          bestPhraseEn: 'Hello! I have a reservation under my name.',
          bestPhraseAr: 'جملة مباشرة وسهلة عند دخول الفندق.',
          suggestionsEn: [
            'Hello! I have a reservation under the name Tariq.',
            'Do you have any available rooms for two nights?',
            'What time does check-in start?',
          ],
        );

      // ------------------------------------------------------------------
      // 3. المطعم وطلب الطعام (Restaurant / Cooking)
      // ------------------------------------------------------------------
      case 'restaurant':
      case 'cooking':
        if (cleanText.contains('menu') || cleanText.contains('table') || cleanText.contains('seat')) {
          return const _InternalReply(
            intent: 'restaurant_seating',
            replyEn:
                'Right this way! Here is a quiet table by the window, and here are your menus. Would you like something to drink first?',
            replyAr:
                'تفضل من هنا! هذه طاولة هادئة بجانب النافذة، وتفضل قائمة الطعام. هل تود مشروباً أولاً؟',
            encouragementAr: 'بداية سلسة جداً في المطعم!',
            bestPhraseEn: 'Could I have a glass of sparkling water, please?',
            bestPhraseAr: 'طلب مهذب في المطاعم.',
            suggestionsEn: [
              'I would like grilled chicken with rice, please.',
              'What is the chef’s special today?',
              'Just still water for now, thank you.',
            ],
          );
        } else if (cleanText.contains('order') ||
            cleanText.contains('chicken') ||
            cleanText.contains('special') ||
            cleanText.contains('bill') ||
            cleanText.contains('check')) {
          if (cleanText.contains('bill') || cleanText.contains('check')) {
            return const _InternalReply(
              intent: 'request_bill',
              replyEn: 'Certainly! Here is your bill. You can pay by card or cash whenever you are ready.',
              replyAr: 'بكل تأكيد! تفضل الفاتورة. يمكنك الدفع بالبطاقة أو نقداً متى شئت.',
              encouragementAr: 'أنهيت المحادثة في المطعم باحترافية!',
              bestPhraseEn: 'Could we have the bill, please?',
              bestPhraseAr: 'الطريقة الأشهر والألطف لطلب الحساب.',
              suggestionsEn: [
                'I will pay by credit card, please.',
                'Everything was delicious, thank you!',
                'Keep the change.',
              ],
            );
          }
          return const _InternalReply(
            intent: 'food_order',
            replyEn:
                'Excellent choice! Your order will be ready in about 15 minutes. Do you have any food allergies we should know about?',
            replyAr:
                'اختيار ممتاز! سيكون طلبك جاهزاً خلال 15 دقيقة تقريباً. هل لديك أي حساسية تجاه مكونات معينة؟',
            encouragementAr: 'طلب واضح وصحيح نحوياً!',
            bestPhraseEn: 'Could we have the bill, please?',
            bestPhraseAr: 'للطلب عند الانتهاء من الأكل.',
            suggestionsEn: [
              'No allergies, thank you.',
              'Could we have the bill, please?',
              'Can I have extra sauce on the side?',
            ],
          );
        }
        return const _InternalReply(
          intent: 'restaurant_greeting',
          replyEn: 'Good evening! Welcome to Olive Garden Bistro. A table for one or two?',
          replyAr: 'مساء الخير! أهلاً بكم في مطعم أوليف غاردن. هل الطاولة لشخص واحد أم لاثنين؟',
          encouragementAr: 'أنت تتدرب الآن على محادثة مطعم حقيقية.',
          bestPhraseEn: 'A table for two, please. Could we see the menu?',
          bestPhraseAr: 'جملة عملية لحجز طاولة وطلب القائمة.',
          suggestionsEn: [
            'A table for two, please. Could we see the menu?',
            'Do you have any vegetarian dishes?',
            'I would like to order the chef’s special.',
          ],
        );

      // ------------------------------------------------------------------
      // 4. التسوق والمتاجر (Shopping)
      // ------------------------------------------------------------------
      case 'shopping':
        if (cleanText.contains('size') || cleanText.contains('try') || cleanText.contains('fit')) {
          return const _InternalReply(
            intent: 'fitting_room',
            replyEn: 'Of course! We have medium and large in stock. The fitting rooms are right at the back.',
            replyAr: 'بالطبع! لدينا المقاس المتوسط والكبير متوفران. غرف القياس في نهاية المتجر.',
            encouragementAr: 'سؤال دقيق ومستخدم يومياً عند التسوق!',
            bestPhraseEn: 'Does this come in another color?',
            bestPhraseAr: 'عبارة رائعة للسؤال عن الألوان المتاحة.',
            suggestionsEn: [
              'How much does this jacket cost?',
              'Does this come in dark blue?',
              'I will take this one, please.',
            ],
          );
        } else if (cleanText.contains('price') || cleanText.contains('much') || cleanText.contains('cost') || cleanText.contains('discount')) {
          return const _InternalReply(
            intent: 'price_inquiry',
            replyEn: 'It is 45 dollars, and today there is a 20% weekend discount at checkout. Would you like to pay by card?',
            replyAr: 'سعرها 45 دولاراً، واليوم يوجد خصم 20% عند الدفع. هل تفضل الدفع بالبطاقة؟',
            encouragementAr: 'ممتاز! تعرف الآن كيف تسأل عن السعر والخصم.',
            bestPhraseEn: 'Could I have a receipt, please?',
            bestPhraseAr: 'لطلب فاتورة الشراء عند المحاسبة.',
            suggestionsEn: [
              'Yes, I will pay by card. Could I have a receipt?',
              'Can I return it if it does not fit?',
              'Thank you for your help!',
            ],
          );
        }
        return const _InternalReply(
          intent: 'shopping_greeting',
          replyEn: 'Hello and welcome! Are you looking for anything specific today, or just browsing?',
          replyAr: 'مرحباً بك! هل تبحث عن شيء محدد اليوم أم تتصفح فقط؟',
          encouragementAr: 'تدرّب على عبارات التسوق بثقة.',
          bestPhraseEn: 'I am looking for a jacket in medium size.',
          bestPhraseAr: 'عبارة واضحة لتحديد المنتج والمقاس.',
          suggestionsEn: [
            'I am looking for a casual jacket in medium size.',
            'Just browsing, thank you!',
            'How much is this shirt?',
          ],
        );

      // ------------------------------------------------------------------
      // 5. العمل والمقابلات (Business & Work)
      // ------------------------------------------------------------------
      case 'business':
      case 'work':
        if (cleanText.contains('experience') || cleanText.contains('project') || cleanText.contains('team')) {
          return const _InternalReply(
            intent: 'work_experience',
            replyEn:
                'Impressive background! How do you usually handle tight deadlines when collaborating with a remote team?',
            replyAr:
                'خبرة رائعة! كيف تتعامل عادة مع المواعيد النهائية الضيقة عند العمل مع فريق عن بُعد؟',
            encouragementAr: 'إجابة مهنية واثقة جداً!',
            bestPhraseEn: 'I prioritize critical tasks and communicate clearly with my team.',
            bestPhraseAr: 'صياغة احترافية جداً لمقابلات العمل.',
            suggestionsEn: [
              'I prioritize tasks and communicate daily progress.',
              'I break large goals into clear milestones.',
              'Could you tell me more about the team culture?',
            ],
          );
        }
        return const _InternalReply(
          intent: 'business_greeting',
          replyEn:
              'Good morning! Thank you for joining this interview. Could you briefly introduce yourself and your work experience?',
          replyAr:
              'صباح الخير! شكراً لحضورك هذه المقابلة. هل يمكنك تقديم نفسك بإيجاز وذكر خبرتك العملية؟',
          encouragementAr: 'أنت في محاكاة مقابلة عمل باللغة الإنجليزية.',
          bestPhraseEn: 'I have three years of experience working on mobile applications.',
          bestPhraseAr: 'صياغة موجزة وقوية للتعريف بخبرتك.',
          suggestionsEn: [
            'I have three years of experience leading project teams.',
            'I enjoy solving practical problems and learning fast.',
            'What are the key priorities for this role?',
          ],
        );

      // ------------------------------------------------------------------
      // 5ب. الدراسة والجامعة (Study & Campus)
      // ------------------------------------------------------------------
      case 'study':
        if (cleanText.contains('exam') || cleanText.contains('assignment') || cleanText.contains('deadline') || cleanText.contains('paper')) {
          return const _InternalReply(
            intent: 'study_deadline',
            replyEn:
                'The research paper is due next Thursday at 5 PM. Make sure to include at least three academic references.',
            replyAr:
                'موعد تسليم البحث يوم الخميس القادم الساعة 5 مساءً. تأكد من تضمين ثلاثة مراجع علمية على الأقل.',
            encouragementAr: 'سؤال أكاديمي واضح ومنظم!',
            bestPhraseEn: 'Could you recommend a good reference for this topic?',
            bestPhraseAr: 'عبارة أكاديمية مهذبة لطلب مصادر دراسية.',
            suggestionsEn: [
              'Could you clarify the structure of the paper?',
              'Thank you! I will start the draft tonight.',
              'Is there a study group I can join?',
            ],
          );
        }
        return const _InternalReply(
          intent: 'study_greeting',
          replyEn: 'Hello! Welcome to the academic advising center. Which course or assignment are you working on today?',
          replyAr: 'مرحباً بك في مركز الإرشاد الأكاديمي. ما المادة أو البحث الذي تعمل عليه اليوم؟',
          encouragementAr: 'أنت تتدرب على الإنجليزية الأكاديمية والدراسية.',
          bestPhraseEn: 'I am studying computer science and preparing for an exam.',
          bestPhraseAr: 'جملة واضحة للتعريف بتخصصك الدراسي.',
          suggestionsEn: [
            'I am studying computer science at university.',
            'When is the deadline for the assignment?',
            'Could you recommend extra practice materials?',
          ],
        );

      // ------------------------------------------------------------------
      // 5ج. الصحة والطبيب (Health & Doctor)
      // ------------------------------------------------------------------
      case 'health':
      case 'doctor':
        if (cleanText.contains('headache') || cleanText.contains('pain') || cleanText.contains('fever') || cleanText.contains('throat')) {
          return const _InternalReply(
            intent: 'health_symptoms',
            replyEn:
                'I understand. Have you been taking any medication, and do you have a fever?',
            replyAr:
                'أتفهم ذلك. هل تناولت أي دواء، وهل تعاني من ارتفاع في الحرارة؟',
            encouragementAr: 'وصف واضح ودقيق للأعراض!',
            bestPhraseEn: 'I have had a mild headache since yesterday morning.',
            bestPhraseAr: 'وصف طبي دقيق لمدة الأعراض.',
            suggestionsEn: [
              'No fever, just a sore throat and fatigue.',
              'How often should I take this medicine?',
              'Should I get some rest for two days?',
            ],
          );
        }
        return const _InternalReply(
          intent: 'health_greeting',
          replyEn: 'Good morning! Please take a seat. How are you feeling today and what symptoms brought you in?',
          replyAr: 'صباح الخير! تفضل بالجلوس. كيف تشعر اليوم وما الأعراض التي دفعتك للزيارة؟',
          encouragementAr: 'محادثة أساسية ومهمة في العيادة الطبية.',
          bestPhraseEn: 'I have had a headache since yesterday.',
          bestPhraseAr: 'طريقة واضحة لشرح حالتك للطبيب.',
          suggestionsEn: [
            'I have a headache and a sore throat.',
            'I would like a general health check-up.',
            'Where is the nearest pharmacy?',
          ],
        );

      // ------------------------------------------------------------------
      // 6. التعارف والحياة اليومية (Introductions / Daily Life)
      // ------------------------------------------------------------------
      case 'introductions':
      case 'daily_life':
        if (cleanText.contains('name') || cleanText.contains('from') || cleanText.contains('nice to meet')) {
          return const _InternalReply(
            intent: 'intro_response',
            replyEn: 'Nice to meet you too! What do you enjoy doing in your free time?',
            replyAr: 'سعيد بلقائك أيضاً! ما الذي تستمتع بفعله في وقت فراغك؟',
            encouragementAr: 'تفاعل اجتماعي دافئ وطبيعي!',
            bestPhraseEn: 'In my free time, I enjoy reading and learning English.',
            bestPhraseAr: 'جملة ممتازة للتحدث عن الهوايات.',
            suggestionsEn: [
              'In my free time, I enjoy watching football and traveling.',
              'I work in technology and love learning new skills.',
              'How long have you lived in this city?',
            ],
          );
        }
        return const _InternalReply(
          intent: 'intro_greeting',
          replyEn: 'Hi there! I do not think we have met before. What is your name and where are you from?',
          replyAr: 'أهلاً! لا أعتقد أننا التقينا من قبل. ما اسمك ومن أين أنت؟',
          encouragementAr: 'التعارف هو أول مفتاح للثقة في التحدث.',
          bestPhraseEn: 'Nice to meet you! My name is Tariq, and I am from Morocco.',
          bestPhraseAr: 'عبارة كلاسيكية رائعة لبداية أي تعارف.',
          suggestionsEn: [
            'Nice to meet you! My name is Tariq.',
            'I am from Casablanca. What do you do for a living?',
            'I am practicing my English conversation skills.',
          ],
        );

      // ------------------------------------------------------------------
      // 7. السؤال عن الاتجاهات (Directions)
      // ------------------------------------------------------------------
      case 'directions':
        if (cleanText.contains('station') || cleanText.contains('museum') || cleanText.contains('far') || cleanText.contains('walk')) {
          return const _InternalReply(
            intent: 'give_directions',
            replyEn:
                'Go straight for two blocks, then turn left at the traffic lights. The station will be right across the street.',
            replyAr:
                'سر للأمام لمسافة شارعين، ثم انعطف يساراً عند إشارة المرور. ستجد المحطة مباشرة في الجهة المقابلة.',
            encouragementAr: 'سؤال واضح ودقيق!',
            bestPhraseEn: 'How many minutes does it take on foot?',
            bestPhraseAr: 'للاستفسار عن وقت المشي المطلوب.',
            suggestionsEn: [
              'How long does it take to walk there?',
              'Got it! Turn left at the lights. Thank you!',
              'Is there a bus stop nearby?',
            ],
          );
        }
        return const _InternalReply(
          intent: 'directions_greeting',
          replyEn: 'Sure, I know this neighborhood well! Where are you trying to get to?',
          replyAr: 'بالتأكيد، أعرف هذا الحي جيداً! إلى أين تحاول الوصول؟',
          encouragementAr: 'تدرب على فهم ووصف الاتجاهات في الشارع.',
          bestPhraseEn: 'Excuse me, could you tell me the way to the train station?',
          bestPhraseAr: 'أكثر عبارة استخداماً للسؤال عن الطريق بأدب.',
          suggestionsEn: [
            'Excuse me, where is the nearest train station?',
            'How far is the National Museum from here?',
            'Can I walk there or should I take a bus?',
          ],
        );

      // ------------------------------------------------------------------
      // 8. مراجعة الكود والبرمجة (Tech Code Review)
      // ------------------------------------------------------------------
      case 'tech_review':
      case 'technology':
        if (cleanText.contains('bug') || cleanText.contains('null') || cleanText.contains('fix') || cleanText.contains('error')) {
          return const _InternalReply(
            intent: 'bug_discussion',
            replyEn:
                'Good catch! Adding a null check prevented a runtime crash. Did you also add a unit test for this case?',
            replyAr:
                'ملاحظة ممتازة! إضافة فحص القيمة الفارغة منعت انهيار البرنامج. هل أضفت أيضاً اختبار وحدة لهذه الحالة؟',
            encouragementAr: 'مصطلحات هندسية رفيعة!',
            bestPhraseEn: 'Yes, all unit tests passed without regressions.',
            bestPhraseAr: 'عبارة احترافية لتأكيد اجتياز الاختبارات.',
            suggestionsEn: [
              'Yes, all unit tests passed cleanly.',
              'I refactored the asynchronous cache logic.',
              'What do you think about simplifying this method?',
            ],
          );
        }
        return const _InternalReply(
          intent: 'tech_greeting',
          replyEn:
              'Hey there! I just reviewed your latest pull request. Would you like to discuss the offline database architecture?',
          replyAr:
              'مرحباً! راجعت للتو طلب التعديل الأخير. هل تود مناقشة معمارية قاعدة البيانات المحلية؟',
          encouragementAr: 'حوار واقعي بين مهندسي برمجيات.',
          bestPhraseEn: 'I fixed the concurrency bug and added offline caching.',
          bestPhraseAr: 'جملة تقنية واضحة لوصف إصلاح الكود.',
          suggestionsEn: [
            'Yes, I fixed the bug with a safe lock transaction.',
            'Did you notice any issues in the controller?',
            'Let us write a unit test for edge cases.',
          ],
        );

      // ------------------------------------------------------------------
      // 9. تكتيك كرة القدم (Football Tactics)
      // ------------------------------------------------------------------
      case 'football_tactics':
      case 'football':
        if (cleanText.contains('press') || cleanText.contains('counter') || cleanText.contains('space') || cleanText.contains('goal')) {
          return const _InternalReply(
            intent: 'tactical_discussion',
            replyEn:
                'Spot on! If we maintain high pressing, we will force their center-backs into costly turnovers.',
            replyAr:
                'تحليل دقيق! إذا واصلنا الضغط العالي سنجبر قلبي دفاعهم على ارتكاب أخطاء وفقدان الاستحواذ.',
            encouragementAr: 'تحليل تكتيكي كروي دقيق!',
            bestPhraseEn: 'We should exploit the space behind their high line.',
            bestPhraseAr: 'عبارة تكتيكية رائعة لوصف استغلال المساحات.',
            suggestionsEn: [
              'We should exploit the space behind their defensive line.',
              'Let us keep a clean sheet and win the three points.',
              'Our midfield needs to control the tempo.',
            ],
          );
        }
        return const _InternalReply(
          intent: 'football_briefing',
          replyEn:
              'Coach here! Halftime tactical briefing: we dominate possession, but need sharper finishing. What is your take?',
          replyAr:
              'المدرب معك! توجيهات بين الشوطين: نحن نسيطر على الاستحواذ لكن نحتاج إنهاءً أدق. ما رأيك؟',
          encouragementAr: 'أنت في نقاش تكتيكي بالإنجليزية.',
          bestPhraseEn: 'We need to press higher and launch quick counter-attacks.',
          bestPhraseAr: 'جملة واضحة لطلب الضغط والمرتدات.',
          suggestionsEn: [
            'We need to increase our counter-pressing on midfield.',
            'Let us attack the space on the left flank.',
            'Let us bring on a fast striker.',
          ],
        );

      // ------------------------------------------------------------------
      // 10. المدرب العام (General Coach)
      // ------------------------------------------------------------------
      default:
        return const _InternalReply(
          intent: 'coach_conversation',
          replyEn:
              'Hello! I am your offline language practice partner. Tell me about your day or ask me about any English phrase.',
          replyAr:
              'مرحباً! أنا شريكك المحلي لممارسة الإنجليزية دون إنترنت. أخبرني عن يومك أو اسألني عن أي عبارة ترغب بإتقانها.',
          encouragementAr: 'المحادثة اليومية تبني الطلاقة والثقة.',
          bestPhraseEn: 'Could you help me practice a natural daily conversation?',
          bestPhraseAr: 'طلب لطيف لبدء التدريب اليومي.',
          suggestionsEn: [
            'How can I improve my English speaking confidence?',
            'What is the difference between "arrive in" and "arrive at"?',
            'Could we practice ordering food at a café?',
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
  final String? bestPhraseEn;
  final String? bestPhraseAr;

  const NlpAnalysisResult({
    required this.responseTextEn,
    required this.responseTextAr,
    required this.detectedIntent,
    this.grammarCorrectionAr,
    this.correctedSentenceEn,
    required this.quickSuggestionsEn,
    required this.encouragementAr,
    this.bestPhraseEn,
    this.bestPhraseAr,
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
  final String? bestPhraseEn;
  final String? bestPhraseAr;
  final List<String> suggestionsEn;

  const _InternalReply({
    required this.intent,
    required this.replyEn,
    required this.replyAr,
    required this.encouragementAr,
    this.bestPhraseEn,
    this.bestPhraseAr,
    required this.suggestionsEn,
  });
}
