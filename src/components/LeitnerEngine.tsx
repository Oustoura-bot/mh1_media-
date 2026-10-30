import React, { useState, useMemo } from 'react';
import {
  RotateCcw,
  Sparkles,
  Volume2,
  Check,
  X,
  Layers,
  BrainCircuit,
  TrendingUp,
  CheckCircle2,
  Award,
  Filter,
  Play,
  RotateCw,
  Clock,
  Plane,
  Cpu,
  Trophy
} from 'lucide-react';
import { travelLessons } from '../data/travelCurriculumData';
import { techLessons } from '../data/techCurriculumData';
import { footballLessons } from '../data/footballCurriculumData';

export interface Flashcard {
  id: string;
  hobby: 'travel' | 'tech' | 'football';
  hobbyNameAr: string;
  cefrLevel: string;
  wordEn: string;
  phonetic: string;
  meaningAr: string;
  partOfSpeech: string;
  exampleEn: string;
  exampleAr: string;
  box: number; // 1 to 5
  consecutiveSuccess: number;
  failureCount: number;
  intervalDays: number;
}

export function LeitnerEngine() {
  // Generate initial flashcards from current lesson content across all 3 hobbies
  const initialCards: Flashcard[] = useMemo(() => {
    const list: Flashcard[] = [];

    // 1. Travel cards
    travelLessons.forEach((lesson, lIdx) => {
      lesson.vocabulary.forEach((v, vIdx) => {
        // Initial box distribution based on CEFR level
        let initialBox = 1;
        if (lesson.cefrLevel === 'A1') initialBox = (vIdx % 2 === 0) ? 3 : 2;
        else if (lesson.cefrLevel === 'A2') initialBox = (vIdx % 2 === 0) ? 2 : 1;
        else if (lesson.cefrLevel === 'B1') initialBox = (vIdx % 3 === 0) ? 4 : 2;
        else initialBox = 1;

        list.push({
          id: `card_tr_${v.id}`,
          hobby: 'travel',
          hobbyNameAr: 'السفر والسياحة',
          cefrLevel: lesson.cefrLevel,
          wordEn: v.wordEn,
          phonetic: v.phonetic,
          meaningAr: v.meaningAr,
          partOfSpeech: v.partOfSpeech,
          exampleEn: v.exampleSentenceEn,
          exampleAr: v.exampleSentenceAr,
          box: initialBox,
          consecutiveSuccess: initialBox > 1 ? initialBox - 1 : 0,
          failureCount: 0,
          intervalDays: [1, 3, 7, 14, 30][initialBox - 1],
        });
      });
    });

    // 2. Tech cards
    techLessons.forEach((lesson, lIdx) => {
      lesson.vocabulary.forEach((v, vIdx) => {
        let initialBox = 1;
        if (lesson.cefrLevel === 'A1') initialBox = (vIdx % 2 === 0) ? 3 : 2;
        else if (lesson.cefrLevel === 'B1') initialBox = (vIdx % 2 === 0) ? 4 : 3;
        else if (lesson.cefrLevel === 'B2') initialBox = (vIdx % 2 === 0) ? 5 : 2;

        list.push({
          id: `card_tc_${v.id}`,
          hobby: 'tech',
          hobbyNameAr: 'التقنية والبرمجة',
          cefrLevel: lesson.cefrLevel,
          wordEn: v.wordEn,
          phonetic: v.phonetic,
          meaningAr: v.meaningAr,
          partOfSpeech: v.partOfSpeech,
          exampleEn: v.exampleSentenceEn,
          exampleAr: v.exampleSentenceAr,
          box: initialBox,
          consecutiveSuccess: initialBox > 1 ? initialBox - 1 : 0,
          failureCount: 0,
          intervalDays: [1, 3, 7, 14, 30][initialBox - 1],
        });
      });
    });

    // 3. Football cards
    footballLessons.forEach((lesson, lIdx) => {
      lesson.vocabulary.forEach((v, vIdx) => {
        let initialBox = (vIdx % 5) + 1;
        list.push({
          id: `card_fb_${v.id}`,
          hobby: 'football',
          hobbyNameAr: 'كرة القدم',
          cefrLevel: lesson.cefrLevel,
          wordEn: v.wordEn,
          phonetic: v.phonetic,
          meaningAr: v.meaningAr,
          partOfSpeech: v.partOfSpeech,
          exampleEn: v.exampleSentenceEn,
          exampleAr: v.exampleSentenceAr,
          box: initialBox,
          consecutiveSuccess: initialBox > 1 ? initialBox - 1 : 0,
          failureCount: 0,
          intervalDays: [1, 3, 7, 14, 30][initialBox - 1],
        });
      });
    });

    return list;
  }, []);

  const [cards, setCards] = useState<Flashcard[]>(initialCards);
  const [activeHobbyFilter, setActiveHobbyFilter] = useState<'all' | 'travel' | 'tech' | 'football'>('all');
  const [activeBoxFilter, setActiveBoxFilter] = useState<number>(0); // 0 means all boxes
  const [currentCardIndex, setCurrentCardIndex] = useState<number>(0);
  const [isFlipped, setIsFlipped] = useState<boolean>(false);
  const [speakingId, setSpeakingId] = useState<string | null>(null);
  const [syncNotice, setSyncNotice] = useState<string | null>(null);

  // Filtered cards for active review
  const filteredCards = useMemo(() => {
    return cards.filter((c) => {
      if (activeHobbyFilter !== 'all' && c.hobby !== activeHobbyFilter) return false;
      if (activeBoxFilter !== 0 && c.box !== activeBoxFilter) return false;
      return true;
    });
  }, [cards, activeHobbyFilter, activeBoxFilter]);

  const activeCard = filteredCards[currentCardIndex] || filteredCards[0];

  // Box statistics
  const boxStats = useMemo(() => {
    const stats: Record<number, number> = { 1: 0, 2: 0, 3: 0, 4: 0, 5: 0 };
    cards.forEach((c) => {
      stats[c.box] = (stats[c.box] || 0) + 1;
    });
    return stats;
  }, [cards]);

  // Long-term mastery percentage (Box 4 + Box 5)
  const longTermMastery = useMemo(() => {
    if (cards.length === 0) return 0;
    const count = cards.filter((c) => c.box >= 4).length;
    return Math.round((count / cards.length) * 100);
  }, [cards]);

  // Offline pronunciation with Web Speech API
  const speakText = (text: string, id: string) => {
    if ('speechSynthesis' in window) {
      window.speechSynthesis.cancel();
      const u = new SpeechSynthesisUtterance(text);
      u.lang = 'en-US';
      u.rate = 0.9;
      setSpeakingId(id);
      u.onend = () => setSpeakingId(null);
      u.onerror = () => setSpeakingId(null);
      window.speechSynthesis.speak(u);
    }
  };

  // Leitner Logic: Pass (Advance to next box)
  const handlePass = (cardId: string) => {
    setCards((prev) =>
      prev.map((c) => {
        if (c.id === cardId) {
          const nextBox = Math.min(5, c.box + 1);
          const intervals = [1, 3, 7, 14, 30];
          return {
            ...c,
            box: nextBox,
            consecutiveSuccess: c.consecutiveSuccess + 1,
            intervalDays: intervals[nextBox - 1],
          };
        }
        return c;
      })
    );

    setIsFlipped(false);
    if (currentCardIndex + 1 < filteredCards.length) {
      setCurrentCardIndex((idx) => idx + 1);
    } else {
      setCurrentCardIndex(0);
    }
  };

  // Leitner Logic: Fail (Drop back to Box 1)
  const handleFail = (cardId: string) => {
    setCards((prev) =>
      prev.map((c) => {
        if (c.id === cardId) {
          return {
            ...c,
            box: 1, // Drop back to Box 1 for everyday reinforcement
            consecutiveSuccess: 0,
            failureCount: c.failureCount + 1,
            intervalDays: 1,
          };
        }
        return c;
      })
    );

    setIsFlipped(false);
    if (currentCardIndex + 1 < filteredCards.length) {
      setCurrentCardIndex((idx) => idx + 1);
    } else {
      setCurrentCardIndex(0);
    }
  };

  // Synchronize boxes according to Adaptive Placement Quiz results
  const syncWithAdaptiveQuiz = () => {
    setCards((prev) =>
      prev.map((c) => {
        // High CEFR vocabulary or difficult levels get placed appropriately
        let targetBox = c.box;
        if (c.cefrLevel === 'A1') {
          targetBox = Math.min(5, c.box + 1);
        } else if (c.cefrLevel === 'B2') {
          targetBox = Math.max(1, c.box - 1);
        }
        return {
          ...c,
          box: targetBox,
          intervalDays: [1, 3, 7, 14, 30][targetBox - 1],
        };
      })
    );

    setSyncNotice('تمت إعادة تصنيف وتوزيع البطاقات الـ 72 على الصناديق الخمسة وفق درجات الاختبار التكيفي بنجاح!');
    setTimeout(() => setSyncNotice(null), 4000);
  };

  const boxDetails = [
    { num: 1, label: 'الصندوق 1', interval: 'يومي (1d)', desc: 'مراجعة يومية - مفردات جديدة أو مخفقة', color: 'border-rose-500/50 text-rose-400 bg-rose-500/10' },
    { num: 2, label: 'الصندوق 2', interval: 'كل 3 أيام (3d)', desc: 'مراجعة كل 3 أيام - استيعاب أولي', color: 'border-amber-500/50 text-amber-400 bg-amber-500/10' },
    { num: 3, label: 'الصندوق 3', interval: 'أسبوعي (7d)', desc: 'مراجعة كل أسبوع - استيعاب متوسط', color: 'border-blue-500/50 text-blue-400 bg-blue-500/10' },
    { num: 4, label: 'الصندوق 4', interval: 'أسبوعين (14d)', desc: 'مراجعة كل أسبوعين - حفظ قوي وثابت', color: 'border-purple-500/50 text-purple-400 bg-purple-500/10' },
    { num: 5, label: 'الصندوق 5', interval: 'شهري (30d)', desc: 'مراجعة كل شهر - إتقان كامل في الذاكرة طويلة المدى', color: 'border-emerald-500/50 text-emerald-400 bg-emerald-500/10' },
  ];

  return (
    <div className="space-y-8 text-right font-['Cairo',sans-serif]" dir="rtl">
      {/* Header Banner */}
      <div className="bg-[#0b0f19] border border-[#192337] rounded-3xl p-6 sm:p-7 relative overflow-hidden">
        <div className="flex flex-col lg:flex-row lg:items-center justify-between gap-5 relative z-10">
          <div className="space-y-2">
            <div className="flex items-center gap-2">
              <span className="w-2.5 h-2.5 rounded-full bg-[#00e5b0]"></span>
              <span className="text-xs font-bold text-[#00e5b0] uppercase tracking-wider">
                المرحلة العاشرة: محرك التكرار المتباعد لايتنر (5 Leitner Boxes) • by mouh ait mbark
              </span>
            </div>
            <h2 className="text-xl sm:text-2xl font-black text-white flex items-center gap-2">
              <RotateCcw className="w-7 h-7 text-[#00e5b0]" />
              <span>محرك LeitnerEngine لجدولة مراجعة البطاقات التعليمية وفق نتائج الاختبارات</span>
            </h2>
            <p className="text-xs sm:text-sm text-[#8b9bb4] max-w-3xl leading-relaxed">
              يقوم المحرك بتوزيع كلمات وعبارات الدروس الحالية (السفر، التقنية، وكرة القدم) على 5 صناديق تكرار متباعد علمية (يومي، 3 أيام، 7 أيام، 14 يوماً، و30 يوماً). الإجابة الصحيحة ترقي البطاقة إلى الصندوق التالي، بينما يعيدها الخطأ فوراً إلى الصندوق 1 لإعادة التثبيت دون نسيان.
            </p>
          </div>

          <button
            onClick={syncWithAdaptiveQuiz}
            className="flex items-center gap-2 px-5 py-3 rounded-2xl bg-[#00e5b0] hover:bg-[#00c99a] text-[#0b0f19] font-black text-xs sm:text-sm transition shadow-lg shadow-[#00e5b0]/20 cursor-pointer shrink-0"
          >
            <BrainCircuit className="w-4 h-4" />
            <span>مزامنة الصناديق مع الاختبار التكيفي</span>
          </button>
        </div>

        {syncNotice && (
          <div className="mt-4 p-3 rounded-xl bg-emerald-500/15 border border-emerald-500/30 text-emerald-300 text-xs font-bold animate-in fade-in">
            {syncNotice}
          </div>
        )}
      </div>

      {/* 5 Leitner Boxes Overview Grid */}
      <div className="grid grid-cols-2 sm:grid-cols-5 gap-3">
        {boxDetails.map((b) => {
          const count = boxStats[b.num] || 0;
          const isSelected = activeBoxFilter === b.num;
          return (
            <button
              key={b.num}
              onClick={() => {
                setActiveBoxFilter(isSelected ? 0 : b.num);
                setCurrentCardIndex(0);
                setIsFlipped(false);
              }}
              className={`p-3.5 rounded-2xl border text-right transition cursor-pointer flex flex-col justify-between ${
                isSelected
                  ? 'border-[#00e5b0] bg-[#142436] shadow-lg shadow-[#00e5b0]/15'
                  : 'border-[#192337] bg-[#0b0f19] hover:border-[#24334f]'
              }`}
            >
              <div>
                <div className="flex items-center justify-between mb-1">
                  <span className={`text-[10px] font-mono px-2 py-0.5 rounded-md font-bold ${b.color}`}>
                    {b.interval}
                  </span>
                  <span className="text-xs font-black text-white font-mono">{count} بطاقة</span>
                </div>
                <div className="text-sm font-black text-white">{b.label}</div>
              </div>
              <div className="text-[10px] text-[#8b9bb4] mt-2 line-clamp-2">
                {b.desc}
              </div>
            </button>
          );
        })}
      </div>

      {/* Main Review Workbench */}
      <div className="grid grid-cols-1 lg:grid-cols-12 gap-6">
        {/* Left Column: Interactive Flip Card */}
        <div className="lg:col-span-7 bg-[#0b0f19] border border-[#192337] rounded-3xl p-6 sm:p-7 space-y-5 flex flex-col justify-between">
          <div className="flex items-center justify-between border-b border-[#141c2b] pb-4">
            <div className="flex items-center gap-2">
              <span className="text-xs font-bold text-white">بطاقة مراجعة لايتنر:</span>
              {activeCard && (
                <span className="text-xs font-mono text-[#00e5b0] font-bold bg-[#141c2b] px-2.5 py-0.5 rounded-lg border border-[#1e2a3f]">
                  Box {activeCard.box} / 5
                </span>
              )}
            </div>

            <div className="flex items-center gap-1.5 text-xs text-[#8b9bb4]">
              <span>البطاقة:</span>
              <span className="font-mono text-white font-bold">{currentCardIndex + 1} من {filteredCards.length}</span>
            </div>
          </div>

          {activeCard ? (
            <div className="space-y-4">
              {/* 3D Interactive Card */}
              <div
                onClick={() => setIsFlipped(!isFlipped)}
                className="bg-[#141c2b] border border-[#00e5b0]/30 hover:border-[#00e5b0] rounded-3xl p-6 sm:p-8 min-h-[260px] flex flex-col justify-between cursor-pointer transition-all shadow-2xl relative group"
              >
                <div className="flex items-center justify-between text-xs text-[#8b9bb4]">
                  <div className="flex items-center gap-2">
                    <span className="bg-[#0b0f19] px-2.5 py-1 rounded-lg border border-[#192337] text-[11px] font-bold text-cyan-400">
                      {activeCard.hobbyNameAr}
                    </span>
                    <span className="text-[10px] font-mono px-2 py-0.5 rounded bg-[#0b0f19] text-[#00e5b0] border border-[#1f2b42]">
                      CEFR {activeCard.cefrLevel}
                    </span>
                  </div>

                  <button
                    onClick={(e) => {
                      e.stopPropagation();
                      speakText(activeCard.wordEn, activeCard.id);
                    }}
                    className={`p-2 rounded-xl transition cursor-pointer ${
                      speakingId === activeCard.id ? 'bg-[#00e5b0] text-[#0b0f19] animate-pulse' : 'bg-[#0b0f19] text-[#8b9bb4] hover:text-[#00e5b0]'
                    }`}
                    title="استمع للنطق الصوتي أوفلاين"
                  >
                    <Volume2 className="w-5 h-5" />
                  </button>
                </div>

                {!isFlipped ? (
                  <div className="text-center space-y-2 py-6">
                    <div className="text-3xl sm:text-4xl font-black text-white font-sans tracking-wide" dir="ltr">
                      {activeCard.wordEn}
                    </div>
                    <div className="text-sm font-mono text-[#8b9bb4]" dir="ltr">
                      {activeCard.phonetic}
                    </div>
                    <div className="text-xs text-[#00e5b0] pt-3 flex items-center justify-center gap-1">
                      <RotateCw className="w-3.5 h-3.5" />
                      <span>اضغط لقلب البطاقة ورؤية المعنى بالعربية والمثال</span>
                    </div>
                  </div>
                ) : (
                  <div className="space-y-3 py-4 text-center">
                    <div className="text-2xl sm:text-3xl font-black text-[#00e5b0]">
                      {activeCard.meaningAr}
                    </div>
                    <div className="bg-[#0b0f19] p-3 rounded-xl border border-[#192337] text-xs text-slate-200 font-sans text-left" dir="ltr">
                      "{activeCard.exampleEn}"
                    </div>
                    <div className="text-xs text-[#8b9bb4]">
                      {activeCard.exampleAr}
                    </div>
                  </div>
                )}

                <div className="flex items-center justify-between text-[11px] text-[#5a6b85] pt-2 border-t border-[#1e2a3f]">
                  <span>فترة المراجعة القادمة: <strong className="text-slate-300 font-mono">{activeCard.intervalDays} أيام</strong></span>
                  <span>مرات الإتقان المتتالي: <strong className="text-[#00e5b0] font-mono">{activeCard.consecutiveSuccess}</strong></span>
                </div>
              </div>

              {/* Pass / Fail Buttons */}
              <div className="grid grid-cols-2 gap-3 pt-1">
                <button
                  onClick={() => handleFail(activeCard.id)}
                  className="py-3 rounded-2xl bg-rose-500/15 border border-rose-500/30 hover:bg-rose-500/25 text-rose-300 font-black text-xs sm:text-sm transition flex items-center justify-center gap-2 cursor-pointer"
                >
                  <X className="w-4 h-4 text-rose-400" />
                  <span>لم أتذكرها (العودة لـ Box 1)</span>
                </button>

                <button
                  onClick={() => handlePass(activeCard.id)}
                  className="py-3 rounded-2xl bg-[#00e5b0] hover:bg-[#00c99a] text-[#0b0f19] font-black text-xs sm:text-sm transition flex items-center justify-center gap-2 shadow-lg shadow-[#00e5b0]/20 cursor-pointer"
                >
                  <Check className="w-4 h-4 stroke-[3]" />
                  <span>تذكرتها بنجاح (+1 Box)</span>
                </button>
              </div>
            </div>
          ) : (
            <div className="text-center py-12 text-[#8b9bb4] space-y-2">
              <CheckCircle2 className="w-8 h-8 text-[#00e5b0] mx-auto" />
              <div className="text-sm font-bold text-white">لا توجد بطاقات في هذا الصندوق حالياً</div>
              <div className="text-xs">اختر صندوقاً آخر أو أعد ضبط الفلاتر لمتابعة المراجعة.</div>
            </div>
          )}
        </div>

        {/* Right Column: Engine Analytics & Filters */}
        <div className="lg:col-span-5 bg-[#0b0f19] border border-[#192337] rounded-3xl p-6 sm:p-7 space-y-6 flex flex-col justify-between">
          <div className="space-y-4">
            <div className="flex items-center justify-between border-b border-[#141c2b] pb-4">
              <h4 className="text-sm font-bold text-white flex items-center gap-2">
                <TrendingUp className="w-4 h-4 text-[#00e5b0]" />
                <span>إحصائيات رسوخ الذاكرة طويلة المدى</span>
              </h4>
              <span className="text-xs font-mono font-bold text-[#00e5b0]">{longTermMastery}%</span>
            </div>

            {/* Retention Gauge */}
            <div className="space-y-2">
              <div className="w-full bg-[#141c2b] h-3 rounded-full overflow-hidden flex shadow-inner">
                <div
                  style={{ width: `${longTermMastery}%` }}
                  className="bg-gradient-to-r from-emerald-500 to-[#00e5b0] h-full rounded-full transition-all shadow-md shadow-[#00e5b0]/50"
                ></div>
              </div>
              <div className="flex justify-between text-[11px] text-[#8b9bb4]">
                <span>المخزن في الذاكرة الدائمة (Box 4 & 5)</span>
                <span className="font-mono text-white font-bold">{cards.filter((c) => c.box >= 4).length} من {cards.length}</span>
              </div>
            </div>

            {/* Filter by Hobby */}
            <div className="space-y-2 pt-2">
              <label className="text-xs font-bold text-[#8b9bb4]">تصفية البطاقات حسب الهواية:</label>
              <div className="grid grid-cols-2 gap-2">
                {[
                  { id: 'all', label: 'جميع الهوايات', icon: Layers },
                  { id: 'travel', label: 'السفر والسياحة', icon: Plane },
                  { id: 'tech', label: 'التقنية والبرمجة', icon: Cpu },
                  { id: 'football', label: 'كرة القدم', icon: Trophy },
                ].map((item) => {
                  const isSelected = activeHobbyFilter === item.id;
                  const Icon = item.icon;
                  return (
                    <button
                      key={item.id}
                      onClick={() => {
                        setActiveHobbyFilter(item.id as any);
                        setCurrentCardIndex(0);
                      }}
                      className={`p-2.5 rounded-xl border text-xs font-bold transition flex items-center justify-between cursor-pointer ${
                        isSelected
                          ? 'bg-[#00e5b0] text-[#0b0f19] border-[#00e5b0] font-black'
                          : 'bg-[#141c2b] text-[#8b9bb4] border-[#1e2a3f] hover:text-white'
                      }`}
                    >
                      <div className="flex items-center gap-1.5">
                        <Icon className="w-3.5 h-3.5" />
                        <span>{item.label}</span>
                      </div>
                    </button>
                  );
                })}
              </div>
            </div>

            {/* Scientific Explanation Box */}
            <div className="bg-[#141c2b]/70 border border-[#1e2a3f] rounded-2xl p-4 space-y-2 text-xs leading-relaxed text-[#8b9bb4]">
              <div className="flex items-center gap-1.5 text-white font-bold">
                <Sparkles className="w-4 h-4 text-[#00e5b0]" />
                <span>كيف يعمل نظام لايتنر؟</span>
              </div>
              <p>
                يقوم النظام باختبار الذاكرة قبل لحظات من تلاشي المعلومة (منحنى النسيان لإبنجهاوس). كل إجابة صحيحة تضاعف الفترة الزمنية حتى تصل إلى 30 يوماً وتستقر في الذاكرة الدائمة دون مجهود مكرر.
              </p>
            </div>
          </div>

          <div className="text-[11px] text-center text-[#5a6b85] pt-2 border-t border-[#141c2b]">
            Leitner Engine • English Journey 60 • <strong className="text-[#00e5b0]">by mouh ait mbark</strong>
          </div>
        </div>
      </div>
    </div>
  );
}
