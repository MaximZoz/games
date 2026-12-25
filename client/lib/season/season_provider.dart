import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multigames_client/auth/auth_provider.dart';
import 'package:multigames_client/core/offline_disk_cache.dart';
import 'package:multigames_client/core/offline_mode_provider.dart';
import 'package:multigames_client/season/season_models.dart';
import 'package:multigames_client/season/season_repository.dart';

final seasonRepositoryProvider = Provider<SeasonRepository>((ref) {
  return SeasonRepository(ref.watch(authRepositoryProvider));
});

final seasonStateProvider = FutureProvider<SeasonState>((ref) async {
  final user = ref.watch(authStateProvider).valueOrNull;
  if (user == null) return SeasonState.localFallback();
  final offline = ref.watch(isOfflineProvider);
  if (offline) {
    return await OfflineDiskCache.loadSeasonProgress(user.id) ??
        SeasonState.localFallback();
  }
  try {
    final state = await ref.watch(seasonRepositoryProvider).fetch();
    await OfflineDiskCache.saveSeasonProgress(user.id, state);
    return state;
  } catch (_) {
    final cached = await OfflineDiskCache.loadSeasonProgress(user.id);
    if (cached != null) return cached;
    return SeasonState.localFallback();
  }
});
