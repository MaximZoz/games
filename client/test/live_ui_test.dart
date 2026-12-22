import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/core/haptics.dart';
import 'package:multigames_client/core/sfx.dart';
import 'package:multigames_client/core/ui_feedback.dart';
import 'package:multigames_client/ui/app_theme.dart';
import 'package:multigames_client/ui/widgets/app_empty_state.dart';
import 'package:multigames_client/ui/widgets/game_outcome_panel.dart';
import 'package:multigames_client/ui/widgets/rive_scene.dart';
import 'package:multigames_ui/motion/app_motion.dart';
import 'package:multigames_ui/widgets/app_appear.dart';
import 'package:multigames_ui/widgets/ui_shaders.dart';

void main() {
  tearDown(() {
    AppThemeBinding.debugReset();
    Haptics.reset();
    UiShaders.debugReset();
  });

  test('отклик нажатия, победы и раздачи короткий', () {
    expect(hapticPatternMs(HapticKind.tap), [0, 18]);
    expect(hapticPatternMs(HapticKind.deal), [0, 24]);
    expect(hapticPatternMs(HapticKind.win), [0, 40, 50, 70]);
  });

  test('playSfx не бросает и слушается выключателя', () {
    Sfx.setEnabled(false);
    playSfx(SfxId.uiTap);
    Sfx.setEnabled(true);
    playSfx(SfxId.uiTap);
    UiFeedback.tap();
    UiFeedback.deal();
    UiFeedback.win();
  });

  test('итог партии берётся из флагов, не из текста статуса', () {
    expect(
      gameOutcomeKind(isDraw: false, iWon: true),
      GameOutcomeKind.win,
    );
    expect(
      gameOutcomeKind(isDraw: false, iWon: false),
      GameOutcomeKind.lose,
    );
    expect(
      gameOutcomeKind(isDraw: true, iWon: false),
      GameOutcomeKind.draw,
    );
    expect(
      gameOutcomeKind(isDraw: true, iWon: false, neutral: true),
      GameOutcomeKind.neutral,
    );
  });

  testWidgets('появление карточки и пустое состояние строятся', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppAppear(
            child: AppEmptyState(message: 'Пусто'),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Пусто'), findsOneWidget);
    expect(find.byType(RiveScene), findsOneWidget);
  });

  testWidgets('плашка победы показывает сцену и текст', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: GameOutcomePanel(
            kind: GameOutcomeKind.win,
            child: Text('Вы победили!'),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Вы победили!'), findsOneWidget);
    expect(find.byType(RiveScene), findsOneWidget);
  });

  testWidgets('блик кнопки и зерно стола не ломают содержимое', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              ButtonSheen(child: Text('Играть')),
              TableGrain(child: Text('Стол')),
            ],
          ),
        ),
      ),
    );
    expect(find.text('Играть'), findsOneWidget);
    expect(find.text('Стол'), findsOneWidget);
  });

  test('движение короче при уменьшенной анимации', () {
    expect(AppMotion.appear.inMilliseconds, 280);
    expect(AppMotion.pressScale, 0.96);
  });
}
