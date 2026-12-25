import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multigames_client/auth/auth_provider.dart';
import 'package:multigames_client/core/offline_disk_cache.dart';
import 'package:multigames_client/core/offline_mode_provider.dart';
import 'package:multigames_client/season/season_models.dart';
import 'package:multigames_client/season/season_repository.dart';

final seasonRepositoryProvider = Provider<SeasonRepository>((ref) {
  return SeasonRepository(ref.watch(authRepositoryProvider));
});

/// Загрузка сезона: кеш при сбое, ошибка если кеша нет.
/// Нулевой [SeasonState.localFallback] не подменяет неудачный онлайн-ответ.
Future<SeasonState> loadSeasonProgress({
  required String? userId,
  required bool offline,
  required Future<SeasonState> Function() fetch,
  required Future<SeasonState?> Function(String userId) loadCache,
  required Future<void> Function(String userId, SeasonState state) saveCache,
}) async {
  if (userId == null || userId.isEmpty) {
    return SeasonState.localFallback();
  }
  if (offline) {
    final cached = await loadCache(userId);
    return cached?.alignToNow() ?? SeasonState.localFallback();
  }
  try {
    final state = await fetch();
    await saveCache(userId, state);
    return state;
  } catch (_) {
    final cached = await loadCache(userId);
    if (cached != null) return cached.alignToNow();
    rethrow;
  }
}

final seasonStateProvider = FutureProvider<SeasonState>((ref) async {
  final user = ref.watch(authStateProvider).valueOrNull;
  final offline = ref.watch(isOfflineProvider);
  final repo = ref.watch(seasonRepositoryProvider);
  return loadSeasonProgress(
    userId: user?.id,
    offline: offline,
    fetch: repo.fetch,
    loadCache: OfflineDiskCache.loadSeasonProgress,
    saveCache: OfflineDiskCache.saveSeasonProgress,
  );
});
