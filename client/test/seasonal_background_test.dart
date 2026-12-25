import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/core/graphics_quality.dart';
import 'package:multigames_client/core/settings_provider.dart';
import 'package:multigames_client/ui/app_theme.dart';
import 'package:multigames_client/ui/widgets/seasonal_background.dart';
import 'package:multigames_client/ui/widgets/seasonal_foreground.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    debugAutoSimplifiedGraphics = false;
    AppGraphicsBinding.debugReset();
  });

  tearDown(() {
    debugAutoSimplifiedGraphics = null;
    AppGraphicsBinding.debugReset();
  });

  testWidgets('сезонный фон скрыт при уменьшении движения', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: const MaterialApp(
            home: SeasonalBackgroundLayer(),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(
      find.descendant(
        of: find.byType(SeasonalBackgroundLayer),
        matching: find.byType(CustomPaint),
      ),
      findsNothing,
    );
  });

  testWidgets('сезонный фон скрыт выключенной настройкой', (tester) async {
    SharedPreferences.setMockInitialValues({
      'seasonal_background_effects_enabled': false,
    });
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: SeasonalBackgroundLayer(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(
      find.descendant(
        of: find.byType(SeasonalBackgroundLayer),
        matching: find.byType(CustomPaint),
      ),
      findsNothing,
    );
  });

  test('провайдер сезонных эффектов по умолчанию выключен', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(container.read(seasonalBackgroundEffectsProvider), isFalse);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(container.read(seasonalBackgroundEffectsProvider), isFalse);
  });

  test('настройка сезонных эффектов по умолчанию выключена', () async {
    SharedPreferences.setMockInitialValues({});
    final notifier = PrefBoolNotifier(
      'seasonal_background_effects_enabled',
      defaultValue: false,
    );
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(notifier.state, isFalse);
    await notifier.set(true);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('seasonal_background_effects_enabled'), isTrue);
  });

  testWidgets('включение настройки снова рисует сезонный фон', (tester) async {
    SharedPreferences.setMockInitialValues({
      'seasonal_background_effects_enabled': true,
    });
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: SeasonalBackgroundLayer(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(
      find.descendant(
        of: find.byType(SeasonalBackgroundLayer),
        matching: find.byType(CustomPaint),
      ),
      findsOneWidget,
    );
  });

  testWidgets('сезонный фон скрыт по умолчанию без сохранённой настройки',
      (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: SeasonalBackgroundLayer(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(
      find.descendant(
        of: find.byType(SeasonalBackgroundLayer),
        matching: find.byType(CustomPaint),
      ),
      findsNothing,
    );
  });

  testWidgets('передний сезонный слой скрыт выключенной настройкой',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'seasonal_background_effects_enabled': false,
    });
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: SeasonalForegroundLayer(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(
      find.descendant(
        of: find.byType(SeasonalForegroundLayer),
        matching: find.byType(CustomPaint),
      ),
      findsNothing,
    );
  });
}
