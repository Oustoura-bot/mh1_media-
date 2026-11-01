/// مخطط قاعدة البيانات المحلية SQLite للتطبيق مع الفهارس والمفاتيح الأجنبية
class DatabaseSchema {
  static const int databaseVersion = 1;
  static const String databaseName = 'english_journey_60.db';

  /// استعلامات إنشاء الجداول الـ 21 بالكامل
  static const List<String> createTablesQueries = [
    // 1. المستخدم
    '''
    CREATE TABLE IF NOT EXISTS user_profiles (
      id TEXT PRIMARY KEY,
      display_name TEXT NOT NULL DEFAULT 'المتعلم',
      current_cefr TEXT NOT NULL DEFAULT 'preA1',
      target_cefr TEXT NOT NULL DEFAULT 'b1',
      daily_minutes INTEGER NOT NULL DEFAULT 15,
      total_days INTEGER NOT NULL DEFAULT 60,
      created_at TEXT NOT NULL,
      last_active_at TEXT NOT NULL,
      streak_days INTEGER NOT NULL DEFAULT 0,
      xp_points INTEGER NOT NULL DEFAULT 0,
      is_offline_only_accepted INTEGER NOT NULL DEFAULT 1
    );
    ''',

    // 2. أهداف التعلم
    '''
    CREATE TABLE IF NOT EXISTS learning_goals (
      id TEXT PRIMARY KEY,
      user_id TEXT NOT NULL,
      goal_type TEXT NOT NULL,
      custom_goal_text TEXT,
      target_date TEXT NOT NULL,
      FOREIGN KEY (user_id) REFERENCES user_profiles (id) ON DELETE CASCADE
    );
    ''',

    // 3. الخطة الزمنية
    '''
    CREATE TABLE IF NOT EXISTS study_plans (
      id TEXT PRIMARY KEY,
      user_id TEXT NOT NULL,
      start_date TEXT NOT NULL,
      end_date TEXT NOT NULL,
      total_days INTEGER NOT NULL,
      daily_minutes INTEGER NOT NULL,
      conservative_expected_cefr TEXT NOT NULL,
      optimistic_expected_cefr TEXT NOT NULL,
      target_cefr TEXT NOT NULL,
      last_recalculated_at TEXT NOT NULL,
      is_active INTEGER NOT NULL DEFAULT 1,
      recalculation_reason_ar TEXT NOT NULL,
      FOREIGN KEY (user_id) REFERENCES user_profiles (id) ON DELETE CASCADE
    );
    ''',

    // 4. الهوايات
    '''
    CREATE TABLE IF NOT EXISTS hobbies (
      id TEXT PRIMARY KEY,
      key TEXT UNIQUE NOT NULL,
      name_ar TEXT NOT NULL,
      name_en TEXT NOT NULL,
      icon TEXT NOT NULL,
      is_default INTEGER NOT NULL DEFAULT 1,
      is_custom INTEGER NOT NULL DEFAULT 0
    );
    ''',

    // 5. هوايات المستخدم
    '''
    CREATE TABLE IF NOT EXISTS user_hobbies (
      user_id TEXT NOT NULL,
      hobby_id TEXT NOT NULL,
      PRIMARY KEY (user_id, hobby_id),
      FOREIGN KEY (user_id) REFERENCES user_profiles (id) ON DELETE CASCADE,
      FOREIGN KEY (hobby_id) REFERENCES hobbies (id) ON DELETE CASCADE
    );
    ''',

    // 6. ملفات الصوت المحلية
    '''
    CREATE TABLE IF NOT EXISTS audio_assets (
      id TEXT PRIMARY KEY,
      local_file_path TEXT NOT NULL,
      file_size_bytes INTEGER NOT NULL DEFAULT 0,
      duration_ms INTEGER NOT NULL DEFAULT 0,
      is_bundled INTEGER NOT NULL DEFAULT 1,
      license_type TEXT NOT NULL DEFAULT 'Original / CC0'
    );
    ''',

    // 7. الدروس التعليمية
    '''
    CREATE TABLE IF NOT EXISTS lessons (
      id TEXT PRIMARY KEY,
      hobby_id TEXT NOT NULL,
      unit_number INTEGER NOT NULL,
      lesson_number INTEGER NOT NULL,
      title_ar TEXT NOT NULL,
      title_en TEXT NOT NULL,
      cefr_level TEXT NOT NULL,
      target_skill TEXT NOT NULL,
      estimated_minutes INTEGER NOT NULL DEFAULT 15,
      audio_asset_id TEXT,
      is_locked INTEGER NOT NULL DEFAULT 0,
      FOREIGN KEY (hobby_id) REFERENCES hobbies (id) ON DELETE CASCADE,
      FOREIGN KEY (audio_asset_id) REFERENCES audio_assets (id) ON DELETE SET NULL
    );
    ''',

    // 8. المفردات (حد أقصى 8 كلمات لكل درس)
    '''
    CREATE TABLE IF NOT EXISTS vocabulary_items (
      id TEXT PRIMARY KEY,
      lesson_id TEXT NOT NULL,
      word_en TEXT NOT NULL,
      phonetic TEXT,
      meaning_ar TEXT NOT NULL,
      part_of_speech TEXT NOT NULL DEFAULT 'noun',
      example_sentence_en TEXT NOT NULL,
      example_sentence_ar TEXT NOT NULL,
      audio_asset_id TEXT,
      collocation_en TEXT,
      collocation_ar TEXT,
      FOREIGN KEY (lesson_id) REFERENCES lessons (id) ON DELETE CASCADE,
      FOREIGN KEY (audio_asset_id) REFERENCES audio_assets (id) ON DELETE SET NULL
    );
    ''',

    // 9. العبارات العملية (5 عبارات لكل درس)
    '''
    CREATE TABLE IF NOT EXISTS phrases (
      id TEXT PRIMARY KEY,
      lesson_id TEXT NOT NULL,
      phrase_en TEXT NOT NULL,
      phrase_ar TEXT NOT NULL,
      usage_note_ar TEXT,
      audio_asset_id TEXT,
      FOREIGN KEY (lesson_id) REFERENCES lessons (id) ON DELETE CASCADE,
      FOREIGN KEY (audio_asset_id) REFERENCES audio_assets (id) ON DELETE SET NULL
    );
    ''',

    // 10. حوارات الدروس (6 أسطر)
    '''
    CREATE TABLE IF NOT EXISTS dialogues (
      id TEXT PRIMARY KEY,
      lesson_id TEXT NOT NULL,
      title_ar TEXT NOT NULL,
      audio_asset_id TEXT,
      FOREIGN KEY (lesson_id) REFERENCES lessons (id) ON DELETE CASCADE,
      FOREIGN KEY (audio_asset_id) REFERENCES audio_assets (id) ON DELETE SET NULL
    );
    ''',

    // 11. أسطر الحوار
    '''
    CREATE TABLE IF NOT EXISTS dialogue_lines (
      id TEXT PRIMARY KEY,
      dialogue_id TEXT NOT NULL,
      speaker_name TEXT NOT NULL,
      line_order INTEGER NOT NULL,
      text_en TEXT NOT NULL,
      text_ar TEXT NOT NULL,
      audio_asset_id TEXT,
      FOREIGN KEY (dialogue_id) REFERENCES dialogues (id) ON DELETE CASCADE,
      FOREIGN KEY (audio_asset_id) REFERENCES audio_assets (id) ON DELETE SET NULL
    );
    ''',

    // 12. تمارين الدروس
    '''
    CREATE TABLE IF NOT EXISTS exercises (
      id TEXT PRIMARY KEY,
      lesson_id TEXT NOT NULL,
      type TEXT NOT NULL,
      question_prompt_ar TEXT NOT NULL,
      payload_json TEXT NOT NULL,
      correct_answer_json TEXT NOT NULL,
      explanation_ar TEXT NOT NULL,
      order_index INTEGER NOT NULL,
      FOREIGN KEY (lesson_id) REFERENCES lessons (id) ON DELETE CASCADE
    );
    ''',

    // 13. بنك أسئلة الاختبار التكيفي والتراكمي (30 سؤال للبداية)
    '''
    CREATE TABLE IF NOT EXISTS quiz_questions (
      id TEXT PRIMARY KEY,
      skill_type TEXT NOT NULL,
      cefr_level TEXT NOT NULL,
      question_text_en TEXT NOT NULL,
      context_paragraph_en TEXT,
      options_json TEXT NOT NULL,
      correct_option_index INTEGER NOT NULL,
      explanation_ar TEXT NOT NULL,
      audio_asset_id TEXT,
      is_adaptive_anchor INTEGER NOT NULL DEFAULT 0,
      FOREIGN KEY (audio_asset_id) REFERENCES audio_assets (id) ON DELETE SET NULL
    );
    ''',

    // 14. محاولات الاختبارات
    '''
    CREATE TABLE IF NOT EXISTS quiz_attempts (
      id TEXT PRIMARY KEY,
      user_id TEXT NOT NULL,
      quiz_type TEXT NOT NULL,
      start_time TEXT NOT NULL,
      end_time TEXT NOT NULL,
      total_score_percentage REAL NOT NULL,
      is_passed INTEGER NOT NULL DEFAULT 0,
      FOREIGN KEY (user_id) REFERENCES user_profiles (id) ON DELETE CASCADE
    );
    ''',

    // 15. درجات المهارات المنفصلة (الست مهارات)
    '''
    CREATE TABLE IF NOT EXISTS skill_scores (
      id TEXT PRIMARY KEY,
      attempt_id TEXT NOT NULL,
      skill_type TEXT NOT NULL,
      score_percentage REAL NOT NULL,
      cefr_estimate TEXT,
      is_measured INTEGER NOT NULL DEFAULT 1,
      notes_ar TEXT NOT NULL DEFAULT '',
      FOREIGN KEY (attempt_id) REFERENCES quiz_attempts (id) ON DELETE CASCADE
    );
    ''',

    // 16. بطاقات المراجعة المتباعدة (نظام Leitner / SM-2)
    '''
    CREATE TABLE IF NOT EXISTS review_cards (
      id TEXT PRIMARY KEY,
      user_id TEXT NOT NULL,
      vocabulary_item_id TEXT NOT NULL,
      hobby_id TEXT NOT NULL,
      box_number INTEGER NOT NULL DEFAULT 1,
      interval_days INTEGER NOT NULL DEFAULT 1,
      ease_factor REAL NOT NULL DEFAULT 2.5,
      repetition_count INTEGER NOT NULL DEFAULT 0,
      failure_count INTEGER NOT NULL DEFAULT 0,
      last_reviewed_at TEXT NOT NULL,
      next_review_at TEXT NOT NULL,
      current_context_en TEXT NOT NULL DEFAULT '',
      FOREIGN KEY (user_id) REFERENCES user_profiles (id) ON DELETE CASCADE,
      FOREIGN KEY (vocabulary_item_id) REFERENCES vocabulary_items (id) ON DELETE CASCADE
    );
    ''',

    // 17. التقدم اليومي
    '''
    CREATE TABLE IF NOT EXISTS daily_progress (
      id TEXT PRIMARY KEY,
      user_id TEXT NOT NULL,
      date_ymd TEXT NOT NULL,
      minutes_spent INTEGER NOT NULL DEFAULT 0,
      lessons_completed_count INTEGER NOT NULL DEFAULT 0,
      words_reviewed_count INTEGER NOT NULL DEFAULT 0,
      mastery_score_avg REAL NOT NULL DEFAULT 0.0,
      streak_maintained INTEGER NOT NULL DEFAULT 0,
      FOREIGN KEY (user_id) REFERENCES user_profiles (id) ON DELETE CASCADE,
      UNIQUE (user_id, date_ymd)
    );
    ''',

    // 18. نتائج إتقان المفردات والوحدات
    '''
    CREATE TABLE IF NOT EXISTS mastery_results (
      id TEXT PRIMARY KEY,
      user_id TEXT NOT NULL,
      lesson_id TEXT NOT NULL,
      vocabulary_item_id TEXT NOT NULL,
      status TEXT NOT NULL DEFAULT 'not_started',
      successful_days_count INTEGER NOT NULL DEFAULT 0,
      distinct_contexts_count INTEGER NOT NULL DEFAULT 0,
      attempts_count INTEGER NOT NULL DEFAULT 0,
      last_tested_at TEXT NOT NULL,
      FOREIGN KEY (user_id) REFERENCES user_profiles (id) ON DELETE CASCADE,
      FOREIGN KEY (lesson_id) REFERENCES lessons (id) ON DELETE CASCADE,
      FOREIGN KEY (vocabulary_item_id) REFERENCES vocabulary_items (id) ON DELETE CASCADE,
      UNIQUE (user_id, vocabulary_item_id)
    );
    ''',

    // 19. جلسات المحادثة مع المعلم الذكي
    '''
    CREATE TABLE IF NOT EXISTS conversation_sessions (
      id TEXT PRIMARY KEY,
      user_id TEXT NOT NULL,
      topic_ar TEXT NOT NULL,
      scenario_key TEXT NOT NULL,
      started_at TEXT NOT NULL,
      ended_at TEXT,
      is_offline_scenario INTEGER NOT NULL DEFAULT 1,
      report_summary_json TEXT,
      FOREIGN KEY (user_id) REFERENCES user_profiles (id) ON DELETE CASCADE
    );
    ''',

    // 20. رسائل المحادثة والتصحيحات
    '''
    CREATE TABLE IF NOT EXISTS tutor_messages (
      id TEXT PRIMARY KEY,
      session_id TEXT NOT NULL,
      sender TEXT NOT NULL,
      text_en TEXT NOT NULL,
      text_ar_optional TEXT,
      audio_asset_path TEXT,
      created_at TEXT NOT NULL,
      feedback_correction_json TEXT,
      FOREIGN KEY (session_id) REFERENCES conversation_sessions (id) ON DELETE CASCADE
    );
    ''',

    // 21. إعدادات التطبيق والخصوصية
    '''
    CREATE TABLE IF NOT EXISTS app_settings (
      key TEXT PRIMARY KEY,
      value TEXT NOT NULL,
      updated_at TEXT NOT NULL
    );
    '''
  ];

