import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multigames_client/auth/auth_provider.dart';
import 'package:multigames_client/bluetooth/bt_frame.dart';
import 'package:multigames_client/bluetooth/bt_hub.dart';
import 'package:multigames_client/bluetooth/bt_providers.dart';
import 'package:multigames_client/bluetooth/bt_ids.dart';
import 'package:multigames_client/bluetooth/bt_mesh.dart';
import 'package:multigames_client/core/offline_disk_cache.dart';
import 'package:multigames_client/games/games_repository.dart';
import 'package:multigames_client/pets/pets_provider.dart';
import 'package:multigames_client/pets/pets_repository.dart';
import 'package:multigames_client/profile/profile_photos.dart';
import 'package:multigames_client/shop/shop_provider.dart';
import 'package:multigames_client/shop/shop_repository.dart';

const String btProfileTopic = 'profile';

/// Запас под обёртку BLE/json поверх полезной нагрузки snap.
const int _btProfileSnapBudgetBytes = btMaxMessageBytes - 24 * 1024;

/// Обмен снимками профиля по Bluetooth (статистика, питомец, рамка).
class BtProfileSync {
  BtProfileSync(this._hub);

  final BtHub _hub;
  StreamSubscription<BtMessage>? _sub;
  final Set<String> _inFlight = {};
  final Map<String, DateTime> _lastRequestAt = {};
  final Map<String, String?> _pendingRequest = {};
  static const Duration _requestCooldown = Duration(seconds: 25);
  late final void Function() _meshChanged = _onMeshChanged;

  void attach() {
    if (_sub != null) return;
    final mesh = _mesh;
    if (mesh == null) return;
    _sub = mesh.on(btProfileTopic).listen(_onMessage);
    mesh.addListener(_meshChanged);
  }

  void detach() {
    unawaited(_sub?.cancel());
    _sub = null;
    final mesh = _mesh;
    if (mesh != null) mesh.removeListener(_meshChanged);
  }

  void _onMeshChanged() {
    final mesh = _mesh;
    if (mesh == null || _pendingRequest.isEmpty) return;
    final pending = Map<String, String?>.from(_pendingRequest);
    for (final entry in pending.entries) {
      if (!mesh.isConnected(entry.key)) continue;
      unawaited(
        request(
          entry.key,
          viewerAccountId: entry.value,
          force: true,
        ),
      );
    }
  }

  BtMesh? get _mesh {
    if (!_hub.ready) return null;
    return _hub.mesh;
  }

  Future<void> request(
    String deviceId, {
    String? viewerAccountId,
    bool force = false,
  }) async {
    final mesh = _mesh;
    if (mesh == null || deviceId.isEmpty) return;
    if (!_inFlight.add(deviceId)) return;
    try {
      if (!mesh.isConnected(deviceId)) {
        _pendingRequest[deviceId] = viewerAccountId;
        return;
      }
      if (!force) {
        final last = _lastRequestAt[deviceId];
        if (last != null &&
            DateTime.now().difference(last) < _requestCooldown) {
          return;
        }
      }
      await mesh.send(deviceId, btProfileTopic, {
        'k': 'req',
        if (viewerAccountId != null && viewerAccountId.isNotEmpty)
          'viewer': viewerAccountId,
      });
      _lastRequestAt[deviceId] = DateTime.now();
      _pendingRequest.remove(deviceId);
    } on BtPeerUnreachable {
      _pendingRequest[deviceId] = viewerAccountId;
    } catch (_) {
      _pendingRequest[deviceId] = viewerAccountId;
    } finally {
      _inFlight.remove(deviceId);
    }
  }

  Future<void> pushTo(String deviceId, {String? viewerAccountId}) async {
    final mesh = _mesh;
    if (mesh == null || deviceId.isEmpty) return;
    final body = await _buildPayload(viewerAccountId: viewerAccountId);
    if (body == null) return;
    try {
      await mesh.send(deviceId, btProfileTopic, {'k': 'snap', ...body});
    } catch (_) {}
  }

  Future<void> _onMessage(BtMessage message) async {
    final body = message.body;
    final kind = (body['k'] ?? '').toString();
    if (kind == 'req') {
      final viewer = (body['viewer'] ?? '').toString();
      await pushTo(
        message.from,
        viewerAccountId: viewer.isEmpty ? null : viewer,
      );
      return;
    }
    if (kind != 'snap') return;
    await _applySnapshot(message.from, body);
  }

