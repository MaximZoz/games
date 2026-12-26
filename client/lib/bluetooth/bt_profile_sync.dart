import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multigames_client/auth/auth_provider.dart';
import 'package:multigames_client/bluetooth/bt_frame.dart';
import 'package:multigames_client/bluetooth/bt_chat.dart';
import 'package:multigames_client/bluetooth/bt_hub.dart';
import 'package:multigames_client/bluetooth/bt_providers.dart';
import 'package:multigames_client/bluetooth/bt_ids.dart';
import 'package:multigames_client/bluetooth/bt_mesh.dart';
import 'package:multigames_client/bluetooth/bt_radio.dart';
import 'package:multigames_client/chats/chat_image_pick.dart';
import 'package:multigames_client/core/offline_disk_cache.dart';
import 'package:multigames_client/games/games_repository.dart';
import 'package:multigames_client/pets/pets_provider.dart';
import 'package:multigames_client/pets/pets_repository.dart';
import 'package:multigames_client/profile/profile_photos.dart';
import 'package:multigames_client/shop/shop_provider.dart';
import 'package:multigames_client/ui/avatar_memory_cache.dart';
import 'package:multigames_client/shop/shop_repository.dart';

const String btProfileTopic = 'profile';

/// Обмен снимками профиля по Bluetooth (статистика, питомец, рамка).
class BtProfileSync {
  BtProfileSync(this._hub);

