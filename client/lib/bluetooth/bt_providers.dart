import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multigames_client/auth/auth_provider.dart';
import 'package:multigames_client/auth/auth_repository.dart';
import 'package:multigames_client/bluetooth/ble_radio.dart';
import 'package:multigames_client/bluetooth/bt_hub.dart';
import 'package:multigames_client/bluetooth/bt_radio.dart';
import 'package:multigames_client/bluetooth/bt_table.dart';
import 'package:multigames_client/core/offline_disk_cache.dart';
import 'package:multigames_client/core/offline_mode_provider.dart';
import 'package:multigames_client/games/offline_session_hold.dart';
import 'package:multigames_client/profile/profile_photos.dart';
import 'package:multigames_client/shop/shop_provider.dart';
import 'package:multigames_client/shop/shop_repository.dart';

/// Bluetooth-режим есть только в приложениях для Android и iOS.
final btSupportedProvider = Provider<bool>((ref) => bleSupportedPlatform);

final btRadioProvider = Provider<BtRadio>((ref) {
  final radio = BleRadio();
  ref.onDispose(() => unawaited(radio.dispose()));
  return radio;
});

BtProfile _profileOf(
  AuthUser? user, {
  String? frameCode,
  String? frameColor,
}) =>
    BtProfile(
      authId: user?.id ?? '',
      name: user?.displayName ?? '',
      avatarKind: user?.avatarKind ?? 'letter',
      avatarValue: user?.avatarValue,
      frameCode: frameCode,
      frameColor: frameColor,
    );

Future<void> _warmBtProfileSnapshotCache(Ref ref, String userId) async {
  try {
    final showcase = await ref
        .read(shopRepositoryProvider)
        .listCollectionsShowcase(userId);
    if (showcase.isNotEmpty) {
      await OfflineDiskCache.savePeerShowcase(userId, showcase);
    }
  } catch (_) {}
  try {
    final photos =
        await ref.read(profilePhotosRepositoryProvider).listPhotos(userId);
    if (photos.isNotEmpty) {
      await OfflineDiskCache.savePeerProfilePhotos(userId, photos);
      for (final photo in photos) {
        try {
          final bytes = await ref
              .read(profilePhotosRepositoryProvider)
              .fetchPhotoBytes(photo.id);
          await OfflineDiskCache.saveProfilePhotoBytes(photo.id, bytes);
        } catch (_) {}
      }
    }
  } catch (_) {}
}

Future<void> _syncBtProfile(Ref ref, BtHub hub, AuthUser? user) async {
  InventoryCapabilities? caps;
  final userId = user?.id;
  if (userId != null && userId.isNotEmpty) {
    caps = await OfflineDiskCache.loadCapabilities(userId);
    unawaited(_warmBtProfileSnapshotCache(ref, userId));
  }
  hub.setProfile(
    _profileOf(
      user,
      frameCode: caps?.frameCode,
      frameColor: caps?.frameColor,
    ),
  );
}

/// Соседи, переписка и столы по Bluetooth. Радио включается после того,
/// как пользователь сам включил Bluetooth — и в офлайне, и в онлайне.
final btHubProvider = ChangeNotifierProvider<BtHub>((ref) {
  final hub = BtHub(
    radio: ref.watch(btRadioProvider),
    supported: ref.watch(btSupportedProvider),
  )
    ..setProfile(_profileOf(ref.read(authStateProvider).valueOrNull))
    ..setOffline(ref.read(isOfflineProvider));
  ref
    ..listen(authStateProvider, (_, next) {
      unawaited(_syncBtProfile(ref, hub, next.valueOrNull));
    })
    ..listen(inventoryCapabilitiesProvider, (_, next) {
      final caps = next.valueOrNull;
      hub.setProfile(
        _profileOf(
          ref.read(authStateProvider).valueOrNull,
          frameCode: caps?.frameCode,
          frameColor: caps?.frameColor,
        ),
      );
    })
    ..listen<bool>(isOfflineProvider, (_, offline) => hub.setOffline(offline));
  offlineEmojiConsumed = (code) {
    if (hub.ready) hub.chat.queueEmoji(code);
  };
  onLeaveGamesSession = () {
    if (hub.ready) hub.endLiveGroupChat();
  };
  ref.onDispose(() {
    if (offlineEmojiConsumed != null) offlineEmojiConsumed = null;
    if (onLeaveGamesSession != null) onLeaveGamesSession = null;
  });
  unawaited(_syncBtProfile(ref, hub, ref.read(authStateProvider).valueOrNull));
  unawaited(hub.init());
  return hub;
});

/// Подсказки стола: сосед ушёл, пропал, вернулся.
final btNoticesProvider = StreamProvider<BtTableNotice>((ref) {
  return ref.watch(btHubProvider.notifier).notices;
});

/// В офлайне есть вкладка «Сообщения» и кнопка «По Bluetooth».
final btAvailableProvider = Provider<bool>((ref) {
  return ref.watch(btSupportedProvider) && ref.watch(isOfflineProvider);
});

/// Радио Bluetooth сейчас ищет соседей: значок рядом можно показать и в онлайне.
final btRadioOnProvider = Provider<bool>((ref) {
  if (!ref.watch(btSupportedProvider)) return false;
  return ref.watch(
    btHubProvider.select((h) => h.ready && h.phase == BtHubPhase.on),
  );
});

/// Переписка с соседом доступна: офлайн или радио уже включено.
final btChatSessionProvider = Provider<bool>((ref) {
  if (ref.watch(btAvailableProvider)) return true;
  return ref.watch(btRadioOnProvider);
});

/// Адрес переписки с соседом. Приставка отличает её от серверных чатов:
/// после выхода из офлайна такой адрес не должен открыть чужой диалог.
const String btChatPathPrefix = 'bt-';

String btChatPath(String deviceId) => '/chats/$btChatPathPrefix$deviceId';

String? btChatDeviceId(String? chatId) {
  if (chatId == null || !chatId.startsWith(btChatPathPrefix)) return null;
  if (chatId.startsWith('bt-group-')) return null;
  final id = chatId.substring(btChatPathPrefix.length);
  return id.isEmpty ? null : id;
}
