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
    debugAutoSimplifiedGraphics = true;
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

  testWidgets('сезонный фон скрыт упрощённой графикой', (tester) async {
    SharedPreferences.setMockInitialValues({
      'simplified_graphics_enabled': true,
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

  test('сезонный фон следует за упрощённой графикой', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(container.read(simplifiedGraphicsPreferenceProvider), isFalse);
    expect(container.read(seasonalBackgroundEffectsProvider), isTrue);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(container.read(simplifiedGraphicsPreferenceProvider), isFalse);
    expect(container.read(seasonalBackgroundEffectsProvider), isTrue);
  });

  test('старый выключенный сезон включает упрощённую графику', () async {
    SharedPreferences.setMockInitialValues({
      'seasonal_background_effects_enabled': false,
    });
    final notifier = SimplifiedGraphicsPreferenceNotifier();
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(notifier.state, isTrue);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('simplified_graphics_enabled'), isTrue);
  });

  test('старый включённый сезон оставляет полную графику', () async {
    SharedPreferences.setMockInitialValues({
      'seasonal_background_effects_enabled': true,
    });
    final notifier = SimplifiedGraphicsPreferenceNotifier();
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(notifier.state, isFalse);
  });

  testWidgets('полная графика снова рисует сезонный фон', (tester) async {
    SharedPreferences.setMockInitialValues({
      'simplified_graphics_enabled': false,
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

  testWidgets('сезонный фон виден по умолчанию без сохранённой настройки',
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
      findsOneWidget,
    );
  });

  testWidgets('передний сезонный слой скрыт упрощённой графикой',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'simplified_graphics_enabled': true,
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
