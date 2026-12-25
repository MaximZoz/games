import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multigames_client/auth/auth_provider.dart';
import 'package:multigames_client/core/offline_disk_cache.dart';
import 'package:multigames_client/core/offline_mode_provider.dart';
import 'package:multigames_client/pets/pets_repository.dart';

final petsRepositoryProvider = Provider<PetsRepository>((ref) {
  return PetsRepository(ref.watch(authRepositoryProvider));
});

final myPetProvider = FutureProvider<PetSnapshot>((ref) async {
  final user = ref.watch(authStateProvider).valueOrNull;
  if (user == null) return PetSnapshot.starter();
  final offline = ref.watch(isOfflineProvider);
  if (offline) {
    return await OfflineDiskCache.loadPet(user.id) ?? PetSnapshot.starter();
  }
  try {
    final pet = await ref.watch(petsRepositoryProvider).fetchMine();
    await OfflineDiskCache.savePet(user.id, pet);
    return pet;
  } catch (_) {
    final cached = await OfflineDiskCache.loadPet(user.id);
    if (cached != null) return cached;
    rethrow;
  }
});

final peerPetProvider =
    FutureProvider.family<PetPublicSnapshot, String>((ref, userId) async {
  final offline = ref.watch(isOfflineProvider);
  if (offline) {
    return await OfflineDiskCache.loadPeerPet(userId) ??
        PetPublicSnapshot.fromOwn(PetSnapshot.starter());
  }
  try {
    final pet = await ref.watch(petsRepositoryProvider).fetchPublic(userId);
    await OfflineDiskCache.savePeerPet(userId, pet);
    return pet;
  } catch (_) {
    final cached = await OfflineDiskCache.loadPeerPet(userId);
    if (cached != null) return cached;
    rethrow;
  }
});