  /// فهارس الأداء لضمان سرعة فائقة على الأجهزة الضعيفة
  static const List<String> createIndexesQueries = [
    'CREATE INDEX IF NOT EXISTS idx_lessons_hobby ON lessons(hobby_id);',
    'CREATE INDEX IF NOT EXISTS idx_lessons_level ON lessons(cefr_level);',
    'CREATE INDEX IF NOT EXISTS idx_vocab_lesson ON vocabulary_items(lesson_id);',
    'CREATE INDEX IF NOT EXISTS idx_phrases_lesson ON phrases(lesson_id);',
    'CREATE INDEX IF NOT EXISTS idx_dialogue_lines ON dialogue_lines(dialogue_id, line_order);',
    'CREATE INDEX IF NOT EXISTS idx_exercises_lesson ON exercises(lesson_id, order_index);',
    'CREATE INDEX IF NOT EXISTS idx_quiz_skill_level ON quiz_questions(skill_type, cefr_level);',
    'CREATE INDEX IF NOT EXISTS idx_review_next_date ON review_cards(user_id, next_review_at);',
    'CREATE INDEX IF NOT EXISTS idx_review_box ON review_cards(user_id, box_number);',
    'CREATE INDEX IF NOT EXISTS idx_daily_progress_date ON daily_progress(user_id, date_ymd);',
    'CREATE INDEX IF NOT EXISTS idx_mastery_status ON mastery_results(user_id, status);',
    'CREATE INDEX IF NOT EXISTS idx_tutor_messages_session ON tutor_messages(session_id, created_at);',
  ];
}
