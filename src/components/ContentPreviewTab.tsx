import { useState } from 'react';
import { BookOpen, HelpCircle, Volume2, MessageSquare, Check, Sparkles, Filter } from 'lucide-react';
import { SAMPLE_PLACEMENT_QUESTIONS, HOBBIES_SEED } from '../data/mockData';

export function ContentPreviewTab() {
  const [subTab, setSubTab] = useState<'quiz' | 'hobbies'>('quiz');
  const [selectedSkill, setSelectedSkill] = useState<string>('all');
  const [selectedHobby, setSelectedHobby] = useState(HOBBIES_SEED[0]);

  const filteredQuestions = SAMPLE_PLACEMENT_QUESTIONS.filter(
    (q) => selectedSkill === 'all' || q.skill === selectedSkill
  );

  return (
    <div className="space-y-6">
      {/* Tab Switcher */}
      <div className="flex items-center justify-between border-b border-slate-800 pb-4">
        <div className="flex items-center gap-3">
          <button
            onClick={() => setSubTab('quiz')}
            className={`flex items-center gap-2 px-4 py-2 rounded-xl text-xs sm:text-sm font-bold transition cursor-pointer ${
              subTab === 'quiz'
                ? 'bg-amber-500 text-slate-950 shadow-md shadow-amber-500/20'
                : 'text-slate-400 hover:text-white bg-slate-900 border border-slate-800'
            }`}
          >
            <HelpCircle className="w-4 h-4" />
            <span>بنك أسئلة تحديد المستوى (30 سؤالاً أصلياً)</span>
          </button>
          <button
            onClick={() => setSubTab('hobbies')}
            className={`flex items-center gap-2 px-4 py-2 rounded-xl text-xs sm:text-sm font-bold transition cursor-pointer ${
              subTab === 'hobbies'
                ? 'bg-amber-500 text-slate-950 shadow-md shadow-amber-500/20'
                : 'text-slate-400 hover:text-white bg-slate-900 border border-slate-800'
            }`}
          >
            <BookOpen className="w-4 h-4" />
            <span>الهوايات الثلاث والدروس التأسيسية (A1)</span>
          </button>
        </div>
      </div>

      {subTab === 'quiz' ? (
        <div className="space-y-6">
          {/* Quiz Header & Notice */}
          <div className="bg-slate-900 border border-slate-800 rounded-3xl p-6 sm:p-8">
            <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
              <div>
                <h3 className="text-xl font-bold text-white flex items-center gap-2">
                  <Sparkles className="w-5 h-5 text-amber-400" />
                  <span>بنك أسئلة تحديد المستوى الأولي والتكيفي</span>
                </h3>
                <p className="text-xs sm:text-sm text-slate-400 mt-1 max-w-2xl leading-relaxed">
                  30 سؤالاً سياقياً أصلياً بالكامل (غير منقولة من اختبارات محمية) مصممة لتحديد المستوى المبدئي بدقة إرشادية، مع إمكانية إعادة الاختبار كل 30 يوماً.
                </p>
              </div>
              <div className="text-xs px-3.5 py-1.5 rounded-full bg-slate-950 border border-slate-700 text-amber-300 font-medium self-start">
                الكتابة والتحدث: «غير مقاس» في البداية دون اتصال
              </div>
            </div>

            {/* Skill Filters */}
            <div className="flex items-center gap-2 mt-6 overflow-x-auto pb-1 scrollbar-none">
              <Filter className="w-4 h-4 text-slate-500 ml-1 shrink-0" />
              {[
                { id: 'all', label: 'جميع الأسئلة' },
                { id: 'vocabulary', label: 'المفردات (10 أسئلة)' },
                { id: 'grammar', label: 'القواعد والاستعمال (10 أسئلة)' },
                { id: 'reading', label: 'القراءة والاستيعاب (5 أسئلة)' },
                { id: 'listening', label: 'الاستماع والفهم (5 أسئلة)' },
              ].map((filter) => (
                <button
                  key={filter.id}
                  onClick={() => setSelectedSkill(filter.id)}
                  className={`px-3 py-1.5 rounded-xl text-xs font-medium transition cursor-pointer whitespace-nowrap ${
                    selectedSkill === filter.id
                      ? 'bg-slate-100 text-slate-950 font-bold'
                      : 'bg-slate-950 border border-slate-800 text-slate-400 hover:text-white'
                  }`}
                >
                  {filter.label}
                </button>
              ))}
            </div>
          </div>

          {/* Questions Grid */}
          <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
            {filteredQuestions.map((q, idx) => (
              <div
                key={q.id}
                className="bg-slate-900/80 border border-slate-800 rounded-2xl p-5 space-y-3 relative group hover:border-slate-700 transition"
              >
                <div className="flex items-center justify-between">
                  <span className="text-[10px] font-mono px-2 py-0.5 rounded bg-slate-800 text-slate-300">
                    {q.id} • {q.level}
                  </span>
                  <span className="text-xs font-semibold text-amber-400 capitalize">
                    {q.skill === 'vocabulary' && 'مفردات'}
                    {q.skill === 'grammar' && 'قواعد'}
                    {q.skill === 'reading' && 'قراءة سياقية'}
                    {q.skill === 'listening' && 'استماع صوتي'}
                  </span>
                </div>

                {q.context && (
                  <div className="text-xs p-3 rounded-xl bg-slate-950 text-slate-300 font-serif italic border border-slate-800/80" dir="ltr">
                    "{q.context}"
                  </div>
                )}

                <div className="text-sm font-medium text-white" dir="ltr">
                  {q.question}
                </div>

                <div className="grid grid-cols-2 gap-2 pt-1" dir="ltr">
                  {q.options.map((opt, oIdx) => (
                    <div
                      key={oIdx}
                      className={`text-xs p-2 rounded-xl border flex items-center justify-between font-mono ${
                        oIdx === q.correct_index
                          ? 'bg-emerald-500/10 border-emerald-500/50 text-emerald-300 font-bold'
                          : 'bg-slate-950 border-slate-800/80 text-slate-400'
                      }`}
                    >
                      <span>{opt}</span>
                      {oIdx === q.correct_index && (
                        <Check className="w-3.5 h-3.5 text-emerald-400 shrink-0" />
                      )}
                    </div>
                  ))}
                </div>

                <div className="pt-2 border-t border-slate-800 text-[11px] text-slate-400 leading-relaxed">
                  💡 {q.explanation_ar}
                </div>
              </div>
            ))}
          </div>
        </div>
      ) : (
        <div className="space-y-6">
          {/* Hobbies Selector */}
          <div className="grid grid-cols-1 sm:grid-cols-3 gap-3">
            {HOBBIES_SEED.map((h) => {
              const isSelected = selectedHobby.key === h.key;
              return (
                <button
                  key={h.key}
                  onClick={() => setSelectedHobby(h)}
                  className={`p-4 rounded-2xl border text-right transition cursor-pointer ${
                    isSelected
                      ? 'bg-amber-500/15 border-amber-500 text-amber-300 shadow'
                      : 'bg-slate-900 border-slate-800 text-slate-400 hover:bg-slate-800/50'
                  }`}
                >
                  <div className="text-sm font-bold text-white">{h.name_ar}</div>
                  <div className="text-xs font-mono text-slate-400 mt-0.5">{h.name_en}</div>
                  <div className="text-[11px] text-amber-400/80 mt-2">
                    الدرس التأسيسي الأول • المستوى {h.sampleLesson.cefr_level}
                  </div>
                </button>
              );
            })}
          </div>

          {/* Selected Hobby Lesson Preview */}
          <div className="bg-slate-900 border border-slate-800 rounded-3xl p-6 sm:p-8 space-y-6">
            <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-3 pb-4 border-b border-slate-800">
              <div>
                <span className="text-[11px] font-bold text-amber-400 uppercase tracking-wider">
                  الوحدة 1 • الدرس 1 (CEFR: {selectedHobby.sampleLesson.cefr_level})
                </span>
                <h3 className="text-xl font-bold text-white mt-1">
                  {selectedHobby.sampleLesson.title_ar}
                </h3>
                <p className="text-xs font-mono text-slate-400 mt-0.5">
                  {selectedHobby.sampleLesson.title_en}
                </p>
              </div>
              <div className="flex items-center gap-2">
                <span className="text-xs px-3 py-1 rounded-full bg-slate-800 text-slate-300 font-medium">
                  ⏱️ {selectedHobby.sampleLesson.estimated_minutes} دقيقة
                </span>
              </div>
            </div>

            {/* 8 Vocabulary Items */}
            <div>
              <h4 className="text-sm font-bold text-slate-200 mb-3 flex items-center justify-between">
                <span>المفردات الثماني المستهدفة (حد أقصى 8 كلمات):</span>
                <span className="text-xs text-amber-400 font-normal">مع الصوت والمثال و Collocation</span>
              </h4>
              <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-3">
                {selectedHobby.sampleLesson.vocabulary.map((v, i) => (
                  <div key={i} className="p-3.5 rounded-2xl bg-slate-950 border border-slate-800 space-y-1.5">
                    <div className="flex items-center justify-between">
                      <span className="font-bold text-white text-sm" dir="ltr">{v.word_en}</span>
                      <Volume2 className="w-3.5 h-3.5 text-amber-400 cursor-pointer hover:scale-110 transition" />
                    </div>
                    <div className="text-[11px] font-mono text-slate-500" dir="ltr">{v.phonetic}</div>
                    <div className="text-xs text-amber-300 font-medium">{v.meaning_ar}</div>
                    <div className="text-[11px] text-slate-400 pt-1 border-t border-slate-900" dir="ltr">
                      "{v.example_sentence_en}"
                    </div>
                    <div className="text-[10px] text-emerald-400/80 font-mono" dir="ltr">
                      + {v.collocation_en}
                    </div>
                  </div>
                ))}
              </div>
            </div>

            {/* 5 Practical Phrases */}
            <div>
              <h4 className="text-sm font-bold text-slate-200 mb-3">
                العبارات العملية الخمس (Practical Phrases):
              </h4>
              <div className="space-y-2">
                {selectedHobby.sampleLesson.phrases.map((p, i) => (
                  <div key={i} className="p-3 rounded-2xl bg-slate-950 border border-slate-800 flex flex-col sm:flex-row sm:items-center justify-between gap-2">
                    <div>
                      <div className="font-semibold text-white text-xs sm:text-sm" dir="ltr">
                        {p.phrase_en}
                      </div>
                      <div className="text-xs text-amber-300/90 mt-0.5">
                        {p.phrase_ar}
                      </div>
                    </div>
                    <div className="text-[11px] text-slate-400 bg-slate-900 px-3 py-1 rounded-xl self-start sm:self-auto">
                      💡 {p.usage_note_ar}
                    </div>
                  </div>
                ))}
              </div>
            </div>

            {/* 6-line Dialogue */}
            <div>
              <h4 className="text-sm font-bold text-slate-200 mb-3 flex items-center gap-2">
                <MessageSquare className="w-4 h-4 text-cyan-400" />
                <span>حوار الدرس الواقعي (6 أسطر): {selectedHobby.sampleLesson.dialogue.title_ar}</span>
              </h4>
              <div className="p-4 rounded-2xl bg-slate-950 border border-slate-800 space-y-3">
                {selectedHobby.sampleLesson.dialogue.lines.map((line, i) => (
                  <div key={i} className="flex items-start gap-3 text-xs">
                    <span className="w-16 shrink-0 font-bold text-amber-400 text-left font-mono" dir="ltr">
                      {line.speaker}:
                    </span>
                    <div className="space-y-0.5">
                      <div className="text-white font-medium" dir="ltr">
                        {line.text_en}
                      </div>
                      <div className="text-[11px] text-slate-400">
                        {line.text_ar}
                      </div>
                    </div>
                  </div>
                ))}
              </div>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
