import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/ui/app_theme.dart';
import 'package:multigames_client/ui/widgets/presence_avatar_badge.dart';

void main() {
  setUp(AppThemeBinding.debugReset);
  tearDown(AppThemeBinding.debugReset);

  testWidgets('сосед рядом показывает зелёный Bluetooth вместо точки',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: PresenceAvatarBadge(
            radius: 20,
            online: true,
            nearbyBluetooth: true,
          ),
        ),
      ),
    );
    expect(find.byKey(nearbyBluetoothBadgeKey), findsOneWidget);
    expect(find.byKey(onlinePresenceDotKey), findsNothing);
    final box = tester.widget<Container>(find.byKey(nearbyBluetoothBadgeKey));
    final decoration = box.decoration! as BoxDecoration;
    expect(decoration.color, AppColors.success);
    expect(decoration.color, isNot(AppColors.accentStart));
  });

  testWidgets('онлайн без Bluetooth оставляет зелёную точку', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: PresenceAvatarBadge(
            radius: 20,
            online: true,
          ),
        ),
      ),
    );
    expect(find.byKey(onlinePresenceDotKey), findsOneWidget);
    expect(find.byKey(nearbyBluetoothBadgeKey), findsNothing);
  });
}
