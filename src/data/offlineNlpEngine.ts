/**
 * محرك معالجة اللغة الطبيعية المحلي القائم على القواعد (Rule-Based Offline NLP Engine)
 * English Journey 60 - المرحلة 11
 * المطور: mouh ait mbark
 * 
 * مميزات المحرك:
 * 1. 100% Offline (لا استدعاءات خارجية أو مفاتيح API)
 * 2. كشف الأخطاء النحوية وتداخل اللغات (Transfer Errors) مع تصحيح وتفسير بالعربية
 * 3. تحليل القصد السياقي (Contextual Intent Matching) للسيناريوهات التعليمية للهوايات الثلاث
 * 4. توليد اقتراحات ردود سريعة وملاحظات تشجيعية
 */

export interface GrammarCorrection {
  originalInput: string;
  correctedSentenceEn: string;
  explanationAr: string;
  ruleCategory: 'verb_tense' | 'transfer_error' | 'modal_verbs' | 'prepositions' | 'subject_verb_agreement';
}

export interface NlpAnalysisResult {
  responseTextEn: string;
  responseTextAr: string;
  detectedIntent: string;
  grammarCorrection?: GrammarCorrection;
  quickSuggestionsEn: string[];
  encouragementAr: string;
}

export interface ChatScenario {
  id: string;
  titleAr: string;
  titleEn: string;
  category: 'travel' | 'tech' | 'football' | 'general';
  icon: string;
  cefrLevel: string;
  initialPromptEn: string;
  initialPromptAr: string;
  descriptionAr: string;
}

export const availableScenarios: ChatScenario[] = [
  {
    id: 'airport',
    titleAr: 'مكتب تسجيل المطار',
    titleEn: 'Airport Check-in & Gate',
    category: 'travel',
    icon: 'Plane',
    cefrLevel: 'A1 - A2',
    initialPromptEn: 'Good morning! Welcome to the airline check-in counter. May I please see your passport and booking reference?',
    initialPromptAr: 'صباح الخير! مرحباً بك في مكتب تسجيل الرحلات. هل يمكنني رؤية جواز سفرك ورمز الحجز؟',
    descriptionAr: 'تدرب على تسليم الأمتعة، طلب المقاعد، والاستفسار عن بوابات الصعود.',
  },
  {
    id: 'hotel',
    titleAr: 'استقبال الفندق',
    titleEn: 'Hotel Reception & Check-in',
    category: 'travel',
    icon: 'Hotel',
    cefrLevel: 'A2 - B1',
    initialPromptEn: 'Welcome to Grand Plaza Hotel! How may I assist you with your stay today?',
    initialPromptAr: 'أهلاً بك في فندق غراند بلازا! كيف يمكنني مساعدتك في إقامتك اليوم؟',
    descriptionAr: 'تدرب على تأكيد الحجز، السؤال عن مواعيد الإفطار، والخدمات الفندقية.',
  },
  {
    id: 'tech_review',
    titleAr: 'مراجعة الكود البرمجي',
    titleEn: 'Tech Code Review & PR',
    category: 'tech',
    icon: 'Cpu',
    cefrLevel: 'B1 - B2',
    initialPromptEn: 'Hey there! I just reviewed your latest pull request on GitHub. Would you like to discuss the API architecture?',
    initialPromptAr: 'مرحباً! لقد راجعت للتو طلب السحب الأخير الخاص بك على غيت هاب. هل ترغب بمناقشة معمارية الـ API؟',
    descriptionAr: 'نقاش تقني واقعي حول إصلاح الثغرات (Bugs)، اختبارات الوحدة، والأداء.',
  },
  {
    id: 'football_tactics',
    titleAr: 'غرفة التكتيك الرياضي',
    titleEn: 'Tactical Match Briefing',
    category: 'football',
    icon: 'Trophy',
    cefrLevel: 'A2 - B1',
    initialPromptEn: 'Coach here! Halftime tactical briefing: we are dominating possession, but need sharper finishing. What is your take?',
    initialPromptAr: 'المدرب معك! توجيهات تكتيكية بين الشوطين: نحن نسيطر على الاستحواذ لكن نحتاج إنهاءً أدق للهجمات. ما رأيك؟',
    descriptionAr: 'تحدث مع المدرب حول الضغط العالي، الهجمات المرتدة، والخروج بشباك نظيفة.',
  },
  {
    id: 'general_coach',
    titleAr: 'المدرّب اللغوي العام',
    titleEn: 'General English Practice Coach',
    category: 'general',
    icon: 'MessageSquare',
    cefrLevel: 'All Levels',
    initialPromptEn: 'Hello! I am your offline language practice partner. Tell me about your day or ask me any question about English grammar or phrases.',
    initialPromptAr: 'مرحباً! أنا شريكك المحلي لممارسة الإنجليزية دون إنترنت. أخبرني عن يومك أو اسألني عن أي عبارة ترغب بإتقانها.',
    descriptionAr: 'محادثة حرة لبناء الجرأة والطلاقة بدون الحاجة للاتصال بالإنترنت.',
  },
];

