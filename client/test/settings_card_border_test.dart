import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/core/graphics_quality.dart';
import 'package:multigames_client/l10n/l10n.dart';
import 'package:multigames_client/screens/settings_screen.dart';
import 'package:multigames_client/ui/app_theme.dart';
import 'package:multigames_client/ui/widgets/gradient_card.dart';
import 'package:multigames_ui/widgets/gradient_border.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AppThemeBinding.debugReset();
    debugAutoSimplifiedGraphics = false;
  });

  tearDown(() {
    AppThemeBinding.debugReset();
    debugAutoSimplifiedGraphics = true;
  });

  testWidgets('карточки настроек на светлой теме в градиентной рамке',
      (tester) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          locale: const Locale('ru'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const SettingsScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    for (final key in [
      'settings-language-card',
      'settings-sound-card',
      'settings-theme-card',
      'settings-simplified-graphics-card',
      'settings-haptics-card',
      'settings-gamepad-card',
      'settings-offline-card',
    ]) {
      final card = find.descendant(
        of: find.byKey(ValueKey(key)),
        matching: find.byType(GradientCard),
      );
      expect(card, findsOneWidget, reason: key);
      final frames = tester.widgetList<Container>(
        find.descendant(
          of: card,
          matching: find.byType(Container),
        ),
      );
      expect(
        frames.any((box) =>
            box.decoration is BoxDecoration &&
            (box.decoration! as BoxDecoration).gradient is SweepGradient),
        isTrue,
        reason: key,
      );
    }
    expect(find.byType(GradientBorder), findsWidgets);
    expect(find.byKey(const ValueKey('settings-seasonal-effects-card')),
        findsNothing);
    expect(find.text('Сезонные эффекты фона'), findsNothing);
    expect(find.text('Упрощённая графика'), findsOneWidget);
  });
}
