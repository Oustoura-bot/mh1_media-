import { useState } from 'react';
import {
  HelpCircle,
  Volume2,
  CheckCircle2,
  XCircle,
  ArrowRight,
  RotateCcw,
  Sparkles,
  Award,
  Info,
  Check,
  Code2,
  TrendingUp,
  BrainCircuit
} from 'lucide-react';
import { SAMPLE_PLACEMENT_QUESTIONS, QuizQuestionItem } from '../data/mockData';

export function AdaptiveQuizTab() {
  const [currentIdx, setCurrentIdx] = useState<number>(0);
  const [selectedOption, setSelectedOption] = useState<number | null>(null);
  const [isAnswerSubmitted, setIsAnswerSubmitted] = useState<boolean>(false);
  const [currentDifficulty, setCurrentDifficulty] = useState<'A1' | 'A2' | 'B1' | 'B2'>('A1');
  const [history, setHistory] = useState<Array<{ q: QuizQuestionItem; answer: number; isCorrect: boolean }>>([]);
  const [isTestFinished, setIsTestFinished] = useState<boolean>(false);

  // Pool of questions
  const currentQuestion = SAMPLE_PLACEMENT_QUESTIONS[currentIdx] || SAMPLE_PLACEMENT_QUESTIONS[0];

  const handleSelectOption = (idx: number) => {
    if (isAnswerSubmitted) return;
    setSelectedOption(idx);
  };

  const handleSubmit = () => {
    if (selectedOption === null || isAnswerSubmitted) return;

    const isCorrect = selectedOption === currentQuestion.correct_index;
    setIsAnswerSubmitted(true);

    const newHistory = [...history, { q: currentQuestion, answer: selectedOption, isCorrect }];
    setHistory(newHistory);

    // Dynamic adaptive stepping logic:
    // If correct -> step up difficulty
    // If wrong -> step down difficulty
    if (isCorrect) {
      if (currentDifficulty === 'A1') setCurrentDifficulty('A2');
      else if (currentDifficulty === 'A2') setCurrentDifficulty('B1');
      else if (currentDifficulty === 'B1') setCurrentDifficulty('B2');
    } else {
      if (currentDifficulty === 'B2') setCurrentDifficulty('B1');
      else if (currentDifficulty === 'B1') setCurrentDifficulty('A2');
      else if (currentDifficulty === 'A2') setCurrentDifficulty('A1');
    }
  };

  const handleNext = () => {
    // If reached 6 questions in the interactive simulator, conclude test
    if (history.length >= 6) {
      setIsTestFinished(true);
      return;
    }

    // Pick next question matching the target difficulty if possible
    const answeredIds = new Set(history.map((h) => h.q.id));
    let nextQIndex = SAMPLE_PLACEMENT_QUESTIONS.findIndex(
      (q) => !answeredIds.has(q.id) && q.level === currentDifficulty
    );

    if (nextQIndex === -1) {
      nextQIndex = SAMPLE_PLACEMENT_QUESTIONS.findIndex((q) => !answeredIds.has(q.id));
    }

    if (nextQIndex === -1) {
      setIsTestFinished(true);
      return;
    }

    setCurrentIdx(nextQIndex);
    setSelectedOption(null);
    setIsAnswerSubmitted(false);
  };

  const handleReset = () => {
    setCurrentIdx(0);
    setSelectedOption(null);
    setIsAnswerSubmitted(false);
    setCurrentDifficulty('A1');
    setHistory([]);
    setIsTestFinished(false);
  };

  // Skill scores calculation
  const vocabCorrect = history.filter((h) => h.q.skill === 'vocabulary' && h.isCorrect).length;
  const vocabTotal = history.filter((h) => h.q.skill === 'vocabulary').length;

  const grammarCorrect = history.filter((h) => h.q.skill === 'grammar' && h.isCorrect).length;
  const grammarTotal = history.filter((h) => h.q.skill === 'grammar').length;

  const readingCorrect = history.filter((h) => h.q.skill === 'reading' && h.isCorrect).length;
  const readingTotal = history.filter((h) => h.q.skill === 'reading').length;

  const listeningCorrect = history.filter((h) => h.q.skill === 'listening' && h.isCorrect).length;
  const listeningTotal = history.filter((h) => h.q.skill === 'listening').length;

  return (
    <div className="space-y-6">
      {/* Header Banner */}
      <div className="bg-[#0b0f19] border border-[#192337] rounded-3xl p-6 sm:p-8 flex flex-col md:flex-row md:items-center justify-between gap-4">
        <div>
          <div className="flex items-center gap-2 text-xs font-bold text-[#00e5b0] mb-1">
            <BrainCircuit className="w-4 h-4" />
            <span>المرحلة الخامسة • بنك واختبار المستوى التكيفي</span>
          </div>
          <div className="flex items-baseline gap-2">
            <h2 className="text-xl sm:text-2xl font-bold text-white">
              محاكي الاختبار التكيفي الذكي (Adaptive Quiz Engine)
            </h2>
            <span className="text-xs font-bold text-[#00e5b0]">by mouh ait mbark</span>
          </div>
          <p className="text-xs sm:text-sm text-[#8b9bb4] mt-1 max-w-2xl leading-relaxed">
            منطق الانتقال التلقائي: ينتقل الاختبار تلقائياً إلى سؤال أصعب (A1 → A2 → B1 → B2) عند الإجابة الصحيحة، أو يخفف الصعوبة عند الخطأ لقياس المستوى بدقة إرشادية ودون إرهاق.
          </p>
        </div>

        <button
          onClick={handleReset}
          className="flex items-center gap-2 px-4 py-2.5 rounded-xl bg-[#141c2b] border border-[#263248] hover:border-[#00e5b0] text-[#00e5b0] font-bold text-xs sm:text-sm transition cursor-pointer self-start md:self-auto"
        >
          <RotateCcw className="w-4 h-4" />
          <span>إعادة ضبط الاختبار</span>
        </button>
      </div>

      {/* Main Interactive Container */}
      {!isTestFinished ? (
        <div className="grid grid-cols-1 lg:grid-cols-12 gap-6">
          {/* Question Active Card */}
          <div className="lg:col-span-8 bg-[#0b0f19] border border-[#192337] rounded-3xl p-6 sm:p-8 space-y-6">
            {/* Top Bar: Progress and Difficulty Badge */}
            <div className="flex items-center justify-between pb-4 border-b border-[#192337]">
              <div className="space-y-1">
                <span className="text-[11px] text-[#8b9bb4] font-medium">
                  السؤال {history.length + 1} من 6 في المحاكي التكيفي
                </span>
                <div className="flex items-center gap-2">
                  <span className="text-xs px-2.5 py-0.5 rounded-full bg-[#00e5b0]/15 text-[#00e5b0] font-bold border border-[#00e5b0]/30 font-mono">
                    صعوبة السؤال: {currentQuestion.level}
                  </span>
                  <span className="text-xs text-slate-300 font-bold capitalize">
                    {currentQuestion.skill === 'vocabulary' && 'المفردات'}
                    {currentQuestion.skill === 'grammar' && 'القواعد والاستعمال'}
                    {currentQuestion.skill === 'reading' && 'القراءة والاستيعاب'}
                    {currentQuestion.skill === 'listening' && 'الاستماع والفهم'}
                  </span>
                </div>
              </div>

              {currentQuestion.skill === 'listening' && (
                <button
                  onClick={() => alert('تشغيل المقطع الصوتي المحلي للسؤال')}
                  className="flex items-center gap-1.5 px-3 py-1.5 rounded-xl bg-[#141c2b] border border-[#00e5b0]/40 text-xs font-bold text-[#00e5b0] cursor-pointer"
                >
                  <Volume2 className="w-4 h-4" />
                  <span>تشغيل الصوت</span>
                </button>
              )}
            </div>

            {/* Reading context if applicable */}
            {currentQuestion.context && (
              <div className="p-4 rounded-2xl bg-[#141c2b] border border-[#1f2b42] text-xs text-slate-200 font-serif italic leading-relaxed" dir="ltr">
                "{currentQuestion.context}"
              </div>
            )}

            {/* Question Text */}
            <div className="text-base sm:text-lg font-bold text-white leading-relaxed" dir="ltr">
              {currentQuestion.question}
            </div>

            {/* Options */}
            <div className="space-y-3">
              {currentQuestion.options.map((opt, idx) => {
                const isSelected = selectedOption === idx;
                const isCorrect = idx === currentQuestion.correct_index;

                let btnStyle = 'bg-[#141c2b] border-[#1f2b42] text-slate-300 hover:border-slate-600';
                if (isAnswerSubmitted) {
                  if (isCorrect) {
                    btnStyle = 'bg-[#00e5b0]/15 border-[#00e5b0] text-[#00e5b0] font-bold';
                  } else if (isSelected && !isCorrect) {
                    btnStyle = 'bg-red-500/15 border-red-500 text-red-400 font-bold';
                  }
                } else if (isSelected) {
                  btnStyle = 'bg-[#142436] border-[#00e5b0] text-[#00e5b0] font-bold shadow';
                }

                return (
                  <div
                    key={idx}
                    onClick={() => handleSelectOption(idx)}
                    className={`p-4 rounded-2xl border flex items-center justify-between cursor-pointer transition ${btnStyle}`}
                  >
                    <div className="flex items-center gap-3">
                      <span className="w-6 h-6 rounded-full bg-[#0b0f19] flex items-center justify-center font-mono text-xs text-slate-400">
                        {String.fromCharCode(65 + idx)}
                      </span>
                      <span className="text-sm font-medium" dir="ltr">{opt}</span>
                    </div>

                    {isAnswerSubmitted && isCorrect && (
                      <CheckCircle2 className="w-5 h-5 text-[#00e5b0]" />
                    )}
                    {isAnswerSubmitted && isSelected && !isCorrect && (
                      <XCircle className="w-5 h-5 text-red-400" />
                    )}
                  </div>
                );
              })}
            </div>

            {/* Educational Explanation Box */}
            {isAnswerSubmitted && (
              <div className="p-4 rounded-2xl bg-[#142436] border border-[#00e5b0]/30 space-y-1.5 animate-in fade-in">
                <span className="text-xs font-bold text-[#00e5b0] flex items-center gap-1.5">
                  <Sparkles className="w-3.5 h-3.5" />
                  <span>الشرح التعليمي باللغة العربية:</span>
                </span>
                <p className="text-xs text-slate-200 leading-relaxed">
                  {currentQuestion.explanation_ar}
                </p>
                <div className="text-[11px] text-[#8b9bb4] pt-1">
                  💡 نتيجة التكيف: المستوى القادم المحدد هو <strong>{currentDifficulty}</strong> بناءً على إجابتك.
                </div>
              </div>
            )}

            {/* Action Button */}
            <div>
              {!isAnswerSubmitted ? (
                <button
                  disabled={selectedOption === null}
                  onClick={handleSubmit}
                  className={`w-full py-3.5 rounded-2xl text-xs sm:text-sm font-black transition cursor-pointer ${
                    selectedOption !== null
                      ? 'bg-[#00e5b0] hover:bg-[#00c799] text-[#0b0f19] shadow-lg shadow-[#00e5b0]/20'
                      : 'bg-[#141c2b] text-[#5a6b85] cursor-not-allowed'
                  }`}
                >
                  تأكيد الإجابة
                </button>
              ) : (
                <button
                  onClick={handleNext}
                  className="w-full py-3.5 rounded-2xl bg-[#00e5b0] hover:bg-[#00c799] text-[#0b0f19] text-xs sm:text-sm font-black transition cursor-pointer shadow-lg shadow-[#00e5b0]/20 flex items-center justify-center gap-2"
                >
                  <span>السؤال التالي (تكيفي)</span>
                  <ArrowRight className="w-4 h-4 rotate-180" />
                </button>
              )}
            </div>
          </div>

          {/* Side Ladder & Rules Card */}
          <div className="lg:col-span-4 space-y-4">
            <div className="p-5 rounded-3xl bg-[#0b0f19] border border-[#192337] space-y-3">
              <h4 className="text-sm font-bold text-white flex items-center gap-2">
                <TrendingUp className="w-4 h-4 text-[#00e5b0]" />
                <span>سلم التكيف المباشر (Adaptive Ladder):</span>
              </h4>
              <p className="text-xs text-[#8b9bb4] leading-relaxed">
                يراقب المحرك أداءك بعد كل سؤال ليحدد هل يرفعك للمستوى التالي أو يثبت مستواك الحالي:
              </p>

              <div className="space-y-2 pt-2">
                {[
                  { lvl: 'B2', label: 'فوق المتوسط (متقدم)', desc: 'أسئلة معقدة وحالات شرطية متقدمة' },
                  { lvl: 'B1', label: 'متوسط منخفض', desc: 'أزمنة تامة ومتلازمات عمل وسياحة' },
                  { lvl: 'A2', label: 'فوق المبتدئ', desc: 'سياقات المطار والفندق والتقنية' },
                  { lvl: 'A1', label: 'مبتدئ أساسي (نقطة البداية)', desc: 'مفردات أساسية وجمل بسيطة' },
                ].map((item) => {
                  const isActive = currentDifficulty === item.lvl;
                  return (
                    <div
                      key={item.lvl}
                      className={`p-3 rounded-2xl border transition ${
                        isActive
                          ? 'bg-[#142436] border-[#00e5b0] text-white'
                          : 'bg-[#141c2b] border-[#1f2b42] text-[#8b9bb4]'
                      }`}
                    >
                      <div className="flex items-center justify-between">
                        <span className={`text-xs font-black font-mono ${isActive ? 'text-[#00e5b0]' : 'text-slate-400'}`}>
                          {item.lvl}
                        </span>
                        {isActive && (
                          <span className="text-[10px] px-2 py-0.5 rounded-full bg-[#00e5b0]/20 text-[#00e5b0] font-bold">
                            المستوى النشط حالياً
                          </span>
                        )}
                      </div>
                      <div className="text-xs font-bold text-white mt-1">{item.label}</div>
                      <div className="text-[10px] text-[#8b9bb4] mt-0.5">{item.desc}</div>
                    </div>
                  );
                })}
              </div>
            </div>

            <div className="p-4 rounded-2xl bg-[#141c2b] border border-[#1f2b42] text-xs text-[#8b9bb4] space-y-1.5">
              <div className="font-bold text-[#00e5b0]">💡 تنبيه المهارات غير المقاسة:</div>
              <p className="text-[11px] leading-relaxed">
                وفقاً للمتطلبات الصارمة: الكتابة والتحدث لا يتم اختراع نتائج لهما دون اتصال بالإنترنت، بل يُعرض صراحة: <strong>«غير مقاس»</strong>.
              </p>
            </div>
          </div>
        </div>
      ) : (
        /* Results View */
        <div className="bg-[#0b0f19] border border-[#192337] rounded-3xl p-6 sm:p-8 space-y-6 max-w-3xl mx-auto">
          <div className="text-center space-y-2">
            <div className="w-16 h-16 mx-auto rounded-2xl bg-[#00e5b0]/20 border border-[#00e5b0]/40 flex items-center justify-center text-[#00e5b0]">
              <Award className="w-8 h-8" />
            </div>
            <h3 className="text-xl font-bold text-white">تقرير نتيجة اختبار تحديد المستوى</h3>
            <p className="text-xs text-[#00e5b0] font-bold">by mouh ait mbark</p>
          </div>

          {/* Overall Score Badge */}
          <div className="p-6 rounded-2xl bg-[#142436] border border-[#00e5b0]/40 text-center space-y-1 shadow-xl">
            <span className="text-xs text-[#8b9bb4]">المستوى التقديري المقترح للبدء:</span>
            <div className="text-4xl font-black text-[#00e5b0] font-mono">{currentDifficulty}</div>
            <div className="text-xs font-bold text-white">
              {currentDifficulty === 'A1' && 'مبتدئ أساسي (A1)'}
              {currentDifficulty === 'A2' && 'فوق المبتدئ (A2)'}
              {currentDifficulty === 'B1' && 'متوسط منخفض (B1)'}
              {currentDifficulty === 'B2' && 'فوق المتوسط (B2)'}
            </div>
          </div>

          {/* 6 Individual Skills Grid */}
          <div className="space-y-2">
            <h4 className="text-xs font-bold text-white">تقييم المهارات الست المنفصلة:</h4>
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-2.5">
              <div className="p-3.5 rounded-xl bg-[#141c2b] border border-[#1f2b42] flex items-center justify-between">
                <div>
                  <div className="text-xs font-bold text-white">المفردات (Vocabulary)</div>
                  <div className="text-[10px] text-[#8b9bb4]">
                    {vocabTotal > 0 ? `${vocabCorrect} من ${vocabTotal} إجابات صحيحة` : 'تم التقييم سياقياً'}
                  </div>
                </div>
                <span className="text-xs font-mono font-bold text-[#00e5b0]">{currentDifficulty}</span>
              </div>

              <div className="p-3.5 rounded-xl bg-[#141c2b] border border-[#1f2b42] flex items-center justify-between">
                <div>
                  <div className="text-xs font-bold text-white">القواعد والاستعمال (Grammar)</div>
                  <div className="text-[10px] text-[#8b9bb4]">
                    {grammarTotal > 0 ? `${grammarCorrect} من ${grammarTotal} إجابات صحيحة` : 'تم التقييم سياقياً'}
                  </div>
                </div>
                <span className="text-xs font-mono font-bold text-[#00e5b0]">{currentDifficulty}</span>
              </div>

              <div className="p-3.5 rounded-xl bg-[#141c2b] border border-[#1f2b42] flex items-center justify-between">
                <div>
                  <div className="text-xs font-bold text-white">القراءة والاستيعاب (Reading)</div>
                  <div className="text-[10px] text-[#8b9bb4]">
                    {readingTotal > 0 ? `${readingCorrect} من ${readingTotal} إجابات صحيحة` : 'سياق فقرات'}
                  </div>
                </div>
                <span className="text-xs font-mono font-bold text-[#00e5b0]">{currentDifficulty}</span>
              </div>

              <div className="p-3.5 rounded-xl bg-[#141c2b] border border-[#1f2b42] flex items-center justify-between">
                <div>
                  <div className="text-xs font-bold text-white">الاستماع والفهم (Listening)</div>
                  <div className="text-[10px] text-[#8b9bb4]">
                    {listeningTotal > 0 ? `${listeningCorrect} من ${listeningTotal} إجابات صحيحة` : 'مقاطع محلية'}
                  </div>
                </div>
                <span className="text-xs font-mono font-bold text-[#00e5b0]">{currentDifficulty}</span>
              </div>

              <div className="p-3.5 rounded-xl bg-[#141c2b] border border-[#1f2b42] flex items-center justify-between opacity-80">
                <div>
                  <div className="text-xs font-bold text-slate-300">الكتابة (Writing)</div>
                  <div className="text-[10px] text-[#8b9bb4]">دون اتصال بالإنترنت</div>
                </div>
                <span className="text-xs text-slate-400 font-bold">غير مقاس</span>
              </div>

              <div className="p-3.5 rounded-xl bg-[#141c2b] border border-[#1f2b42] flex items-center justify-between opacity-80">
                <div>
                  <div className="text-xs font-bold text-slate-300">التحدث والنطق (Speaking)</div>
                  <div className="text-[10px] text-[#8b9bb4]">دون اتصال بالإنترنت</div>
                </div>
                <span className="text-xs text-slate-400 font-bold">غير مقاس</span>
              </div>
            </div>
          </div>

          {/* Mandatory Disclaimer */}
          <div className="p-4 rounded-2xl bg-[#101b2a] border border-[#00e5b0]/30 flex items-start gap-3">
            <Info className="w-5 h-5 text-[#00e5b0] shrink-0 mt-0.5" />
            <div className="text-xs text-slate-300 leading-relaxed space-y-1">
              <p>
                <strong>تنبيه إرشادي:</strong> هذا الاختبار تقييم مبدئي إرشادي لتخصيص خطتك الدراسية ودروسك ولا يعتبر شهادة رسمية.
              </p>
              <p className="text-[#00e5b0] font-bold">
                • يمكنك إعادة هذا الاختبار بعد مرور 30 يوماً لقياس التطور الفعلي لمستواك.
              </p>
            </div>
          </div>

          <div className="flex gap-3">
            <button
              onClick={handleReset}
              className="flex-1 py-3.5 rounded-2xl bg-[#141c2b] border border-[#263248] text-white text-xs font-bold transition hover:bg-[#182337] cursor-pointer"
            >
              إعادة الاختبار من البداية
            </button>
            <button
              onClick={() => alert('تم حفظ النتيجة وتخصيص الخطة بناءً عليها!')}
              className="flex-1 py-3.5 rounded-2xl bg-[#00e5b0] hover:bg-[#00c799] text-[#0b0f19] text-xs font-black transition cursor-pointer shadow-lg shadow-[#00e5b0]/20"
            >
              اعتماد الخطة وبدء الدروس
            </button>
          </div>
        </div>
      )}
    </div>
  );
}
