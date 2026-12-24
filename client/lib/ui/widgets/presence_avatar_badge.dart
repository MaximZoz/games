import 'package:flutter/material.dart';
import 'package:multigames_client/ui/app_theme.dart';

const nearbyBluetoothBadgeKey = ValueKey<String>('bt-nearby-badge');
const onlinePresenceDotKey = ValueKey<String>('online-presence-dot');

/// Значок присутствия справа внизу аватара.
///
/// Если человек рядом по Bluetooth, показывается зелёный значок Bluetooth
/// вместо зелёной точки онлайна.
class PresenceAvatarBadge extends StatelessWidget {
  const PresenceAvatarBadge({
    super.key,
    required this.radius,
    this.online = false,
    this.nearbyBluetooth = false,
  });

  final double radius;
  final bool online;
  final bool nearbyBluetooth;

  @override
  Widget build(BuildContext context) {
    if (nearbyBluetooth) {
      final size = radius * 0.46;
      return Container(
        key: nearbyBluetoothBadgeKey,
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: AppColors.success,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.surfaceCard, width: 1),
        ),
        child: Icon(
          Icons.bluetooth_rounded,
          size: radius * 0.32,
          color: AppColors.surfaceCard,
        ),
      );
    }
    if (!online) return const SizedBox.shrink();
    final size = radius * 0.4;
    return Container(
      key: onlinePresenceDotKey,
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.success,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.surfaceCard, width: 1),
      ),
    );
  }
}

/// Обёртка аватара: точка онлайна или значок Bluetooth справа внизу.
Widget wrapPresenceAvatar({
  required Widget avatar,
  required double radius,
  bool online = false,
  bool nearbyBluetooth = false,
}) {
  if (!online && !nearbyBluetooth) return avatar;
  return Stack(
    clipBehavior: Clip.none,
    children: [
      avatar,
      Positioned(
        right: -1,
        bottom: -1,
        child: PresenceAvatarBadge(
          radius: radius,
          online: online,
          nearbyBluetooth: nearbyBluetooth,
        ),
      ),
    ],
  );
}
