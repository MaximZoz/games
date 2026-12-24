import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/core/gamepad/gamepad_action.dart';
import 'package:multigames_client/core/gamepad/gamepad_dispatcher.dart';
import 'package:multigames_client/core/gamepad/gamepad_family.dart';
import 'package:multigames_client/core/gamepad/gamepad_focus_block.dart';
import 'package:multigames_client/core/gamepad/gamepad_mapping.dart';
import 'package:multigames_client/core/gamepad/gamepad_service.dart';
import 'package:multigames_client/games/framework/game_gamepad.dart';
import 'package:multigames_client/l10n/app_localizations.dart';
import 'package:multigames_client/ui/widgets/game_lobby_widgets.dart';
import 'package:multigames_client/ui/widgets/game_screen_widgets.dart';

void main() {
  setUp(() {
    GamepadDispatcher.reset();
    GamepadFocusRegistry.reset();
    GamepadService.debugPollNative = false;
    GamepadService.instance.reset();
    GamepadService.debugPollNative = false;
  });

  tearDown(() {
    GamepadService.instance.reset();
    GamepadFocusRegistry.reset();
  });

  test('нестандартные кнопки HID мапятся на действия', () {
    expect(gamepadActionFromGenericButton(0), GamepadAction.confirm);
    expect(gamepadActionFromGenericButton(10), GamepadAction.menu);
    expect(gamepadActionFromHat(-1, 0), GamepadAction.left);
    expect(gamepadActionFromHat(0, 1), GamepadAction.down);
    expect(gamepadActionFromAndroidKeyCode(188), GamepadAction.confirm);
    expect(gamepadActionFromAndroidKeyCode(189), GamepadAction.cancel);
    expect(gamepadActionFromAndroidKeyCode(190), GamepadAction.actionX);
    expect(gamepadActionFromAndroidKeyCode(191), GamepadAction.actionY);
    expect(gamepadActionFromAndroidKeyCode(98), GamepadAction.actionX);
    expect(gamepadActionFromAndroidKeyCode(101), GamepadAction.actionY);
    expect(gamepadActionFromAndroidKeyCode(198), GamepadAction.select);
  });

  test('семейство generic и Nintendo', () {
    expect(gamepadFamilyFromName('8BitDo SN30 Pro'), GamepadFamily.generic);
    expect(gamepadFamilyFromName('Backbone One'), GamepadFamily.generic);
    expect(
      gamepadButtonLook(GamepadAction.confirm, family: GamepadFamily.generic)
          .label,
      'A',
    );
    expect(
      gamepadButtonLook(GamepadAction.confirm, family: GamepadFamily.nintendo)
          .label,
      'B',
    );
  });

  test('B снимает выделение, иначе выходит', () {
    var cleared = false;
    var left = false;
    expect(
      handleGameCancel(
        hasSelection: true,
        clearSelection: () => cleared = true,
        onLeave: () => left = true,
      ),
      isTrue,
    );
    expect(cleared, isTrue);
    expect(left, isFalse);
    expect(
      handleGameCancel(
        hasSelection: false,
        clearSelection: () => cleared = true,
        onLeave: () => left = true,
      ),
      isTrue,
    );
    expect(left, isTrue);
  });

  testWidgets('итог партии — цели геймпада', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ru'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: GameRematchSection(
            rematchLobbyId: null,
            rematchDeclined: false,
            iDeclinedRematch: false,
            isRematching: false,
            isAcceptingRematch: false,
            isFindingGame: false,
            peerIds: const [],
            invites: const [],
            onRematch: () {},
            onAccept: (_) {},
            onDecline: (_) {},
            onCancelWait: null,
            onFindGame: () {},
          ),
        ),
      ),
    );
    expect(find.byType(GamepadFocusBlock), findsWidgets);
    expect(find.text('Новая игра'), findsOneWidget);
  });

  testWidgets('карточка ссылки лобби — цель геймпада', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ru'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: LobbyShareLinkCard(
            title: 'Скопировать ссылку',
            hint: 'Друзья смогут войти',
            copied: false,
            onTap: () {},
          ),
        ),
      ),
    );
    expect(find.byType(GamepadFocusBlock), findsOneWidget);
  });
}