  Future<void> _applySnapshot(String deviceId, Map<String, dynamic> body) async {
    final account = (body['uid'] ?? '').toString();
    if (!btIsAccountId(account)) return;
    final capsRaw = body['caps'];
    if (capsRaw is Map) {
      try {
        final caps = InventoryCapabilities.fromJson(
          Map<String, dynamic>.from(capsRaw),
        );
        await OfflineDiskCache.saveCapabilities(account, caps);
      } catch (_) {}
    }
    final petRaw = body['pet'];
    if (petRaw is Map) {
      try {
        final pet = PetPublicSnapshot.fromJson(
          Map<String, dynamic>.from(petRaw),
        );
        await OfflineDiskCache.savePeerPet(account, pet);
      } catch (_) {}
    }
    final statsRaw = body['stats'];
    if (statsRaw is Map) {
      try {
        final stats = GameStats.fromJson(Map<String, dynamic>.from(statsRaw));
        await OfflineDiskCache.savePeerGameStats(account, stats);
      } catch (_) {}
    }
    final h2hRaw = body['h2h'];
    if (h2hRaw is Map) {
      try {
        final theirs = HeadToHead.fromJson(Map<String, dynamic>.from(h2hRaw));
        final mine = HeadToHead(
          opponentId: account,
          displayName: (body['name'] ?? '').toString(),
          won: theirs.lost,
          drawn: theirs.drawn,
          lost: theirs.won,
          games: theirs.games,
          showStatsToOthers: theirs.showStatsToOthers,
        );
        await OfflineDiskCache.savePeerHeadToHead(account, mine);
      } catch (_) {}
    }
    final showcaseRaw = body['showcase'];
    if (showcaseRaw is List) {
      try {
        final items = showcaseRaw
            .whereType<Map>()
            .map((e) => InventoryItem.fromJson(Map<String, dynamic>.from(e)))
            .where((e) => e.code.isNotEmpty)
            .toList();
        if (items.isNotEmpty) {
          await OfflineDiskCache.savePeerShowcase(account, items);
        }
      } catch (_) {}
    }
    final photosRaw = body['photos'];
    if (photosRaw is List) {
      try {
        final metas = <ProfilePhotoMeta>[];
        for (final raw in photosRaw.whereType<Map>()) {
          final map = Map<String, dynamic>.from(raw);
          final id = (map['id'] ?? '').toString();
          if (id.isEmpty) continue;
          final bRaw = (map['b'] ?? '').toString();
          if (bRaw.isNotEmpty) {
            try {
              final bytes = base64Decode(bRaw);
              if (bytes.isNotEmpty) {
                await OfflineDiskCache.saveProfilePhotoBytes(id, bytes);
              }
            } catch (_) {}
          }
          metas.add(
            ProfilePhotoMeta(
              id: id,
              userId: account,
              slot: (map['slot'] as num?)?.toInt() ?? 0,
              imageMime: (map['m'] ?? 'image/jpeg').toString(),
            ),
          );
        }
        if (metas.isNotEmpty) {
          await OfflineDiskCache.savePeerProfilePhotos(account, metas);
        }
      } catch (_) {}
    }
    _hub.applyPeerProfileSnap(deviceId, body);
  }