  final BtHub _hub;
  StreamSubscription<BtMessage>? _sub;
  final Set<String> _inFlight = {};
  final Map<String, DateTime> _lastRequestAt = {};
  final Map<String, String?> _pendingRequest = {};
  final Map<String, List<Uint8List?>> _photoChunkSlots = {};
  final Map<String, List<Uint8List?>> _avatarChunkSlots = {};
  final Map<String, List<InventoryItem>> _showcaseAcc = {};
  final Map<String, List<ProfilePhotoMeta>> _photosAcc = {};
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
    if (mesh == null) return;
    final viewer = _hub.profile.authId;
    for (final peer in mesh.peers) {
      unawaited(
        request(
          peer.deviceId,
          viewerAccountId: viewer.isEmpty ? null : viewer,
        ),
      );
    }
    if (_pendingRequest.isEmpty) return;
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
      await mesh.send(
        deviceId,
        btProfileTopic,
        {
          'k': 'req',
          if (viewerAccountId != null && viewerAccountId.isNotEmpty)
            'viewer': viewerAccountId,
        },
        priority: BtSendPriority.low,
      );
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
    if (deviceId.isEmpty) return;
    final plan = await _buildPushPlan(viewerAccountId: viewerAccountId);
    if (plan == null) return;
    for (final snap in plan.coreParts) {
      await _sendPart(deviceId, {'k': 'snap', ...snap});
    }
    for (final avatar in plan.avatarParts) {
      await _sendPart(deviceId, {'k': 'av', ...avatar});
    }
    for (final photo in plan.photoBins) {
      await _sendPart(deviceId, {'k': 'pb', ...photo});
    }
    await _sendPart(deviceId, {'k': 'snap', 'uid': plan.userId, 'done': 1});
  }

  Future<void> _sendPart(String deviceId, Map<String, dynamic> body) async {
    final mesh = _mesh;
    if (mesh == null || !mesh.isConnected(deviceId)) return;
    if (_encodedBytes(body) > btMaxMessageBytes) return;
    try {
      await mesh.send(
        deviceId,
        btProfileTopic,
        body,
        priority: BtSendPriority.low,
      );
    } catch (_) {}
  }

  static int _encodedBytes(Map<String, dynamic> body) =>
      utf8.encode(jsonEncode(body)).length;

  static List<Map<String, dynamic>> _photoWireParts({
    required String userId,
    required String photoId,
    required Uint8List bytes,
  }) {
    var wire = bytes;
    if (!_singlePbFits(userId, photoId, wire)) {
      wire = compressBtChatImageBytes(wire);
    }
    final chunkSize = _pbMaxRawChunkBytes(userId, photoId);
    if (chunkSize < 32) return const [];
    final total = (wire.length / chunkSize).ceil();
    final parts = <Map<String, dynamic>>[];
    for (var i = 0; i < total; i++) {
      final start = i * chunkSize;
      final end = math.min(start + chunkSize, wire.length);
      parts.add({
        'uid': userId,
        'id': photoId,
        'i': i,
        'n': total,
        'b': base64Encode(wire.sublist(start, end)),
      });
    }
    return parts;
  }

  static bool _singlePbFits(String userId, String photoId, Uint8List raw) {
    return _encodedBytes({
          'k': 'pb',
          'uid': userId,
          'id': photoId,
          'b': base64Encode(raw),
        }) <=
        btBackgroundMessageBytes;
  }

  static int _pbMaxRawChunkBytes(String userId, String photoId) {
    var lo = 32;
    var hi = 220 * 1024;
    while (lo < hi) {
      final mid = (lo + hi + 1) ~/ 2;
      final probe = Uint8List(mid);
      final body = {
        'k': 'pb',
        'uid': userId,
        'id': photoId,
        'i': 0,
        'n': 99,
        'b': base64Encode(probe),
      };
      if (_encodedBytes(body) <= btBackgroundMessageBytes) {
        lo = mid;
      } else {
        hi = mid - 1;
      }
    }
    return lo;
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
    if (kind == 'snap') {
      await _applySnapshot(message.from, body);
      if (_snapDone(body)) {
        _hub.applyPeerProfileSnap(message.from, body, complete: true);
      }
      return;
    }
    if (kind == 'pb') {
      await _applyPhotoBytes(message.from, body);
      return;
    }
    if (kind == 'av') {
      await _applyAvatarPart(message.from, body);
    }
  }

  Future<void> _applyPhotoBytes(String deviceId, Map<String, dynamic> body) async {
    final account = (body['uid'] ?? '').toString();
    if (!btIsAccountId(account)) return;
    final id = (body['id'] ?? '').toString();
    final bRaw = (body['b'] ?? '').toString();
    if (id.isEmpty || bRaw.isEmpty) return;
    Uint8List bytes;
    try {
      final piece = base64Decode(bRaw);
      final chunkIndex = body['i'];
      final chunkTotal = body['n'];
      if (chunkIndex is num &&
          chunkTotal is num &&
          chunkTotal.toInt() > 1) {
        final assembled = _pushPhotoChunk(
          deviceId: deviceId,
          photoId: id,
          index: chunkIndex.toInt(),
          total: chunkTotal.toInt(),
          bytes: piece,
        );
        if (assembled == null || assembled.isEmpty) return;
        bytes = assembled;
      } else {
        bytes = piece;
      }
      if (bytes.isNotEmpty) {
        await OfflineDiskCache.saveProfilePhotoBytes(id, bytes);
      }
    } catch (_) {
      return;
    }
    _hub.applyPeerProfileSnap(deviceId, {'uid': account});
  }

  Uint8List? _pushPhotoChunk({
    required String deviceId,
    required String photoId,
    required int index,
    required int total,
    required Uint8List bytes,
  }) {
    if (total < 2 || index < 0 || index >= total) return null;
    final key = '$deviceId:$photoId';
    var slots = _photoChunkSlots[key];
    if (slots == null || slots.length != total) {
      slots = List<Uint8List?>.filled(total, null);
      _photoChunkSlots[key] = slots;
    }
    slots[index] = bytes;
    if (slots.any((slot) => slot == null)) return null;
    _photoChunkSlots.remove(key);
    final merged = BytesBuilder(copy: false);
    for (final slot in slots) {
      merged.add(slot!);
    }
    return merged.takeBytes();
  }

  Future<void> _applyAvatarPart(String deviceId, Map<String, dynamic> body) async {
    final account = (body['uid'] ?? '').toString();
    if (!btIsAccountId(account)) return;
    final chunkIndex = body['i'];
    final chunkTotal = body['n'];
    if (chunkIndex is num && chunkTotal is num && chunkTotal.toInt() > 1) {
      final bRaw = (body['b'] ?? body['av'] ?? '').toString();
      if (bRaw.isEmpty) return;
      Uint8List piece;
      try {
        piece = base64Decode(bRaw);
      } catch (_) {
        return;
      }
      final assembled = _pushAvatarChunk(
        deviceId: deviceId,
        index: chunkIndex.toInt(),
        total: chunkTotal.toInt(),
        bytes: piece,
      );
      if (assembled == null || assembled.isEmpty) return;
      _hub.applyPeerProfileSnap(deviceId, {
        ...body,
        'av': base64Encode(assembled),
      });
      return;
    }
    _hub.applyPeerProfileSnap(deviceId, body);
  }

  Uint8List? _pushAvatarChunk({
    required String deviceId,
    required int index,
    required int total,
    required Uint8List bytes,
  }) {
    if (total < 2 || index < 0 || index >= total) return null;
    var slots = _avatarChunkSlots[deviceId];
    if (slots == null || slots.length != total) {
      slots = List<Uint8List?>.filled(total, null);
      _avatarChunkSlots[deviceId] = slots;
    }
    slots[index] = bytes;
    if (slots.any((slot) => slot == null)) return null;
    _avatarChunkSlots.remove(deviceId);
    final merged = BytesBuilder(copy: false);
    for (final slot in slots) {
      merged.add(slot!);
    }
    return merged.takeBytes();
  }

  Future<void> _applySnapshot(String deviceId, Map<String, dynamic> body) async {
    final account = (body['uid'] ?? '').toString();
    if (!btIsAccountId(account)) return;
    if (_snapDone(body)) return;
    // Новая передача начинается с имени: копим витрину и фото с нуля,
    // иначе следующий кусок затрёт предыдущий.
    if (body.containsKey('name') || body.containsKey('ak')) {
      _showcaseAcc[account] = <InventoryItem>[];
      _photosAcc[account] = <ProfilePhotoMeta>[];
    }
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
          final merged = mergePeerShowcase(
            _showcaseAcc[account] ?? const [],
            items,
          );
          _showcaseAcc[account] = merged;
          await OfflineDiskCache.savePeerShowcase(account, merged);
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
          final merged = mergePeerProfilePhotos(
            _photosAcc[account] ?? const [],
            metas,
          );
          _photosAcc[account] = merged;
          await OfflineDiskCache.savePeerProfilePhotos(account, merged);
        }
      } catch (_) {}
    }
    _hub.applyPeerProfileSnap(deviceId, body);
  }

  static bool _snapDone(Map<String, dynamic> body) =>
      body['done'] == 1 || body['done'] == true;

  Future<_BtProfilePushPlan?> _buildPushPlan({String? viewerAccountId}) async {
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
    final photoBins = <Map<String, dynamic>>[];
    if (photos != null) {
      for (final p in photos) {
        photoMaps.add({
          'id': p.id,
          'slot': p.slot,
          'm': p.imageMime,
        });
        final bytes = await OfflineDiskCache.loadProfilePhotoBytes(p.id);
        if (bytes == null || bytes.isEmpty) continue;
        photoBins.addAll(_photoWireParts(userId: userId, photoId: p.id, bytes: bytes));
      }
    }
    final avatarParts = <Map<String, dynamic>>[];
    final kind = prof.avatarKind.trim().toLowerCase();
    if (kind == 'file' && snapAvatar != null) {
      avatarParts.addAll(_avatarWireParts(
        userId: userId,
        avatarKind: prof.avatarKind,
        avatarValue: snapAvatar,
        frameCode: prof.frameCode,
        frameColor: prof.frameColor,
      ));
    }
    var core = <String, dynamic>{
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
      if (kind != 'file' && snapAvatar != null) 'av': snapAvatar,
      if (prof.frameCode != null && prof.frameCode!.trim().isNotEmpty)
        'fc': prof.frameCode!.trim(),
      if (prof.frameColor != null && prof.frameColor!.trim().isNotEmpty)
        'fl': prof.frameColor!.trim(),
    };
    return _BtProfilePushPlan(
      userId: userId,
      coreParts: splitCoreSnap(core),
      avatarParts: avatarParts,
      photoBins: photoBins,
    );
  }

  /// Снимок режем на короткие фоновые части: статистика, питомец и витрина
  /// не должны держать канал одним крупным сообщением.
  @visibleForTesting
  static List<Map<String, dynamic>> splitCoreSnap(Map<String, dynamic> core) {
    final uid = core['uid'];
    final parts = <Map<String, dynamic>>[];
    var current = <String, dynamic>{'uid': uid};

    bool fits(Map<String, dynamic> body) =>
        _encodedBytes({'k': 'snap', ...body}) <= btBackgroundMessageBytes;

    void flush() {
      if (current.length <= 1) return;
      parts.add(current);
      current = <String, dynamic>{'uid': uid};
    }

    void addField(String key, Object? value) {
      if (value == null) return;
      final trial = Map<String, dynamic>.from(current)..[key] = value;
      if (fits(trial)) {
        current = trial;
        return;
      }
      flush();
      final alone = <String, dynamic>{'uid': uid, key: value};
      if (fits(alone)) {
        current = alone;
        return;
      }
      if (value is List) {
        var chunk = <dynamic>[];
        for (final item in value) {
          final next = [...chunk, item];
          final probe = <String, dynamic>{'uid': uid, key: next};
          if (fits(probe)) {
            chunk = next;
            continue;
          }
          if (chunk.isNotEmpty) {
            parts.add({'uid': uid, key: chunk});
          }
          chunk = [item];
          if (!fits({'uid': uid, key: chunk})) {
            chunk = [];
          }
        }
        if (chunk.isNotEmpty) {
          current = {'uid': uid, key: chunk};
        }
      }
    }

    for (final key in const [
      'name',
      'ak',
      'av',
      'fc',
      'fl',
      'caps',
      'stats',
      'h2h',
      'pet',
      'showcase',
      'photos',
    ]) {
      if (!core.containsKey(key)) continue;
      addField(key, core[key]);
    }
    flush();
    if (parts.isEmpty) {
      parts.add({'uid': uid});
    }
    return parts;
  }

  /// Куски витрины из разных фоновых частей складываются, а не затирают друг друга.
  @visibleForTesting
  static List<InventoryItem> mergePeerShowcase(
    List<InventoryItem> previous,
    List<InventoryItem> incoming,
  ) {
    final byCode = <String, InventoryItem>{
      for (final item in previous)
        if (item.code.isNotEmpty) item.code: item,
    };
    for (final item in incoming) {
      if (item.code.isEmpty) continue;
      byCode[item.code] = item;
    }
    return byCode.values.toList();
  }

  /// Куски списка фото складываются по id, порядок слотов сохраняется.
  @visibleForTesting
  static List<ProfilePhotoMeta> mergePeerProfilePhotos(
    List<ProfilePhotoMeta> previous,
    List<ProfilePhotoMeta> incoming,
  ) {
    final byId = <String, ProfilePhotoMeta>{
      for (final photo in previous)
        if (photo.id.isNotEmpty) photo.id: photo,
    };
    for (final photo in incoming) {
      if (photo.id.isEmpty) continue;
      byId[photo.id] = photo;
    }
    final merged = byId.values.toList()
      ..sort((a, b) => a.slot.compareTo(b.slot));
    return merged;
  }

  static List<Map<String, dynamic>> _avatarWireParts({
    required String userId,
    required String avatarKind,
    required String avatarValue,
    String? frameCode,
    String? frameColor,
  }) {
    Uint8List raw;
    try {
      raw = base64Decode(avatarValue);
    } catch (_) {
      return const [];
    }
    if (raw.isEmpty) return const [];
    final frame = <String, dynamic>{
      if (frameCode != null && frameCode.trim().isNotEmpty) 'fc': frameCode.trim(),
      if (frameColor != null && frameColor.trim().isNotEmpty)
        'fl': frameColor.trim(),
    };
    final single = {
      'uid': userId,
      'ak': avatarKind,
      'av': avatarValue,
      ...frame,
    };
    if (_encodedBytes({'k': 'av', ...single}) <= btBackgroundMessageBytes) {
      return [single];
    }
    var lo = 32;
    var hi = raw.length;
    while (lo < hi) {
      final mid = (lo + hi + 1) ~/ 2;
      final probe = {
        'k': 'av',
        'uid': userId,
        'ak': avatarKind,
        'i': 0,
        'n': 99,
        'b': base64Encode(Uint8List(mid)),
        ...frame,
      };
      if (_encodedBytes(probe) <= btBackgroundMessageBytes) {
        lo = mid;
      } else {
        hi = mid - 1;
      }
    }
    if (lo < 32) return const [];
    final total = (raw.length / lo).ceil();
    return [
      for (var i = 0; i < total; i++)
        {
          'uid': userId,
          'ak': avatarKind,
          'i': i,
          'n': total,
          'b': base64Encode(
            raw.sublist(i * lo, math.min((i + 1) * lo, raw.length)),
          ),
          ...frame,
        },
    ];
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

class _BtProfilePushPlan {
  const _BtProfilePushPlan({
    required this.userId,
    required this.coreParts,
    this.avatarParts = const [],
    this.photoBins = const [],
  });

  final String userId;
  final List<Map<String, dynamic>> coreParts;
  final List<Map<String, dynamic>> avatarParts;
  final List<Map<String, dynamic>> photoBins;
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

/// Галерея готова: все pb-слоты с байтами, либо snap уже был и галереи нет.
Future<bool> btPeerGalleryContentReady(
  WidgetRef ref,
  String deviceId, {
  required bool snapSeen,
}) async {
  final hub = ref.read(btHubProvider);
  if (!hub.ready || deviceId.isEmpty) return false;
  final entry = hub.chat.entry(deviceId);
  final account = hub.chat.accountIdFor(deviceId);
  if (btIsAccountId(account)) {
    final metas = await OfflineDiskCache.loadPeerProfilePhotos(account!);
    if (metas != null && metas.isNotEmpty) {
      for (final meta in metas) {
        final bytes = await OfflineDiskCache.loadProfilePhotoBytes(meta.id);
        if (bytes == null || bytes.isEmpty) return false;
      }
      return true;
    }
    if (!snapSeen) return false;
  }
  if (btIsFileAvatar(entry.avatarKind, entry.avatarValue)) {
    return AvatarMemoryCache.fromAvatarValue(entry.avatarValue) != null;
  }
  return snapSeen;
}

/// Запросить снимок и сразу вернуть уже известные данные соседа.
/// Окно больше не ждёт полный snap и всю галерею.
Future<BtChatEntry> waitForBtPeerProfileOpen(
  WidgetRef ref,
  BtChatEntry entry, {
  Duration timeout = const Duration(seconds: 12),
}) async {
  final deviceId = entry.deviceId;
  if (deviceId.isEmpty) return entry;
  final hub = ref.read(btHubProvider);
  if (hub.ready) {
    unawaited(hub.profileSync.request(deviceId, force: true));
    return hub.chat.entry(deviceId);
  }
  return entry;
}