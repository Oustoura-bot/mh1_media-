import React, { useState } from 'react';
import {
  Trophy,
  Volume2,
  Bookmark,
  Layers,
  MessageSquare,
  Sparkles,
  CheckCircle2,
  HelpCircle,
  Eye,
  EyeOff,
  Play,
  Check,
  X,
  Code2,
  Flag,
  Radio
} from 'lucide-react';
import { footballLessons, FootballLesson } from '../data/footballCurriculumData';

export function FootballCurriculumTab() {
  const [selectedLevel, setSelectedLevel] = useState<'A1' | 'A2' | 'B1' | 'B2'>('B1');
  const [activeTab, setActiveTab] = useState<'vocab' | 'phrases' | 'dialogue' | 'quiz' | 'code'>('vocab');
  const [showArabicTranslations, setShowArabicTranslations] = useState<boolean>(true);
  const [speakingWordId, setSpeakingWordId] = useState<string | null>(null);

  // Quick practice quiz state
  const [selectedQuizAnswer, setSelectedQuizAnswer] = useState<number | null>(null);
  const [quizSubmitted, setQuizSubmitted] = useState<boolean>(false);

  // Active lesson based on selected level
  const activeLesson: FootballLesson = footballLessons.find((l) => l.cefrLevel === selectedLevel) || footballLessons[2];

  // Offline pronunciation using Web Speech API
  const speakText = (text: string, id: string) => {
    if ('speechSynthesis' in window) {
      window.speechSynthesis.cancel();
      const utterance = new SpeechSynthesisUtterance(text);
      utterance.lang = 'en-US';
      utterance.rate = 0.9;
      setSpeakingWordId(id);
      utterance.onend = () => setSpeakingWordId(null);
      utterance.onerror = () => setSpeakingWordId(null);
      window.speechSynthesis.speak(utterance);
    }
  };

  // Sample Quiz Question for current level
  const quizQuestions: Record<string, { promptAr: string; promptEn: string; options: string[]; correctIndex: number; explanationAr: string }> = {
    A1: {
      promptAr: 'ماذا يعني تعبير "Keep a clean sheet" في كرة القدم؟',
      promptEn: 'What does the football phrase "Keep a clean sheet" mean?',
      options: [
        'تسجيل هدف من ركلة حرة مباشرة',
        'إنهاء المباراة دون أن يستقبل الفريق أي هدف (0 أهداف)',
        'تغيير قميص الفريق في الاستراحة',
        'حصول حارس المرمى على إنذار',
      ],
      correctIndex: 1,
      explanationAr: 'تعبير Clean Sheet يعني الحفاظ على نظافة الشباك طوال التسعين دقيقة دون تلقي أي هدف.',
    },
    A2: {
      promptAr: 'ما هو المصطلح الإنجليزي المعبر عن "الوقت بدل الضائع" الذي يضيفه الحكم؟',
      promptEn: 'What is the English term for additional time added at the end of a half?',
      options: ['Offside trap', 'Stoppage time', 'Penalty shootout', 'Clean tackle'],
      correctIndex: 1,
      explanationAr: 'يُطلق على الوقت بدل الضائع بالإنجليزية Stoppage time أو Injury time.',
    },
    B1: {
      promptAr: 'ماذا يقصد المعلق الرياضي بقوله "Against the run of play"؟',
      promptEn: 'What does a commentator mean by "Against the run of play"?',
      options: [
        'إلغاء الهدف بسبب التسلل',
        'تسجيل هدف على عكس مجريات اللعب وسيطرة الخصم',
        'انتهاء المباراة بالتعادل السلبي',
        'إيقاف اللعب بسبب سوء الأحوال الجوية',
      ],
      correctIndex: 1,
      explanationAr: 'يقال هذا التعبير عندما يسجل فريق هدفاً مباغتاً في وقت كان فيه الفريق الآخر هو المسيطر تماماً على الاستحواذ.',
    },
    B2: {
      promptAr: 'ما هو المصطلح التكتيكي الشهير الذي يعبر عن "ركن الحافلة" للدفاع المتكتل المكثف؟',
      promptEn: 'Which famous tactical idiom describes ultra-defensive, low-block play?',
      options: ['High pressing', 'Park the bus', 'Counter-pressing', 'False nine'],
      correctIndex: 1,
      explanationAr: 'مصطلح Park the bus ابتكره جوزيه مورينيو لوصف الفرق التي تركن جميع لاعبيها في الدفاع لحماية النتيجة.',
    },
  };

  const currentQuiz = quizQuestions[selectedLevel];

  return (
    <div className="space-y-8 text-right font-['Cairo',sans-serif]" dir="rtl">
      {/* Header Banner */}
      <div className="bg-[#0b0f19] border border-[#192337] rounded-3xl p-6 sm:p-7 relative overflow-hidden">
        <div className="flex flex-col md:flex-row md:items-center justify-between gap-5 relative z-10">
          <div className="space-y-2">
            <div className="flex items-center gap-2">
              <span className="w-2.5 h-2.5 rounded-full bg-[#00e5b0]"></span>
              <span className="text-xs font-bold text-[#00e5b0] uppercase tracking-wider">
                المرحلة الثامنة: محتوى هواية كرة القدم (Football Curriculum) • by mouh ait mbark
              </span>
            </div>
            <h2 className="text-xl sm:text-2xl font-black text-white flex items-center gap-2">
              <Trophy className="w-7 h-7 text-[#00e5b0]" />
              <span>مناهج الإنجليزية الكروية: مصطلحات الملاعب، التعليق الرياضي، والحوارات التكتيكية</span>
            </h2>
            <p className="text-xs sm:text-sm text-[#8b9bb4] max-w-3xl leading-relaxed">
              منظومة تعليمية متدرجة وفق إطار CEFR تمكّنك من فهم التعليق الإنجليزي للمباريات (Premier League / Champions League)، قراءة التحليلات التكتيكية، والتحدث بثقة عن خطط اللعب والبطولات دون اتصال بالإنترنت.
            </p>
          </div>

          <div className="bg-[#141c2b] border border-[#1f2b42] rounded-2xl p-4 sm:w-72 shrink-0 space-y-2">
            <div className="flex items-center justify-between text-xs text-white font-bold">
              <span>إحصائيات المنهاج الكروي:</span>
              <span className="text-[#00e5b0] font-mono font-bold">4 مستويات CEFR</span>
            </div>
            <div className="grid grid-cols-2 gap-2 text-[11px] text-[#8b9bb4] pt-1">
              <div className="bg-[#0b0f19] p-2 rounded-xl border border-[#192337]">
                <span className="text-white font-bold font-mono">24</span> مصطلحاً كروياً
              </div>
              <div className="bg-[#0b0f19] p-2 rounded-xl border border-[#192337]">
                <span className="text-white font-bold font-mono">12</span> تعبيراً تعليقياً
              </div>
              <div className="bg-[#0b0f19] p-2 rounded-xl border border-[#192337]">
                <span className="text-white font-bold font-mono">4</span> حوارات تكتيكية
              </div>
              <div className="bg-[#0b0f19] p-2 rounded-xl border border-[#192337]">
                <span className="text-[#00e5b0] font-bold font-mono">100%</span> أوفلاين
              </div>
            </div>
          </div>
        </div>
      </div>

      {/* Level Selection Bar */}
      <div className="grid grid-cols-2 sm:grid-cols-4 gap-3">
        {[
          { level: 'A1', label: 'المبتدئ الأساسي (A1)', sub: 'أرضية الملعب والمعدات والمراكز' },
          { level: 'A2', label: 'المتوسط البسيط (A2)', sub: 'أحداث المباراة والأخطاء وقوانين اللعبة' },
          { level: 'B1', label: 'المتوسط المستقل (B1)', sub: 'التشكيلات التكتيكية والتحليل الفني' },
          { level: 'B2', label: 'المتقدم المهني (B2)', sub: 'استوديو التحليل والصحافة الرياضية' },
        ].map((item) => {
          const isActive = selectedLevel === item.level;
          return (
            <button
              key={item.level}
              onClick={() => {
                setSelectedLevel(item.level as any);
                setSelectedQuizAnswer(null);
                setQuizSubmitted(false);
              }}
              className={`p-4 rounded-2xl border text-right transition-all cursor-pointer ${
                isActive
                  ? 'bg-[#00e5b0] text-[#0b0f19] border-[#00e5b0] shadow-lg shadow-[#00e5b0]/20 font-black'
                  : 'bg-[#0b0f19] text-[#8b9bb4] border-[#192337] hover:border-[#2a3854] hover:text-white'
              }`}
            >
              <div className="flex items-center justify-between mb-1">
                <span className={`text-xs px-2 py-0.5 rounded-md font-mono font-bold ${
                  isActive ? 'bg-[#0b0f19] text-[#00e5b0]' : 'bg-[#141c2b] text-[#8b9bb4]'
                }`}>
                  {item.level}
                </span>
                {isActive && <CheckCircle2 className="w-4 h-4 text-[#0b0f19]" />}
              </div>
              <div className="text-sm font-bold truncate">{item.label}</div>
              <div className={`text-[11px] truncate mt-0.5 ${isActive ? 'text-[#0b0f19]/80' : 'text-[#5a6b85]'}`}>
                {item.sub}
              </div>
            </button>
          );
        })}
      </div>

      {/* Current Lesson Overview & Sub-Tabs */}
      <div className="bg-[#0b0f19] border border-[#192337] rounded-3xl p-6 space-y-6">
        <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 border-b border-[#141c2b] pb-5">
          <div className="space-y-1">
            <div className="flex items-center gap-2">
              <span className="text-xs px-2.5 py-0.5 rounded-lg bg-[#00e5b0]/15 text-[#00e5b0] font-mono font-bold border border-[#00e5b0]/30">
                الوحدة {activeLesson.unitNumber} • الدرس {activeLesson.lessonNumber}
              </span>
              <span className="text-xs text-[#8b9bb4]">الوقت التقديري: {activeLesson.estimatedMinutes} دقيقة</span>
            </div>
            <h3 className="text-lg sm:text-xl font-black text-white">
              {activeLesson.titleAr} <span className="text-[#8b9bb4] font-normal text-sm font-sans">({activeLesson.titleEn})</span>
            </h3>
            <p className="text-xs text-[#8b9bb4]">{activeLesson.summaryAr}</p>
          </div>

          {/* Action Tabs */}
          <div className="flex items-center gap-1.5 overflow-x-auto pb-1 sm:pb-0 scrollbar-none">
            {[
              { id: 'vocab', label: 'المفردات الكروية (6)', icon: Layers },
              { id: 'phrases', label: 'عبارات التعليق', icon: Radio },
              { id: 'dialogue', label: 'الحوار التكتيكي', icon: MessageSquare },
              { id: 'quiz', label: 'تمرين الدرس', icon: HelpCircle },
              { id: 'code', label: 'كود Drift Seeding', icon: Code2 },
            ].map((tab) => {
              const Icon = tab.icon;
              const isActive = activeTab === tab.id;
              return (
                <button
                  key={tab.id}
                  onClick={() => setActiveTab(tab.id as any)}
                  className={`flex items-center gap-1.5 px-3 py-2 rounded-xl text-xs font-bold transition-all whitespace-nowrap cursor-pointer ${
                    isActive
                      ? 'bg-[#00e5b0] text-[#0b0f19] font-black'
                      : 'text-[#8b9bb4] hover:text-white bg-[#141c2b]'
                  }`}
                >
                  <Icon className="w-3.5 h-3.5" />
                  <span>{tab.label}</span>
                </button>
              );
            })}
          </div>
        </div>

        {/* 1. VOCABULARY TAB */}
        {activeTab === 'vocab' && (
          <div className="space-y-4">
            <div className="flex items-center justify-between text-xs text-[#8b9bb4]">
              <span>اضغط على أيقونة السماعة للاستماع إلى النطق الصوتي للمصطلح الكروي بدون إنترنت:</span>
              <button
                onClick={() => setShowArabicTranslations(!showArabicTranslations)}
                className="flex items-center gap-1.5 text-xs text-[#00e5b0] hover:underline cursor-pointer"
              >
                {showArabicTranslations ? <EyeOff className="w-3.5 h-3.5" /> : <Eye className="w-3.5 h-3.5" />}
                <span>{showArabicTranslations ? 'إخفاء الترجمة للاختبار الذاتي' : 'إظهار الترجمة العربية'}</span>
              </button>
            </div>

            <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-4">
              {activeLesson.vocabulary.map((vocab) => {
                const isSpeaking = speakingWordId === vocab.id;
                return (
                  <div
                    key={vocab.id}
                    className="bg-[#141c2b]/70 border border-[#1e2a3f] hover:border-[#00e5b0]/40 rounded-2xl p-4 space-y-3 transition-all group"
                  >
                    <div className="flex items-start justify-between">
                      <div>
                        <div className="flex items-center gap-2">
                          <span className="text-base font-black text-white tracking-wide font-sans">{vocab.wordEn}</span>
                          <span className="text-[10px] font-mono px-1.5 py-0.5 rounded bg-[#0b0f19] text-[#00e5b0] border border-[#1f2b42]">
                            {vocab.partOfSpeech}
                          </span>
                        </div>
                        <div className="text-xs text-[#8b9bb4] font-mono mt-0.5">{vocab.phonetic}</div>
                      </div>

                      <button
                        onClick={() => speakText(vocab.wordEn, vocab.id)}
                        className={`p-2 rounded-xl transition-all cursor-pointer ${
                          isSpeaking
                            ? 'bg-[#00e5b0] text-[#0b0f19] animate-pulse'
                            : 'bg-[#0b0f19] text-[#8b9bb4] hover:text-[#00e5b0] hover:bg-[#192337]'
                        }`}
                        title="استمع للنطق"
                      >
                        <Volume2 className="w-4 h-4" />
                      </button>
                    </div>

                    {showArabicTranslations && (
                      <div className="text-sm font-bold text-[#00e5b0] bg-[#0b0f19]/60 px-3 py-1.5 rounded-xl border border-[#192337]">
                        {vocab.meaningAr}
                      </div>
                    )}

                    <div className="space-y-1 text-xs pt-1 border-t border-[#192337]">
                      <div className="text-slate-300 font-sans leading-relaxed text-left" dir="ltr">
                        "{vocab.exampleSentenceEn}"
                      </div>
                      {showArabicTranslations && (
                        <div className="text-[11px] text-[#8b9bb4] leading-relaxed">
                          {vocab.exampleSentenceAr}
                        </div>
                      )}
                    </div>

                    <div className="bg-[#0b0f19] p-2 rounded-xl text-[10px] text-[#8b9bb4] flex items-center justify-between border border-[#192337]">
                      <span className="text-slate-400">تلازم كروي (Collocation):</span>
                      <span className="font-mono text-[#00e5b0] font-bold" dir="ltr">{vocab.collocationEn}</span>
                    </div>
                  </div>
                );
              })}
            </div>
          </div>
        )}

        {/* 2. PHRASES TAB */}
        {activeTab === 'phrases' && (
          <div className="space-y-4">
            <div className="text-xs text-[#8b9bb4]">
              عبارات شائعة في التعليق التلفزيوني الإنجليزي والاستوديوهات التحليلية:
            </div>

            <div className="space-y-3">
              {activeLesson.phrases.map((phrase) => {
                const isSpeaking = speakingWordId === phrase.id;
                return (
                  <div
                    key={phrase.id}
                    className="bg-[#141c2b]/70 border border-[#1e2a3f] rounded-2xl p-4 flex flex-col sm:flex-row sm:items-center justify-between gap-4"
                  >
                    <div className="space-y-1.5">
                      <div className="flex items-center gap-2">
                        <button
                          onClick={() => speakText(phrase.phraseEn, phrase.id)}
                          className={`p-2 rounded-xl transition-all cursor-pointer shrink-0 ${
                            isSpeaking
                              ? 'bg-[#00e5b0] text-[#0b0f19] animate-pulse'
                              : 'bg-[#0b0f19] text-[#8b9bb4] hover:text-[#00e5b0]'
                          }`}
                        >
                          <Volume2 className="w-4 h-4" />
                        </button>
                        <span className="text-sm sm:text-base font-bold text-white font-sans" dir="ltr">
                          {phrase.phraseEn}
                        </span>
                      </div>
                      <div className="text-xs font-bold text-[#00e5b0] pr-8">
                        {phrase.phraseAr}
                      </div>
                      <div className="text-[11px] text-[#8b9bb4] pr-8 leading-relaxed">
                        <strong className="text-slate-400">سياق الاستخدام والتعليق:</strong> {phrase.usageNoteAr}
                      </div>
                    </div>

                    <div className="shrink-0 self-end sm:self-center">
                      <span className="text-[10px] font-mono px-2.5 py-1 rounded-lg bg-[#0b0f19] text-[#8b9bb4] border border-[#192337]">
                        Match Commentary
                      </span>
                    </div>
                  </div>
                );
              })}
            </div>
          </div>
        )}

        {/* 3. DIALOGUE TAB */}
        {activeTab === 'dialogue' && (
          <div className="space-y-5">
            <div className="bg-[#141c2b] border border-[#1e2a3f] rounded-2xl p-4 flex items-center justify-between">
              <div className="space-y-0.5">
                <span className="text-xs text-[#00e5b0] font-bold">حوار كروي تكتيكي:</span>
                <div className="text-sm font-black text-white">{activeLesson.dialogue.titleAr}</div>
              </div>

              <button
                onClick={() => {
                  const allText = activeLesson.dialogue.lines.map((l) => `${l.speaker} says: ${l.textEn}`).join('. ');
                  speakText(allText, 'dialogue_all');
                }}
                className="flex items-center gap-2 px-3 py-1.5 rounded-xl bg-[#00e5b0] text-[#0b0f19] text-xs font-black hover:bg-[#00c99a] transition-all cursor-pointer"
              >
                <Play className="w-3.5 h-3.5 fill-current" />
                <span>تشغيل الحوار كاملاً</span>
              </button>
            </div>

            <div className="space-y-3">
              {activeLesson.dialogue.lines.map((line, idx) => {
                const isCoachOrLead = line.speaker === 'Coach' || line.speaker === 'Presenter' || line.speaker === 'Sami' || line.speaker === 'Fan 1';
                return (
                  <div
                    key={idx}
                    className={`p-4 rounded-2xl border transition-all ${
                      isCoachOrLead
                        ? 'bg-[#141c2b]/90 border-[#1f2b42] mr-0 ml-6 sm:ml-12'
                        : 'bg-[#0e1624] border-[#00e5b0]/20 ml-0 mr-6 sm:mr-12'
                    }`}
                  >
                    <div className="flex items-center justify-between mb-2">
                      <span className={`text-xs font-bold font-mono px-2.5 py-0.5 rounded-lg ${
                        isCoachOrLead ? 'bg-[#0b0f19] text-cyan-400' : 'bg-[#00e5b0]/15 text-[#00e5b0]'
                      }`}>
                        {line.speaker}
                      </span>

                      <button
                        onClick={() => speakText(line.textEn, `line_${idx}`)}
                        className="text-[#8b9bb4] hover:text-[#00e5b0] p-1 rounded-lg transition-all cursor-pointer"
                      >
                        <Volume2 className="w-3.5 h-3.5" />
                      </button>
                    </div>

                    <div className="text-xs sm:text-sm font-medium text-white font-sans text-left mb-1" dir="ltr">
                      {line.textEn}
                    </div>

                    <div className="text-xs text-[#8b9bb4]">
                      {line.textAr}
                    </div>
                  </div>
                );
              })}
            </div>
          </div>
        )}

        {/* 4. QUIZ TAB */}
        {activeTab === 'quiz' && (
          <div className="bg-[#141c2b]/70 border border-[#1e2a3f] rounded-2xl p-6 space-y-5 max-w-2xl mx-auto">
            <div className="space-y-1">
              <span className="text-xs font-bold text-[#00e5b0]">تطبيق عملي كروي على المستوى {selectedLevel}:</span>
              <h4 className="text-sm sm:text-base font-black text-white">{currentQuiz.promptAr}</h4>
              <div className="text-xs text-slate-400 font-sans text-left" dir="ltr">{currentQuiz.promptEn}</div>
            </div>

            <div className="space-y-2.5">
              {currentQuiz.options.map((option, idx) => {
                const isSelected = selectedQuizAnswer === idx;
                const isCorrect = idx === currentQuiz.correctIndex;

                let btnStyle = 'bg-[#0b0f19] text-white border-[#192337] hover:border-[#2a3854]';
                if (quizSubmitted) {
                  if (isCorrect) {
                    btnStyle = 'bg-emerald-500/20 text-emerald-300 border-emerald-500 font-bold';
                  } else if (isSelected) {
                    btnStyle = 'bg-rose-500/20 text-rose-300 border-rose-500';
                  }
                } else if (isSelected) {
                  btnStyle = 'bg-[#00e5b0] text-[#0b0f19] border-[#00e5b0] font-black';
                }

                return (
                  <button
                    key={idx}
                    disabled={quizSubmitted}
                    onClick={() => setSelectedQuizAnswer(idx)}
                    className={`w-full p-3.5 rounded-xl border text-right text-xs sm:text-sm font-medium transition-all flex items-center justify-between cursor-pointer ${btnStyle}`}
                  >
                    <span>{option}</span>
                    {quizSubmitted && isCorrect && <Check className="w-4 h-4 text-emerald-400" />}
                    {quizSubmitted && isSelected && !isCorrect && <X className="w-4 h-4 text-rose-400" />}
                  </button>
                );
              })}
            </div>

            {!quizSubmitted ? (
              <button
                disabled={selectedQuizAnswer === null}
                onClick={() => setQuizSubmitted(true)}
                className="w-full py-3 rounded-xl bg-[#00e5b0] disabled:opacity-40 hover:bg-[#00c99a] text-[#0b0f19] font-black text-xs sm:text-sm transition-all cursor-pointer shadow-lg shadow-[#00e5b0]/20"
              >
                تأكيد الإجابة
              </button>
            ) : (
              <div className="space-y-3 pt-2">
                <div className={`p-4 rounded-xl border text-xs sm:text-sm leading-relaxed ${
                  selectedQuizAnswer === currentQuiz.correctIndex
                    ? 'bg-emerald-500/10 border-emerald-500/30 text-emerald-200'
                    : 'bg-amber-500/10 border-amber-500/30 text-amber-200'
                }`}>
                  <strong className="block mb-1">
                    {selectedQuizAnswer === currentQuiz.correctIndex ? 'هدف رائع! إجابة صحيحة ⚽' : 'إجابة غير دقيقة:'}
                  </strong>
                  {currentQuiz.explanationAr}
                </div>

                <button
                  onClick={() => {
                    setSelectedQuizAnswer(null);
                    setQuizSubmitted(false);
                  }}
                  className="w-full py-2.5 rounded-xl bg-[#0b0f19] text-[#8b9bb4] hover:text-white border border-[#192337] text-xs font-bold transition-all cursor-pointer"
                >
                  إعادة المحاولة
                </button>
              </div>
            )}
          </div>
        )}

        {/* 5. CODE DRIFT SEEDING TAB */}
        {activeTab === 'code' && (
          <div className="space-y-3">
            <div className="text-xs text-[#8b9bb4] flex items-center justify-between">
              <span>كود زرع البيانات (Drift Database Seeding Script) لدروس كرة القدم:</span>
              <span className="font-mono text-[#00e5b0] text-[11px]">lib/data/datasources/local/content/football_curriculum_data.dart</span>
            </div>

            <div className="bg-[#070a12] border border-[#192337] rounded-2xl p-4 font-mono text-xs text-slate-300 overflow-x-auto text-left max-h-96" dir="ltr">
              <pre>{`// Seed Football Hobby and Lessons into Drift SQLite
Future<void> seedFootballCurriculum(AppDatabase db) async {
  // 1. Insert Football Hobby Record
  await db.into(db.hobbiesTable).insertOnConflictUpdate(
    HobbiesTableCompanion.insert(
      id: 'hobby_football',
      key: FootballCurriculumData.hobbyKey,
      nameAr: FootballCurriculumData.hobbyNameAr,
      nameEn: FootballCurriculumData.hobbyNameEn,
      icon: 'trophy',
      isDefault: const Value(true),
    ),
  );

  // 2. Iterate and Seed Football Lessons
  for (final lesson in FootballCurriculumData.footballLessons) {
    await db.into(db.lessonsTable).insertOnConflictUpdate(
      LessonsTableCompanion.insert(
        id: lesson['id'],
        hobbyId: 'hobby_football',
        unitNumber: lesson['unitNumber'],
        lessonNumber: lesson['lessonNumber'],
        titleAr: lesson['titleAr'],
        titleEn: lesson['titleEn'],
        cefrLevel: lesson['cefrLevel'],
        targetSkill: lesson['targetSkill'],
        estimatedMinutes: Value(lesson['estimatedMinutes']),
      ),
    );

    // 3. Insert Football Vocabulary Items
    for (final v in lesson['vocabulary']) {
      await db.into(db.vocabularyItemsTable).insertOnConflictUpdate(
        VocabularyItemsTableCompanion.insert(
          id: v['id'],
          lessonId: lesson['id'],
          wordEn: v['wordEn'],
          phonetic: Value(v['phonetic']),
          meaningAr: v['meaningAr'],
          partOfSpeech: Value(v['partOfSpeech']),
          exampleSentenceEn: v['exampleSentenceEn'],
          exampleSentenceAr: v['exampleSentenceAr'],
          collocationEn: Value(v['collocationEn']),
          collocationAr: Value(v['collocationAr']),
        ),
      );
    }
  }
}`}</pre>
            </div>
          </div>
        )}
      </div>

      {/* Footer Signature */}
      <div className="text-center text-xs text-[#5a6b85] pt-2">
        <span>تطبيق English Journey 60 • مصمم ومطور بواسطة </span>
        <strong className="text-[#00e5b0]">mouh ait mbark</strong>
      </div>
    </div>
  );
}
