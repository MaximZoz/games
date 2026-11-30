import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multigames_client/auth/auth_provider.dart';
import 'package:multigames_client/auth/auth_repository.dart';
import 'package:multigames_client/bluetooth/ble_radio.dart';
import 'package:multigames_client/bluetooth/bt_hub.dart';
import 'package:multigames_client/bluetooth/bt_radio.dart';
import 'package:multigames_client/bluetooth/bt_table.dart';
import 'package:multigames_client/core/offline_mode_provider.dart';

/// Bluetooth-режим есть только в приложениях для Android и iOS.
final btSupportedProvider = Provider<bool>((ref) => bleSupportedPlatform);

final btRadioProvider = Provider<BtRadio>((ref) {
  final radio = BleRadio();
  ref.onDispose(() => unawaited(radio.dispose()));
  return radio;
});

BtProfile _profileOf(AuthUser? user) => BtProfile(
      authId: user?.id ?? '',
      name: user?.displayName ?? '',
      avatarKind: user?.avatarKind ?? 'letter',
      avatarValue: user?.avatarValue,
    );

/// Соседи, переписка и столы по Bluetooth. Работает только в офлайн режиме
/// и только после того, как пользователь сам включил Bluetooth.
final btHubProvider = ChangeNotifierProvider<BtHub>((ref) {
  final hub = BtHub(
    radio: ref.watch(btRadioProvider),
    supported: ref.watch(btSupportedProvider),
  )
    ..setProfile(_profileOf(ref.read(authStateProvider).valueOrNull))
    ..setOffline(ref.read(isOfflineProvider));
  ref
    ..listen(authStateProvider, (_, next) {
      hub.setProfile(_profileOf(next.valueOrNull));
    })
    ..listen<bool>(isOfflineProvider, (_, offline) => hub.setOffline(offline));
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

/// Адрес переписки с соседом. Приставка отличает её от серверных чатов:
/// после выхода из офлайна такой адрес не должен открыть чужой диалог.
const String btChatPathPrefix = 'bt-';

String btChatPath(String deviceId) => '/chats/$btChatPathPrefix$deviceId';

String? btChatDeviceId(String? chatId) {
  if (chatId == null || !chatId.startsWith(btChatPathPrefix)) return null;
  final id = chatId.substring(btChatPathPrefix.length);
  return id.isEmpty ? null : id;
}