  Future<Map<String, dynamic>?> _buildPayload({String? viewerAccountId}) async {
    if (!_hub.ready) return null;
    final prof = _hub.profile;
    final account = btIsAccountId(prof.authId)
        ? prof.authId.trim()
        : _hub.mesh.identity.accountId;
    if (!btIsAccountId(account)) return null;
    final userId = account!;
    final caps = await OfflineDiskCache.loadCapabilities(userId);
    PetPublicSnapshot? pet;
    final ownPet = await OfflineDiskCache.loadPet(userId);
    if (ownPet != null) {
      pet = PetPublicSnapshot.fromOwn(ownPet);
    }
    final stats = await OfflineDiskCache.loadGameStats(userId);
    List<InventoryItem>? showcase =
        await OfflineDiskCache.loadPeerShowcase(userId);
    showcase ??= (await OfflineDiskCache.loadInventory(userId))
        ?.where((e) => e.kind == 'collection')
        .take(12)
        .toList();
    final photos = await OfflineDiskCache.loadPeerProfilePhotos(userId);
    HeadToHead? h2h;
    final viewer = viewerAccountId?.trim() ?? '';
    if (btIsAccountId(viewer)) {
      h2h = await OfflineDiskCache.loadPeerHeadToHead(viewer);
    }
    final displayName = prof.name.trim().isNotEmpty
        ? prof.name.trim()
        : _hub.mesh.identity.name;
    final snapAvatar = _snapAvatarValue(prof);
    final photoMaps = <Map<String, dynamic>>[];
    if (photos != null) {
      for (final p in photos) {
        final map = <String, dynamic>{
          'id': p.id,
          'slot': p.slot,
          'm': p.imageMime,
        };
        final bytes = await OfflineDiskCache.loadProfilePhotoBytes(p.id);
        if (bytes != null && bytes.isNotEmpty) {
          map['b'] = base64Encode(bytes);
        }
        photoMaps.add(map);
      }
    }
    var payload = <String, dynamic>{
      'uid': userId,
      if (caps != null) 'caps': caps.toJson(),
      if (pet != null) 'pet': pet.toJson(),
      if (stats != null && !stats.isEmpty) 'stats': _statsJson(stats),
      if (h2h != null && !h2h.isEmpty) 'h2h': _h2hJson(h2h),
      if (showcase != null && showcase.isNotEmpty)
        'showcase': showcase.map((e) => e.toJson()).toList(),
      if (photoMaps.isNotEmpty) 'photos': photoMaps,
      'name': displayName,
      'ak': prof.avatarKind,
      if (snapAvatar != null) 'av': snapAvatar,
      if (prof.frameCode != null && prof.frameCode!.trim().isNotEmpty)
        'fc': prof.frameCode!.trim(),
      if (prof.frameColor != null && prof.frameColor!.trim().isNotEmpty)
        'fl': prof.frameColor!.trim(),
    };
    payload = _fitProfileSnapPayload(payload);
    return payload;
  }

  static String? _snapAvatarValue(BtProfile prof) {
    final kind = prof.avatarKind.trim().toLowerCase();
    if (kind == 'file') {
      var raw = prof.avatarValue?.trim() ?? '';
      if (raw.isEmpty) return null;
      if (raw.startsWith('base64,')) raw = raw.substring(7);
      return raw.isEmpty ? null : raw;
    }
    return prof.avatarValue;
  }

  static Map<String, dynamic> _fitProfileSnapPayload(
    Map<String, dynamic> payload,
  ) {
    var body = Map<String, dynamic>.from(payload);
    int size() => utf8.encode(jsonEncode(body)).length;

    while (size() > _btProfileSnapBudgetBytes) {
      final photos = body['photos'];
      if (photos is List && photos.isNotEmpty) {
        var stripped = false;
        for (var i = photos.length - 1; i >= 0; i--) {
          final raw = photos[i];
          if (raw is Map && raw.containsKey('b')) {
            final next = Map<String, dynamic>.from(raw)..remove('b');
            photos[i] = next;
            stripped = true;
            break;
          }
        }
        if (stripped) continue;
      }
      if (body.containsKey('av')) {
        body.remove('av');
        body['ak'] = 'letter';
        continue;
      }
      break;
    }
    return body;
  }

  static Map<String, dynamic> _statsJson(GameStats stats) => {
        'wins': stats.wins,
        'draws': stats.draws,
        'losses': stats.losses,
        'total_played': stats.totalPlayed,
        'win_rate': stats.winRate,
        'total_duration_sec': stats.totalDurationSec,
      };

  static Map<String, dynamic> _h2hJson(HeadToHead h2h) => {
        'opponent_id': h2h.opponentId,
        'display_name': h2h.displayName,
        'won': h2h.won,
        'drawn': h2h.drawn,
        'lost': h2h.lost,
        'show_stats_to_others': h2h.showStatsToOthers,
      };
}

/// Запросить профиль соседа и обновить кэш офлайна.
Future<void> requestBtProfileSync(
  WidgetRef ref,
  String deviceId, {
  bool force = false,
}) async {
  final hub = ref.read(btHubProvider);
  if (!hub.ready) return;
  final viewerId = ref.read(authStateProvider).valueOrNull?.id;
  await hub.profileSync.request(
    deviceId,
    viewerAccountId: viewerId,
    force: force,
  );
  ref.invalidate(peerPetProvider);
  final account = hub.chat.accountIdFor(deviceId);
  if (account != null && account.isNotEmpty) {
    ref.invalidate(profilePhotosProvider(account));
    ref.invalidate(peerCollectionsShowcaseProvider(account));
  }
}

/// Снимок для всех соседей в списке чатов (с cooldown в [BtProfileSync.request]).
void scheduleBtProfileSyncForVisiblePeers(WidgetRef ref) {
  final hub = ref.read(btHubProvider);
  if (!hub.ready) return;
  for (final entry in hub.chat.entries) {
    unawaited(requestBtProfileSync(ref, entry.deviceId));
  }
}