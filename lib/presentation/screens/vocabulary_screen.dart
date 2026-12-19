import '../../core/content/arabic_pronunciation.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/services/speech_service.dart';
import '../../core/services/word_audio_assets.dart';
import '../../core/theme/app_theme.dart';
import '../../data/datasources/local/content/comprehensive_curriculum_data.dart';
import '../providers/leitner_provider.dart';
import '../widgets/custom_top_bar.dart';

/// شاشة مكتبة المفردات التفاعلية (Vocabulary Library Screen)
/// تتيح البحث، التصفية حسب المستوى والموضوع والمفضلة، النطق الصوتي، وحفظ المفضلة محلياً.
class VocabularyScreen extends ConsumerStatefulWidget {
  const VocabularyScreen({super.key});

  @override
  ConsumerState<VocabularyScreen> createState() => _VocabularyScreenState();
}

class _VocabularyScreenState extends ConsumerState<VocabularyScreen> {
  static const String _keyFavorites = 'ej60_favorite_vocab_ids';

  final TextEditingController _searchController = TextEditingController();
  final SpeechService _speechService = SpeechService();

  String _searchQuery = '';
  String _selectedLevel = 'الكل';
  String _selectedTopic = 'all';
  bool _favoritesOnly = false;
  Set<String> _favoriteIds = {};

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadFavorites() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_keyFavorites);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw) as List<dynamic>;
        if (mounted) {
          setState(() {
            _favoriteIds = decoded.map((e) => e.toString()).toSet();
          });
        }
      }
    } catch (_) {}
  }

  Future<void> _toggleFavorite(String id) async {
    setState(() {
      if (_favoriteIds.contains(id)) {
        _favoriteIds.remove(id);
      } else {
        _favoriteIds.add(id);
      }
    });
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyFavorites, jsonEncode(_favoriteIds.toList()));
    } catch (_) {}
  }

  Future<void> _speakWord(String word, {String? wordId}) async {
    // 1. التسجيل المخزن فالتطبيق (بلا إنترنت) إلا كان موجود،
    // 2. وإلا محرك النطق المدمج كـfallback.
    String? assetPath;
    if (wordId != null && wordId.isNotEmpty) {
      final slow = _speechService.currentRate.rate <= 0.75;
      assetPath = await WordAudioAssets.resolveWithFallback(wordId, slow: slow);
    }
    final ok = await _speechService.playOrSpeak(word, audioAssetPath: assetPath);
    if (!mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(SpeechService.getOfflineTtsGuidanceAr()),
          backgroundColor: AppColors.alert,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final leitnerState = ref.watch(leitnerProvider);
    final allWords = _collectAllVocabularyWithMeta();

    final filtered = allWords.where((item) {
      final id = item['id'] ?? '';
      final en = (item['en'] ?? '').toLowerCase();
      final ar = (item['ar'] ?? '').toLowerCase();
      final level = item['level'] ?? 'A1';
      final topic = item['topicKey'] ?? 'travel';

      if (_selectedLevel != 'الكل' && level != _selectedLevel) return false;
      if (_selectedTopic != 'all' && topic != _selectedTopic) return false;
      if (_favoritesOnly && !_favoriteIds.contains(id)) return false;

      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        if (!en.contains(q) && !ar.contains(q)) return false;
      }
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomTopBar(
        onMenuPressed: () => Navigator.of(context).pop(),
        onRefreshPressed: () {
          setState(() {
            _searchController.clear();
            _searchQuery = '';
            _selectedLevel = 'الكل';
            _selectedTopic = 'all';
            _favoritesOnly = false;
          });
        },
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'مكتبة المفردات',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primaryTurquoiseGlow,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${filtered.length} كلمة',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // شريط البحث
                  TextField(
                    controller: _searchController,
                    onChanged: (val) => setState(() => _searchQuery = val.trim()),
                    style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
                    decoration: InputDecoration(
                      hintText: 'ابحث بالعربية أو الإنجليزية...',
                      prefixIcon: const Icon(Icons.search_rounded, color: AppColors.primary),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear_rounded, color: AppColors.textSecondary, size: 18),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // تصفية المستوى + المفضلة
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildFilterChip(
                          label: 'المفضلة ★',
                          isSelected: _favoritesOnly,
                          onTap: () => setState(() => _favoritesOnly = !_favoritesOnly),
                        ),
                        const SizedBox(width: 6),
                        ...['الكل', 'A1', 'A2', 'B1', 'B2'].map((lvl) {
                          return Padding(
                            padding: const EdgeInsets.only(left: 6),
                            child: _buildFilterChip(
                              label: lvl,
                              isSelected: _selectedLevel == lvl,
                              onTap: () => setState(() => _selectedLevel = lvl),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),

                  // تصفية الموضوع
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildFilterChip(
                          label: 'كل المواضيع',
                          isSelected: _selectedTopic == 'all',
                          onTap: () => setState(() => _selectedTopic = 'all'),
                        ),
                        const SizedBox(width: 6),
                        ...ComprehensiveCurriculumData.topics.map((topic) {
                          final key = topic['key']!;
                          return Padding(
                            padding: const EdgeInsets.only(left: 6),
                            child: _buildFilterChip(
                              label: topic['nameAr']!,
                              isSelected: _selectedTopic == key,
                              onTap: () => setState(() => _selectedTopic = key),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: filtered.isEmpty
                  ? const AppEmptyState(
                      textArabic: 'لا توجد مفردات مطابقة لبحثك حالياً',
                      textEnglish: 'No matching vocabulary items found',
                      icon: Icon(Icons.menu_book_rounded, color: AppColors.primary, size: 48),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final item = filtered[index];
                        final id = item['id'] ?? '';
                        final en = item['en'] ?? '';
                        final ar = item['ar'] ?? '';
                        final phonetic = item['phonetic'] ?? '';
                        final example = item['example'] ?? '';
                        final level = item['level'] ?? 'A1';
                        final topicAr = item['topicNameAr'] ?? '';
                        final isFav = _favoriteIds.contains(id);

                        // فحص حالة الإتقان في لايتنر
                        final matchingCards = leitnerState.cards.values.where(
                          (c) => c.vocabularyItemId == id,
                        );
                        String masteryLabel = 'جديد';
                        Color masteryColor = AppColors.textSecondary;
                        if (matchingCards.isNotEmpty) {
                          final box = matchingCards.first.boxNumber;
                          if (box >= 4) {
                            masteryLabel = 'متقن';
                            masteryColor = AppColors.primary;
                          } else {
                            masteryLabel = 'قيد المراجعة';
                            masteryColor = AppColors.accentAmber;
                          }
                        }

                        return Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(AppDimens.radiusCard),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Flexible(
                                              child: Text(
                                                en,
                                                style: const TextStyle(
                                                  color: AppColors.textPrimary,
                                                  fontSize: 17,
                                                  fontWeight: FontWeight.w800,
                                                  fontFamily: AppTypography.fontLatin,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: AppColors.primaryTurquoiseGlow,
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              child: Text(
                                                level,
                                                style: const TextStyle(
                                                  color: AppColors.primary,
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        if (phonetic.isNotEmpty) ...[
                                          const SizedBox(height: 2),
                                          Text(
                                            pronunciationAr(phonetic),
                                            style: const TextStyle(
                                              color: AppColors.textSecondary,
                                              fontSize: 13,
                                              fontFamily: AppTypography.fontArabic,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () => _toggleFavorite(id),
                                    icon: Icon(
                                      isFav ? Icons.star_rounded : Icons.star_border_rounded,
                                      color: isFav ? AppColors.primary : AppColors.textSecondary,
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () => _speakWord(en, wordId: id),
                                    icon: const Icon(Icons.volume_up_rounded, color: AppColors.primary),
                                    style: IconButton.styleFrom(backgroundColor: AppColors.background),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    ar,
                                    style: const TextStyle(
                                      color: AppColors.primary,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    '$topicAr • $masteryLabel',
                                    style: TextStyle(
                                      color: masteryColor,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                              if (example.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: AppColors.background,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    '"$example"',
                                    textDirection: TextDirection.ltr,
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 12,
                                      fontStyle: FontStyle.italic,
                                      fontFamily: AppTypography.fontLatin,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  List<Map<String, String>> _collectAllVocabularyWithMeta() {
    final List<Map<String, String>> items = [];
    for (final lesson in ComprehensiveCurriculumData.allLessons) {
      for (final v in lesson.vocabulary) {
        items.add({
          'id': v['id'] ?? '${lesson.id}_${v['en']}',
          'en': v['en'] ?? '',
          'ar': v['ar'] ?? '',
          'phonetic': v['phonetic'] ?? '',
          'example': v['example'] ?? '',
          'level': lesson.cefrLevel,
          'topicKey': lesson.topicKey,
          'topicNameAr': lesson.topicNameAr,
        });
      }
    }
    return items;
  }

  Widget _buildFilterChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? AppColors.background : AppColors.textPrimary,
            fontSize: 11.5,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
