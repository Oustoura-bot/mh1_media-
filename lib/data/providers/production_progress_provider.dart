import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/database_provider.dart';
import '../repositories/production_progress_repository.dart';

/// مستودع تقدم تمارين الإنتاج، فوق قاعدة البيانات المحلية.
final productionProgressRepositoryProvider =
    Provider<ProductionProgressRepository>((ref) {
  return ProductionProgressRepository(ref.watch(databaseProvider));
});
