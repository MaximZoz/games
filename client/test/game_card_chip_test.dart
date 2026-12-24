import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/l10n/app_localizations.dart';
import 'package:multigames_client/ui/app_theme.dart';
import 'package:multigames_client/ui/widgets/coin_icon.dart';
import 'package:multigames_client/ui/widgets/framed_button.dart';
import 'package:multigames_client/ui/widgets/game_card_widgets.dart';

void main() {
  testWidgets('чип карточки заливается цветом фона приложения', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GameCardChip(
            label: '3',
            icon: Icons.groups_rounded,
            onTap: () {},
          ),
        ),
      ),
    );

    final fills = tester.widgetList<Container>(
      find.descendant(
        of: find.byType(GameCardChip),
        matching: find.byType(Container),
      ),
    );
    expect(
      fills.any((box) =>
          box.decoration is BoxDecoration &&
          (box.decoration! as BoxDecoration).color == AppColors.buttonFill),
      isTrue,
    );
    expect(
      fills.any((box) =>
          box.decoration is BoxDecoration &&
          (box.decoration! as BoxDecoration).gradient is SweepGradient),
      isTrue,
    );
  });

  testWidgets('неактивный чип тоже заливается цветом фона приложения',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: GameCardChip(
            label: '2',
            icon: Icons.groups_rounded,
            onTap: null,
            selected: false,
          ),
        ),
      ),
    );

    final fills = tester.widgetList<Container>(
      find.descendant(
        of: find.byType(GameCardChip),
        matching: find.byType(Container),
      ),
    );
    expect(
      fills.any((box) =>
          box.decoration is BoxDecoration &&
          (box.decoration! as BoxDecoration).color == AppColors.surfaceUnified),
      isTrue,
    );
  });

  testWidgets('короткий и длинный чип одной высоты', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Row(
            children: [
              GameCardChip(
                label: '2',
                icon: Icons.groups_rounded,
                onTap: () {},
              ),
              GameCardChip(
                label: 'Переводной',
                icon: Icons.swap_horiz_rounded,
                onTap: () {},
              ),
            ],
          ),
        ),
      ),
    );
    final short = tester.getSize(find.byType(GameCardChip).at(0));
    final long = tester.getSize(find.byType(GameCardChip).at(1));
    expect(short.height, long.height);
    expect(
      short.height,
      greaterThanOrEqualTo(
        gameCardChipHeight(compact: false, isDesktop: false),
      ),
    );
  });

  testWidgets('ставка той же высоты и в той же рамке, что переключатель',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ru'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Row(
            children: [
              GameCardChip(
                label: '2',
                icon: Icons.groups_rounded,
                onTap: () {},
              ),
              GameCardStakeChip(stakeBronze: 2, onTap: () {}),
            ],
          ),
        ),
      ),
    );
    final plain = tester.getSize(find.byType(GameCardChip).at(0));
    final stake = tester.getSize(find.byType(GameCardStakeChip));
    expect(stake.height, plain.height);

    final stakeFills = tester.widgetList<Container>(
      find.descendant(
        of: find.byType(GameCardStakeChip),
        matching: find.byType(Container),
      ),
    );
    expect(
      stakeFills.any((box) =>
          box.decoration is BoxDecoration &&
          (box.decoration! as BoxDecoration).color == AppColors.buttonFill),
      isTrue,
    );
    expect(find.byType(CoinIcon), findsOneWidget);
    expect(find.text('2'), findsNWidgets(2));
  });

  testWidgets('нажатие чипа карточки вызывает обработчик', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GameCardChip(
            label: '3',
            icon: Icons.groups_rounded,
            onTap: () => taps++,
          ),
        ),
      ),
    );
    await tester.tap(find.byType(GameCardChip));
    await tester.pump();
    expect(taps, 1);
  });

  testWidgets('кнопки карточки заливаются цветом фона приложения',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GameCardActionsRow(
            createLabel: 'Создать игру',
            creatingLabel: 'Создание…',
            onCreate: () {},
            findLabel: 'Поиск игроков',
            findingLabel: 'Поиск…',
            onFind: () {},
          ),
        ),
      ),
    );

    final materials = tester.widgetList<Material>(
      find.descendant(
        of: find.byType(FramedButton),
        matching: find.byType(Material),
      ),
    );
    expect(materials.length, 2);
    for (final material in materials) {
      expect(material.color, AppColors.surfaceUnified);
    }
  });
}
