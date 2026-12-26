import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multigames_client/bluetooth/bt_chat.dart';
import 'package:multigames_client/bluetooth/bt_ids.dart';
import 'package:multigames_client/bluetooth/bt_providers.dart';
import 'package:multigames_client/chats/chat_image_widgets.dart';
import 'package:multigames_client/core/gamepad/gamepad_action.dart';
import 'package:multigames_client/core/gamepad/gamepad_scope.dart';
import 'package:multigames_client/core/offline_disk_cache.dart';
import 'package:multigames_client/profile/profile_gallery_widgets.dart';
import 'package:multigames_client/profile/profile_photos.dart';
import 'package:multigames_client/ui/app_theme.dart';
import 'package:multigames_client/ui/avatar_memory_cache.dart';
import 'package:multigames_client/ui/widgets/ui_kit.dart';

final Set<String> _btPhotoOpens = {};

/// Открыть картинку офлайн-человека. Несколько фото листаются.
Future<void> openOfflinePeerPhotos({
  required BuildContext context,
  required WidgetRef ref,
  required String name,
  required String avatarKind,
  String? avatarValue,
  String? accountId,
  String? deviceId,
}) async {
  final letter = name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();
  final account = (accountId ?? '').trim();
  var resolvedKind = avatarKind;
  var resolvedValue = avatarValue;
  final btDevice = (deviceId ?? '').trim();
  if (btDevice.isNotEmpty) {
    final hub = ref.read(btHubProvider);
    if (hub.ready) {
      unawaited(hub.profileSync.request(btDevice, force: true));
      final entry = hub.chat.entry(btDevice);
      final richer = btRicherAvatar(
        kindA: resolvedKind,
        valueA: resolvedValue,
        kindB: entry.avatarKind,
        valueB: entry.avatarValue,
      );
      resolvedKind = richer.kind;
      resolvedValue = richer.value;
    }
  }
  var snapPending = false;
  if (btDevice.isNotEmpty) {
    final hub = ref.read(btHubProvider);
    snapPending = hub.ready &&
        hub.mesh.isConnected(btDevice) &&
        !hub.hasProfileSnap(btDevice);
  }
  if (account.isNotEmpty) {
    var photoCount = 0;
    try {
      photoCount =
          ref.read(profilePhotosProvider(account)).valueOrNull?.length ?? 0;
    } catch (_) {}
    if (photoCount <= 0) {
      photoCount = await _cachedPhotoCount(account);
    }
    if (photoCount <= 0) {
      photoCount = await _cachedPhotoMetaCount(account);
    }
    if (isProfileFileAvatar(resolvedKind, resolvedValue) ||
        photoCount > 0 ||
        snapPending) {
      if (!context.mounted) return;
      await showProfilePhotosGallery(
        context: context,
        userId: account,
        canManage: false,
        avatarKind: resolvedKind,
        avatarValue: resolvedValue,
        letter: letter,
        photoCount: photoCount,
        allowEmpty: snapPending,
      );
      return;
    }
  }

  final images = <Uint8List>[];
  final file = _avatarBytes(resolvedKind, resolvedValue);
  if (file != null) images.add(file);
  if (deviceId != null && deviceId.isNotEmpty) {
    final hub = ref.read(btHubProvider);
    if (hub.ready) {
      for (final message in hub.chat.messages(deviceId)) {
        for (final image in message.images) {
          final bytes = _decode(image.base64);
          if (bytes != null) images.add(bytes);
        }
      }
    }
  }
  if (!context.mounted) return;
  if (images.isEmpty) {
    await showSeasonalDialog<void>(
      context: context,
      builder: (ctx) => GamepadScope(
        exclusive: true,
        onAction: (action) {
          if (action == GamepadAction.cancel ||
              action == GamepadAction.confirm) {
            Navigator.of(ctx).pop();
          }
          return true;
        },
        child: Dialog(
          backgroundColor: AppColors.surfaceUnified,
          insetPadding: const EdgeInsets.all(24),
          child: GestureDetector(
            onTap: () => Navigator.of(ctx).pop(),
            child: SizedBox(
              height: 240,
              child: Center(
                child: snapPending
                    ? const SizedBox(
                        width: 36,
                        height: 36,
                        child: ThemeGradientLoader(),
                      )
                    : Text(
                        letter,
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 96,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
    return;
  }
  if (images.length == 1) {
    await ChatImageFullscreenViewer.open(context, images.first);
    return;
  }
  await Navigator.of(context, rootNavigator: true).push<void>(
    PageRouteBuilder<void>(
      opaque: true,
      fullscreenDialog: true,
      barrierColor: AppColors.surfaceUnified,
      pageBuilder: (_, __, ___) => SeasonalOverlayHost(
        child: _OfflinePhotoPager(images: images),
      ),
    ),
  );
}

Future<void> openBtEntryPhotos({
  required BuildContext context,
  required WidgetRef ref,
  required BtChatEntry entry,
}) async {
  if (!context.mounted) return;
  final key = 'photos:${entry.deviceId}';
  if (!_btPhotoOpens.add(key)) return;
  try {
    final hub = ref.read(btHubProvider);
    final account = hub.ready ? hub.chat.accountIdFor(entry.deviceId) : null;
    await openOfflinePeerPhotos(
      context: context,
      ref: ref,
      name: entry.name,
      avatarKind: entry.avatarKind,
      avatarValue: entry.avatarValue,
      accountId: account,
      deviceId: entry.deviceId,
    );
  } finally {
    _btPhotoOpens.remove(key);
  }
}

Uint8List? _avatarBytes(String kind, String? value) {
  if (kind.trim().toLowerCase() != 'file') return null;
  final image = AvatarMemoryCache.fromAvatarValue(value);
  return image?.bytes;
}

Uint8List? _decode(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return null;
  try {
    return Uint8List.fromList(base64Decode(trimmed));
  } catch (_) {
    return null;
  }
}

Future<int> _cachedPhotoCount(String userId) async {
  try {
    final metas = await OfflineDiskCache.loadPeerProfilePhotos(userId);
    if (metas == null || metas.isEmpty) return 0;
    for (final meta in metas) {
      final bytes = await OfflineDiskCache.loadProfilePhotoBytes(meta.id);
      if (bytes == null || bytes.isEmpty) return 0;
    }
    return metas.length;
  } catch (_) {}
  return 0;
}

Future<int> _cachedPhotoMetaCount(String userId) async {
  try {
    final metas = await OfflineDiskCache.loadPeerProfilePhotos(userId);
    return metas?.length ?? 0;
  } catch (_) {}
  return 0;
}

class _OfflinePhotoPager extends StatefulWidget {
  const _OfflinePhotoPager({required this.images});

  final List<Uint8List> images;

  @override
  State<_OfflinePhotoPager> createState() => _OfflinePhotoPagerState();
}

class _OfflinePhotoPagerState extends State<_OfflinePhotoPager> {
  final _controller = PageController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GamepadScope(
      exclusive: true,
      onAction: (action) {
        if (action == GamepadAction.cancel) {
          Navigator.of(context).maybePop();
          return true;
        }
        return true;
      },
      child: Scaffold(
        backgroundColor: AppColors.surfaceUnified,
        body: GestureDetector(
          onTap: () => Navigator.of(context).maybePop(),
          child: PageView.builder(
            controller: _controller,
            itemCount: widget.images.length,
            itemBuilder: (context, index) {
              return Center(
                child: Image.memory(widget.images[index], fit: BoxFit.contain),
              );
            },
          ),
        ),
      ),
    );
  }
}
