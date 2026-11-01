import { useState } from 'react';
import { Database, Key, Link as LinkIcon, Check, Copy, Filter, Sparkles, Layers, ShieldCheck } from 'lucide-react';
import { DATABASE_TABLES, TableSchema } from '../types/database';

export function DatabaseSchemaTab() {
  const [selectedCategory, setSelectedCategory] = useState<string>('all');
  const [selectedTable, setSelectedTable] = useState<TableSchema>(DATABASE_TABLES[0]);
  const [copiedSql, setCopiedSql] = useState<boolean>(false);

  const categories = [
    { id: 'all', label: 'كل الجداول (21)' },
    { id: 'user', label: 'المستخدم والخطط (3)' },
    { id: 'content', label: 'الدروس والمحتوى (7)' },
    { id: 'assessment', label: 'الاختبارات والإتقان (4)' },
    { id: 'spaced_repetition', label: 'التكرار والتقدم (2)' },
    { id: 'tutor', label: 'المعلم الذكي (2)' },
    { id: 'settings', label: 'الصوت والإعدادات (3)' },
  ];

  const filteredTables = DATABASE_TABLES.filter((t) => {
    if (selectedCategory === 'all') return true;
    if (selectedCategory === 'settings') return t.category === 'settings' || t.name === 'audio_assets';
    return t.category === selectedCategory;
  });

  const generateFullDdl = () => {
    return `-- SQLite DDL Schema for English Journey 60 (رحلة الإنجليزية 60)
-- 21 Tables with Foreign Keys, Cascades & High Performance Indexes
PRAGMA foreign_keys = ON;

${DATABASE_TABLES.map((t) => {
  const colDefs = t.columns.map((c) => {
    let def = `  ${c.name} ${c.type}`;
    if (c.isPrimary) def += ' PRIMARY KEY';
    if (!c.isNullable && !c.isPrimary) def += ' NOT NULL';
    if (c.defaultValue) def += ` DEFAULT ${c.defaultValue}`;
    if (c.foreignKey) {
      def += ` REFERENCES ${c.foreignKey.table}(${c.foreignKey.column})`;
      if (c.foreignKey.onDelete) def += ` ON DELETE ${c.foreignKey.onDelete}`;
    }
    return def;
  }).join(',\n');

  const idxDefs = t.indexes.length > 0 ? '\n' + t.indexes.join('\n') : '';

  return `CREATE TABLE IF NOT EXISTS ${t.name} (\n${colDefs}\n);\n${idxDefs}`;
}).join('\n\n')}`;
  };

  const handleCopyDdl = () => {
    navigator.clipboard.writeText(generateFullDdl());
    setCopiedSql(true);
    setTimeout(() => setCopiedSql(false), 2000);
  };

  return (
    <div className="space-y-6 text-right font-['Cairo',sans-serif]">
      {/* Top Banner */}
      <div className="bg-[#0b0f19] border border-[#192337] rounded-3xl p-6 sm:p-8 flex flex-col md:flex-row md:items-center justify-between gap-5">
        <div>
          <div className="flex items-center gap-2 text-xs font-bold text-[#00e5b0] mb-1">
            <Sparkles className="w-4 h-4" />
            <span>SQLite Local Storage Engine • المرحلة الأولى</span>
          </div>
          <h2 className="text-xl sm:text-2xl font-black text-white">
            مخطط قاعدة البيانات المحلية (21 كياناً وجدولاً علائقياً)
          </h2>
          <p className="text-xs sm:text-sm text-[#8b9bb4] mt-1.5 max-w-2xl leading-relaxed">
            تم بناء المخطط وفق قواعد النموذج العلائقي الصارم مع تفعيل المفاتيح الأجنبية بالحذف المتتالي (CASCADE) وفهارس تسريع الاستعلامات لضمان أداء فوري وسلس على أجهزة Android الضعيفة دون استهلاك الذاكرة.
          </p>
        </div>
        <div className="flex items-center gap-2 shrink-0">
          <button
            onClick={handleCopyDdl}
            className="flex items-center gap-2 px-5 py-2.5 rounded-2xl bg-[#00e5b0] hover:bg-[#00c598] text-[#0b0f19] font-black text-xs sm:text-sm transition shadow-lg shadow-[#00e5b0]/20 cursor-pointer"
          >
            {copiedSql ? <Check className="w-4 h-4" /> : <Copy className="w-4 h-4" />}
            <span>نسخ كود SQLite DDL كاملاً</span>
          </button>
        </div>
      </div>

      {/* Categories Filter */}
      <div className="flex items-center gap-2 overflow-x-auto pb-2 scrollbar-none">
        <Filter className="w-4 h-4 text-[#8b9bb4] shrink-0 ml-1" />
        {categories.map((c) => (
          <button
            key={c.id}
            onClick={() => {
              setSelectedCategory(c.id);
              const first = DATABASE_TABLES.find((t) => c.id === 'all' || t.category === c.id);
              if (first) setSelectedTable(first);
            }}
            className={`px-3.5 py-1.5 rounded-xl text-xs font-bold transition cursor-pointer whitespace-nowrap ${
              selectedCategory === c.id
                ? 'bg-[#00e5b0] text-[#0b0f19] shadow-sm'
                : 'bg-[#0b0f19] border border-[#1f2b42] text-[#8b9bb4] hover:text-white hover:bg-[#141c2b]'
            }`}
          >
            {c.label}
          </button>
        ))}
      </div>

      {/* Main Grid: Table Selector + Details View */}
      <div className="grid grid-cols-1 lg:grid-cols-12 gap-6">
        {/* Tables List */}
        <div className="lg:col-span-4 space-y-2">
          <div className="text-xs font-bold text-[#8b9bb4] px-1 mb-2">
            الجداول المتاحة ({filteredTables.length}):
          </div>
          <div className="space-y-2 max-h-[600px] overflow-y-auto pr-1">
            {filteredTables.map((t) => {
              const isSelected = selectedTable.name === t.name;
              return (
                <button
                  key={t.name}
                  onClick={() => setSelectedTable(t)}
                  className={`w-full text-right p-3.5 rounded-2xl border transition-all cursor-pointer ${
                    isSelected
                      ? 'bg-[#00e5b0]/15 border-[#00e5b0] shadow-md shadow-[#00e5b0]/10'
                      : 'bg-[#0b0f19] border-[#192337] hover:bg-[#141c2b]'
                  }`}
                >
                  <div className="flex items-center justify-between">
                    <span className="font-mono text-xs font-bold text-white" dir="ltr">
                      {t.name}
                    </span>
                    <span className="text-[10px] px-2 py-0.5 rounded-md bg-[#141c2b] text-[#00e5b0] border border-[#1f2b42] font-mono">
                      {t.columns.length} أعمدة
                    </span>
                  </div>
                  <div className="text-xs text-[#00e5b0] font-bold mt-1">
                    {t.nameAr}
                  </div>
                  <div className="text-[11px] text-[#8b9bb4] mt-0.5 line-clamp-1">
                    {t.descriptionAr}
                  </div>
                </button>
              );
            })}
          </div>
        </div>

        {/* Selected Table Details */}
        <div className="lg:col-span-8 bg-[#0b0f19] border border-[#192337] rounded-3xl p-6 sm:p-7">
          <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-3 pb-5 border-b border-[#1f2b42]">
            <div>
              <div className="flex items-center gap-2">
                <Database className="w-5 h-5 text-[#00e5b0]" />
                <h3 className="text-lg font-bold font-mono text-white" dir="ltr">
                  {selectedTable.name}
                </h3>
              </div>
              <p className="text-xs text-[#00e5b0] font-bold mt-0.5">
                {selectedTable.nameAr}
              </p>
              <p className="text-xs text-[#8b9bb4] mt-1">
                {selectedTable.descriptionAr}
              </p>
            </div>
            <span className="text-xs px-3 py-1 rounded-xl bg-[#141c2b] text-[#00e5b0] border border-[#1f2b42] font-mono self-start sm:self-auto">
              SQLite Table
            </span>
          </div>

          {/* Columns Table */}
          <div className="mt-5 overflow-x-auto rounded-2xl border border-[#1f2b42]">
            <table className="w-full text-right text-xs border-collapse">
              <thead>
                <tr className="border-b border-[#1f2b42] text-[#8b9bb4] bg-[#141c2b]">
                  <th className="p-3 font-bold">اسم العمود (Column)</th>
                  <th className="p-3 font-bold">النوع (Type)</th>
                  <th className="p-3 font-bold">المفتاح / القيد</th>
                  <th className="p-3 font-bold">الوصف والدور الوظيفي</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-[#1f2b42]/70 bg-[#0b0f19] font-mono">
                {selectedTable.columns.map((c) => (
                  <tr key={c.name} className="hover:bg-[#141c2b]/50 transition">
                    <td className="p-3 text-slate-200 font-bold flex items-center gap-1.5" dir="ltr">
                      {c.isPrimary && <Key className="w-3.5 h-3.5 text-amber-400 shrink-0" />}
                      {c.foreignKey && <LinkIcon className="w-3.5 h-3.5 text-[#00e5b0] shrink-0" />}
                      <span>{c.name}</span>
                    </td>
                    <td className="p-3 text-[#00e5b0] font-mono" dir="ltr">{c.type}</td>
                    <td className="p-3 text-[11px] font-sans">
                      {c.isPrimary && (
                        <span className="px-2 py-0.5 rounded bg-amber-500/15 text-amber-300 border border-amber-500/30 font-bold">
                          PRIMARY KEY
                        </span>
                      )}
                      {c.foreignKey && (
                        <span className="px-2 py-0.5 rounded bg-[#00e5b0]/15 text-[#00e5b0] border border-[#00e5b0]/30 font-bold" dir="ltr">
                          FK → {c.foreignKey.table}.{c.foreignKey.column} ({c.foreignKey.onDelete})
                        </span>
                      )}
                      {!c.isPrimary && !c.foreignKey && (
                        <span className="text-[#6b7c96]">
                          {c.isNullable ? 'NULL' : 'NOT NULL'}
                          {c.defaultValue ? ` DEFAULT ${c.defaultValue}` : ''}
                        </span>
                      )}
                    </td>
                    <td className="p-3 text-slate-300 font-sans text-xs">
                      {c.descriptionAr}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>

          {/* Table Indexes */}
          {selectedTable.indexes.length > 0 && (
            <div className="mt-6 pt-5 border-t border-[#1f2b42]">
              <h4 className="text-xs font-bold text-[#8b9bb4] mb-2.5">
                الفهارس والقيود لتسريع الأداء دون اتصال (Indexes & Constraints):
              </h4>
              <div className="space-y-1.5">
                {selectedTable.indexes.map((idx, i) => (
                  <div
                    key={i}
                    className="p-2.5 rounded-xl bg-[#070a12] font-mono text-[11px] text-[#00e5b0] border border-[#1f2b42]"
                    dir="ltr"
                  >
                    {idx}
                  </div>
                ))}
              </div>
            </div>
          )}
        </div>
      </div>
    </div>
  );
}