export class OfflineNlpEngine {
  /**
   * كشف الأخطاء النحوية الشائعة عبر التعبيرات القياسية (RegEx Rules)
   */
  public static detectGrammarMistakes(input: string): GrammarCorrection | undefined {
    const text = input.trim();
    const lower = text.toLowerCase();

    // 1. Have + age (تداخل شائع من الفرنسية/العربية: I have 25 years)
    const ageMatch = lower.match(/\bi have (\d+) years\b/);
    if (ageMatch) {
      return {
        originalInput: text,
        correctedSentenceEn: text.replace(/i have (\d+) years/i, `I am ${ageMatch[1]} years old`),
        explanationAr: 'في الإنجليزية نستخدم فعل الكينونة (am/is/are) للتعبير عن العمر وليس فعل الملكية (have).',
        ruleCategory: 'transfer_error',
      };
    }

    // 2. he/she/it don't -> doesn't
    const thirdSingularMatch = lower.match(/\b(he|she|it)\s+don'?t\b/);
    if (thirdSingularMatch) {
      return {
        originalInput: text,
        correctedSentenceEn: text.replace(/\bdon'?t\b/i, "doesn't"),
        explanationAr: 'مع الضمائر المفردة الغائبة (He, She, It) نستخدم الفعل المساعد (doesn\'t) في النفي.',
        ruleCategory: 'subject_verb_agreement',
      };
    }

    // 3. Modal verb + to (can to do -> can do)
    if (/\bcan to\s+\w+/i.test(lower)) {
      return {
        originalInput: text,
        correctedSentenceEn: text.replace(/\bcan to\b/i, 'can'),
        explanationAr: 'الأفعال الناقصة مثل (can, could, should, must) يتبعها الفعل المصدر مباشرة دون حرف (to).',
        ruleCategory: 'modal_verbs',
      };
    }

    // 4. look forward to hear -> look forward to hearing
    if (/look forward to hear\b/i.test(lower)) {
      return {
        originalInput: text,
        correctedSentenceEn: text.replace(/look forward to hear/i, 'look forward to hearing'),
        explanationAr: 'التركيب الاصطلاحي (look forward to) يتبعه دائماً Gerund ينتهي بـ (-ing) أو اسم.',
        ruleCategory: 'verb_tense',
      };
    }

    // 5. discuss about -> discuss
    if (/discuss about/i.test(lower)) {
      return {
        originalInput: text,
        correctedSentenceEn: text.replace(/discuss about/i, 'discuss'),
        explanationAr: 'الفعل (discuss) متعدٍ بطبيعته ولا يحتاج إلى حرف الجر (about) بعده مباشرة.',
        ruleCategory: 'prepositions',
      };
    }

    // 6. congratulations for -> congratulations on
    if (/congratulations for/i.test(lower)) {
      return {
        originalInput: text,
        correctedSentenceEn: text.replace(/congratulations for/i, 'congratulations on'),
        explanationAr: 'في اللغة الإنجليزية يقترن التهنئة دائماً بحرف الجر (on): Congratulations on your success.',
        ruleCategory: 'prepositions',
      };
    }

    // 7. I am agree -> I agree
    if (/\bi am agree\b/i.test(lower)) {
      return {
        originalInput: text,
        correctedSentenceEn: text.replace(/\bi am agree\b/i, 'I agree'),
        explanationAr: 'كلمة (agree) هي فعل أصلي في الإنجليزية، لذلك نقول (I agree) مباشرة دون (am).',
        ruleCategory: 'transfer_error',
      };
    }

    return undefined;
  }

  /**
   * توليد الرد السياقي الذكي المحلي
   */
  public static processUserInput(
    userInput: string,
    scenarioId: string,
    turnCount: number
  ): NlpAnalysisResult {
    const cleanText = userInput.trim().toLowerCase();
    const grammarCorrection = this.detectGrammarMistakes(userInput);

    // معالجة السياق حسب السيناريو المحدد
    switch (scenarioId) {
      // -------------------------------------------------------------
      // سيناريو المطار
      // -------------------------------------------------------------
      case 'airport':
        if (cleanText.includes('passport') || cleanText.includes('ticket') || cleanText.includes('here')) {
          return {
            responseTextEn: 'Thank you! Your passport and ticket are verified. Do you have any check-in luggage or only hand baggage?',
            responseTextAr: 'شكراً لك! تم التحقق من جواز سفرك والتذكرة. هل لديك حقائب شحن أم حقائب يد فقط؟',
            detectedIntent: 'provide_documents',
            grammarCorrection,
            quickSuggestionsEn: [
              'I have one suitcase to check in, and a backpack.',
              'Only hand luggage for the overhead bin.',
              'Could I please have a window seat?',
            ],
            encouragementAr: 'تواصل دقيق وواثق في مكتب المطار!',
          };
        }

        if (cleanText.includes('window') || cleanText.includes('aisle') || cleanText.includes('seat')) {
          return {
            responseTextEn: 'Certainly! I have assigned you seat 12A next to the window. Here is your boarding pass. Gate 18 opens in 40 minutes.',
            responseTextAr: 'بكل تأكيد! حجزت لك المقعد 12A بجوار النافذة. تفضل بطاقة الصعود للطائرة. البوابة 18 ستفتح بعد 40 دقيقة.',
            detectedIntent: 'request_seat',
            grammarCorrection,
            quickSuggestionsEn: [
              'Where is the security check area?',
              'Is the flight on schedule or delayed?',
              'Thank you for your help! Have a nice day.',
            ],
            encouragementAr: 'طلب مهذب ومناسب جداً لسياق السفر.',
          };
        }

        if (cleanText.includes('gate') || cleanText.includes('where') || cleanText.includes('security')) {
          return {
            responseTextEn: 'Security checkpoint is just straight ahead on your right. Once you clear it, gate 18 is a quick 3-minute walk.',
            responseTextAr: 'نقطة التفتيش الأمني في الأمام مباشرة على يمينك. بعد عبورها، البوابة 18 تبعد 3 دقائق سيراً.',
            detectedIntent: 'inquire_directions',
            grammarCorrection,
            quickSuggestionsEn: [
              'Thank you so much!',
              'Is there a currency exchange near the gate?',
              'What time does boarding start?',
            ],
            encouragementAr: 'سؤال عملي ومباشر في المطار.',
          };
        }

        return {
          responseTextEn: 'Understood! Our flight is on time today. Is there anything else I can assist you with before you head to security?',
          responseTextAr: 'مفهوم تماماً! رحلتنا في موعدها اليوم. هل هناك أي شيء آخر يمكنني مساعدتك به قبل التوجه للتفتيش؟',
          detectedIntent: 'airport_general',
          grammarCorrection,
          quickSuggestionsEn: [
            'Where is gate 18?',
            'Can I take this liquid bottle with me?',
            'Everything is clear, thank you!',
          ],
          encouragementAr: 'أنت تمارس الإنجليزية في بيئة سفر واقعية.',
        };

      // -------------------------------------------------------------
      // سيناريو الفندق
      // -------------------------------------------------------------
      case 'hotel':
        if (cleanText.includes('reservation') || cleanText.includes('book') || cleanText.includes('name')) {
          return {
            responseTextEn: 'Yes, I see your booking for a standard king room for 3 nights. May I take an imprint of your credit card for room incidentals?',
            responseTextAr: 'نعم، أرى حجزك لغرفة كينغ قياسية لـ 3 ليالٍ. هل يمكنني أخذ نسخة من بطاقتك الائتمانية للتأمين الإضافي؟',
            detectedIntent: 'confirm_reservation',
            grammarCorrection,
            quickSuggestionsEn: [
              'Sure, here is my credit card.',
              'What time is breakfast served in the morning?',
              'Does the room have a city view?',
            ],
            encouragementAr: 'إجراء فندقي قياسي تم التعامل معه ببراعة.',
          };
        }

        if (cleanText.includes('breakfast') || cleanText.includes('wifi') || cleanText.includes('internet')) {
          return {
            responseTextEn: 'Breakfast buffet is served on the ground floor from 6:30 to 10:30 AM. High-speed Wi-Fi is free; just select "GrandPlaza_Guest".',
            responseTextAr: 'بوفيه الإفطار في الطابق الأرضي من 6:30 حتى 10:30 صباحاً. الواي فاي فائق السرعة مجاني باسم "GrandPlaza_Guest".',
            detectedIntent: 'hotel_amenities',
            grammarCorrection,
            quickSuggestionsEn: [
              'Could I get an extra towel, please?',
              'What time is check-out tomorrow?',
              'Can you recommend a traditional restaurant nearby?',
            ],
            encouragementAr: 'استفسار ذكي وضروري لأي نزيل فندق.',
          };
        }

        return {
          responseTextEn: 'Here is your electronic room key for room 405 on the 4th floor. Elevators are just to your left. Enjoy your pleasant stay!',
          responseTextAr: 'تفضل مفتاح غرفتك الإلكتروني للغرفة 405 بالطابق الرابع. المصاعد على يسارك مباشرة. إقامة ممتعة!',
          detectedIntent: 'hotel_handover',
          grammarCorrection,
          quickSuggestionsEn: [
            'Thank you for your warm welcome!',
            'Can you arrange a wake-up call at 7 AM?',
            'Is room service available 24 hours?',
          ],
          encouragementAr: 'حوار سياحي فندقي مكتمل الأركان.',
        };

      // -------------------------------------------------------------
      // سيناريو مراجعة الكود والبرمجة
      // -------------------------------------------------------------
      case 'tech_review':
        if (cleanText.includes('bug') || cleanText.includes('null') || cleanText.includes('fix') || cleanText.includes('error')) {
          return {
            responseTextEn: 'Excellent fix! Adding that null-safety guard prevents an unexpected NullPointerException at runtime. Did you write a unit test for this case?',
            responseTextAr: 'إصلاح ممتاز! إضافة حماية الأمان من القيم الفارغة منعت استثناء غير متوقع وقت التشغيل. هل كتبت اختبار وحدة لهذه الحالة؟',
            detectedIntent: 'tech_bug_resolved',
            grammarCorrection,
            quickSuggestionsEn: [
              'Yes, I wrote two unit tests that pass with 100% coverage.',
              'I will add the test case right away before merging.',
              'Let us refactor the helper method to keep code DRY.',
            ],
            encouragementAr: 'مصطلحات هندسية رفيعة ومحادثة احترافية.',
          };
        }

        if (cleanText.includes('database') || cleanText.includes('sql') || cleanText.includes('query') || cleanText.includes('latency')) {
          return {
            responseTextEn: 'Great optimization. Indexing that foreign key reduced our query execution latency from 450ms down to 12ms under heavy load.',
            responseTextAr: 'تحسين رائع. إضافة الفهرس لذلك المفتاح الأجنبي قلص زمن تنفيذ الاستعلام من 450ms إلى 12ms تحت الضغط العالي.',
            detectedIntent: 'tech_database_tuning',
            grammarCorrection,
            quickSuggestionsEn: [
              'We should also add Redis caching for frequent queries.',
              'The CI/CD pipeline built the release artifact successfully.',
              'I will merge the pull request to main now.',
            ],
            encouragementAr: 'نقاش معماري متقدم يعكس لغة المطورين الحقيقية.',
          };
        }

        return {
          responseTextEn: 'I went through all changed files in the pull request. Clean code, meaningful variable names, and clear documentation. LGTM (Looks Good To Me)!',
          responseTextAr: 'تصفحت جميع الملفات المعدلة في طلب السحب. كود نظيف، تسميات دوال معبرة، وتوثيق واضح. ممتاز وجاهز للدمج!',
          detectedIntent: 'tech_pr_approved',
          grammarCorrection,
          quickSuggestionsEn: [
            'Thank you for the constructive code review!',
            'Let us deploy to staging for QA verification.',
            'What feature should we tackle next in the sprint?',
          ],
          encouragementAr: 'إتقان حقيقي لمحادثات فرق العمل التقنية.',
        };

      // -------------------------------------------------------------
      // سيناريو تكتيك كرة القدم
      // -------------------------------------------------------------
      case 'football_tactics':
        if (cleanText.includes('press') || cleanText.includes('counter') || cleanText.includes('space')) {
          return {
            responseTextEn: 'Spot on! If we execute aggressive counter-pressing right when we lose the ball, we will catch their wing-backs out of position.',
            responseTextAr: 'أصبت كبد الحقيقة! إذا نفذنا ضغطاً عكسياً حاسماً لحظة فقدان الكرة، سنباغت أظهرتهم وهم خارج مراكزهم.',
            detectedIntent: 'football_tactical_insight',
            grammarCorrection,
            quickSuggestionsEn: [
              'Our midfield needs to close down the passing lanes.',
              'Let us switch the play quickly to the opposite flank.',
              'We must protect our lead and keep a clean sheet.',
            ],
            encouragementAr: 'رؤية كروية تكتيكية بمصطلحات إنجليزية احترافية.',
          };
        }

        if (cleanText.includes('goal') || cleanText.includes('score') || cleanText.includes('striker')) {
          return {
            responseTextEn: 'What an absolute screamer into the top corner! The goalkeeper had no chance. Now let us stay disciplined and avoid complacency.',
            responseTextAr: 'يا له من هدف صاروخي في الزاوية التسعين! لم يكن للحارس أي فرصة للتصدي. الآن فلنحافظ على الانضباط ونتجنب التراخي.',
            detectedIntent: 'football_goal_celebration',
            grammarCorrection,
            quickSuggestionsEn: [
              'The striker made a brilliant run behind the defenders.',
              'Let us bring on a fresh midfielder for extra stamina.',
              'Three points in the bag if we hold this shape!',
            ],
            encouragementAr: 'حماس رياضي رائع وتعبير كروي أصيل.',
          };
        }

        return {
          responseTextEn: 'Ref blew the whistle for the second half. Stay compact in defensive transitions and communicate loudly across the pitch!',
          responseTextAr: 'أطلق الحكم صافرة انطلاق الشوط الثاني. حافظوا على التقارب بين الخطوط وتواصلوا بصوت واضح على أرض الملعب!',
          detectedIntent: 'football_coach_instruction',
          grammarCorrection,
          quickSuggestionsEn: [
            'Let us keep our defensive line organized.',
            'Deliver high crosses into the six-yard box.',
            'We are ready to fight for the win!',
          ],
          encouragementAr: 'حوار تكتيكي ينبض بروح الملعب والمباريات.',
        };

      // -------------------------------------------------------------
      // سيناريو المدرّب اللغوي العام
      // -------------------------------------------------------------
      default:
        if (cleanText.includes('arrive in') || cleanText.includes('arrive at')) {
          return {
            responseTextEn: 'Great question! We use "arrive in" for big cities, countries, or regions (e.g., "arrive in London"). We use "arrive at" for specific buildings or venues (e.g., "arrive at the airport" or "arrive at hotel").',
            responseTextAr: 'سؤال ممتاز! نستخدم "arrive in" للمدن الكبرى والدول (مثل arrive in London)، ونستخدم "arrive at" للمباني والأماكن المحددة (مثل arrive at the airport).',
            detectedIntent: 'grammar_explanation',
            grammarCorrection,
            quickSuggestionsEn: [
              'What about "in time" vs "on time"?',
              'Can you give me an example with "arrive at"?',
              'Thank you, that makes it very clear!',
            ],
            encouragementAr: 'فضولك النحوي هو سر إتقان اللغة!',
          };
        }

        if (cleanText.includes('improve') || cleanText.includes('speaking') || cleanText.includes('confidence')) {
          return {
            responseTextEn: 'The best way to build speaking fluency offline is shadowing: listen to an English audio phrase, repeat it aloud three times, and record your voice to compare rhythm and stress.',
            responseTextAr: 'أفضل تقنية لبناء الطلاقة دون إنترنت هي تقنية الترديد (Shadowing): استمع للعبارة، رددها بصوت مسموع ثلاث مرات، وقارن نبرتك بإيقاع المتحدث الأصلي.',
            detectedIntent: 'coaching_advice',
            grammarCorrection,
            quickSuggestionsEn: [
              'Let us practice a short dialogue together.',
              'What idioms are most useful for daily conversations?',
              'I am practicing 15 minutes every single day.',
            ],
            encouragementAr: 'الاستمرارية اليومية تتغلب على أي صعوبة!',
          };
        }

        return {
          responseTextEn: `I hear you loud and clear! You said: "${userInput}". Your sentence structure is communicative. What English topic would you like to master next?`,
          responseTextAr: `فهمت قصدك بوضوح! جملتك مفيدة ومفهومة. ما هو الموضوع اللغوي الذي تود ممارسته تالياً؟`,
          detectedIntent: 'coach_encouragement',
          grammarCorrection,
          quickSuggestionsEn: [
            'Tell me about common false friends in English.',
            'Can we roleplay ordering coffee at Starbucks?',
            'How do I politely disagree in a business meeting?',
          ],
          encouragementAr: 'كل جملة تكتبها ترفع طلاقتك وتثبت المفردات.',
        };
    }
  }
}
