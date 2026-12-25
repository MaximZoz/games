import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/l10n/app_localizations.dart';
import 'package:multigames_client/ui/widgets/game_lobby_widgets.dart';
import 'package:multigames_client/ui/widgets/game_screen_widgets.dart';
import 'package:multigames_ui/theme/app_theme.dart';

import 'test_locale.dart';

void main() {
  setUp(setUpTestLocaleRu);

  testWidgets('на тёмной теме чип ставки и кнопки лобби не белые', (tester) async {
    addTearDown(AppThemeBinding.debugReset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ru'),
        theme: buildAppTheme(AppPalettes.night),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Column(
            children: [
              const LobbyStakeChip(stakeBronze: 5, label: 'Ставки'),
              LobbyInviteActionButton(label: 'Пригласить', onPressed: () {}),
              const GameRewardChip(rewardBronze: 5),
            ],
          ),
        ),
      ),
    );
    await tester.pump();

    final card = AppPalettes.night.surfaceCardTranslucent;
    final stakeFills = tester.widgetList<Container>(
      find.descendant(
        of: find.byType(LobbyStakeChip),
        matching: find.byType(Container),
      ),
    );
    expect(
      stakeFills.any((box) =>
          box.decoration is BoxDecoration &&
          (box.decoration! as BoxDecoration).color == card),
      isTrue,
    );

    final invite = tester.widget<Material>(
      find.descendant(
        of: find.byType(LobbyInviteActionButton),
        matching: find.byType(Material),
      ).first,
    );
    expect(invite.color, card);

    final reward = tester.widget<Container>(
      find.descendant(
        of: find.byType(GameRewardChip),
        matching: find.byType(Container),
      ).first,
    );
    expect((reward.decoration as BoxDecoration).color, card);
    expect(card, isNot(Colors.white));
  });
}
