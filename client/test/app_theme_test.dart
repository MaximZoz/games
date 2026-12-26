import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/core/app_theme_provider.dart';
import 'package:multigames_client/core/graphics_quality.dart';
import 'package:multigames_client/l10n/l10n.dart';
import 'package:multigames_client/screens/settings_screen.dart';
import 'package:multigames_client/ui/app_theme.dart';
import 'package:multigames_client/ui/widgets/gradient_background.dart';
import 'package:multigames_game_kit/theme/game_palette.dart';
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

  test('светлая палитра совпадает с прежним оформлением', () {
    const light = AppPalettes.light;
    expect(light.surfaceUnified, const Color(0xFFE8ECF4));
    expect(light.surfaceCard, const Color(0xFFFFFFFF));
    expect(light.textPrimary, const Color(0xFF000000));
    expect(light.textSecondary, const Color(0xFF333333));
    expect(light.accentStart, const Color(0xFF6366F1));
    expect(light.accentEnd, const Color(0xFF8B5CF6));
    expect(light.accentSoft, const Color(0xFFE0E7FF));
    expect(light.danger, const Color(0xFFE53935));
    expect(light.success, const Color(0xFF2E7D32));
    expect(light.buttonBorder, const Color(0xFFB3B3E6));
    expect(light.buttonFillOpaque, light.surfaceUnified);
    expect(light.buttonFill, light.surfaceUnified);
    expect(light.buttonFill.a, 1.0);
    expect(light.surfaceCardTranslucent.a, lessThan(0.2));
    expect(light.brightness, Brightness.light);
    expect(AppColors.surfaceUnified, light.surfaceUnified);
    expect(AppColors.buttonBorder, light.buttonBorder);
  });

  test('неизвестное значение в хранилище — светлая тема', () {
    expect(AppThemeId.fromStorage(null), AppThemeId.light);
    expect(AppThemeId.fromStorage(''), AppThemeId.light);
    expect(AppThemeId.fromStorage('paper'), AppThemeId.light);
    expect(AppThemeId.fromStorage(' night '), AppThemeId.night);
    expect(AppThemeId.fromStorage('dusk'), AppThemeId.dusk);
    expect(AppThemeId.fromStorage('neon'), AppThemeId.neon);
    expect(AppThemeId.neon.isPaid, isTrue);
    expect(AppThemeId.night.isPaid, isFalse);
  });

  test('сумерки и ночь темнее светлой и читаются', () {
    expect(
      AppPalettes.dusk.surfaceUnified,
      isNot(AppPalettes.night.surfaceUnified),
    );
    expect(
      AppPalettes.dusk.buttonBorder,
      isNot(AppPalettes.night.buttonBorder),
    );
    for (final palette in AppPalettes.all) {
      expect(
        _contrast(palette.textPrimary, palette.surfaceUnified),
        greaterThan(7),
      );
      expect(
        _contrast(palette.textPrimary, palette.surfaceCard),
        greaterThan(7),
      );
      expect(
        _contrast(palette.textSecondary, palette.surfaceCard),
        greaterThan(4.5),
      );
      expect(
        _contrast(palette.textSecondary, palette.surfaceUnified),
        greaterThan(4.5),
      );
      expect(
        _contrast(palette.surfaceCard, palette.surfaceUnified),
        greaterThan(1.15),
      );
      expect(
        _contrast(palette.success, palette.surfaceUnified),
        greaterThan(2.2),
      );
      expect(
        _contrast(palette.danger, palette.surfaceUnified),
        greaterThan(2.2),
      );
      if (palette.id != AppThemeId.neon) {
        expect(palette.accentStart, AppPalettes.light.accentStart);
      }
    }
    expect(AppPalettes.dusk.brightness, Brightness.dark);
    expect(AppPalettes.night.brightness, Brightness.dark);
    expect(AppPalettes.neon.brightness, Brightness.dark);
    expect(AppPalettes.neon.accentStart, isNot(AppPalettes.night.accentStart));
    expect(AppPalettes.neon.accentEnd, isNot(AppPalettes.night.accentEnd));
    expect(
      AppPalettes.neon.surfaceUnified,
      isNot(AppPalettes.night.surfaceUnified),
    );
    expect(AppPalettes.neon.scanlines, isTrue);
    expect(AppPalettes.night.scanlines, isFalse);
  });

  test('стол и оболочка следуют теме', () {
    AppThemeBinding.apply(AppPalettes.night);
    expect(GamePalette.pieceBackStart, AppPalettes.light.accentStart);
    expect(GamePalette.pieceBackEnd, AppPalettes.light.accentEnd);
    expect(GamePalette.highlight, AppPalettes.light.accentStart);
    expect(GamePalette.highlightSoft, AppPalettes.night.accentSoft);
    expect(GamePalette.tableBorder, AppPalettes.night.buttonBorder);
    expect(GamePalette.tableTop, AppPalettes.night.surfaceCard);
    expect(GamePalette.tableInk, AppPalettes.night.textPrimary);
    expect(GamePalette.boardLight, isNot(const Color(0xFFEEF0FF)));
    expect(GamePalette.boardDark, isNot(const Color(0xFF9396E6)));
    expect(AppColors.textPrimary, AppPalettes.night.textPrimary);
    expect(AppColors.surfaceUnified, AppPalettes.night.surfaceUnified);
    expect(AppColors.buttonFill, AppColors.surfaceUnified);
    expect(
      AppOverlays.systemUi.statusBarIconBrightness,
      Brightness.light,
    );
    expect(
      AppOverlays.systemUi.statusBarColor,
      AppPalettes.night.surfaceUnified,
    );
    final theme = buildAppTheme(AppPalettes.night);
    expect(theme.brightness, Brightness.dark);
    expect(theme.scaffoldBackgroundColor, AppPalettes.night.surfaceUnified);
    expect(
      buildAppTheme(AppPalettes.light).scaffoldBackgroundColor,
      const Color(0xFFE8ECF4),
    );
  });

  testWidgets('выбор сумерек меняет фон настроек и читается снова',
      (tester) async {
    await _pumpSettings(tester);
    expect(find.text('Светлая'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('settings-theme')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const ValueKey('theme-dusk')), findsOneWidget);
    expect(find.text('Тёплый тёмный фон'), findsOneWidget);

    final lightTop =
        tester.getTopLeft(find.byKey(const ValueKey('theme-light'))).dy;
    final duskTop =
        tester.getTopLeft(find.byKey(const ValueKey('theme-dusk'))).dy;
    expect(duskTop, greaterThan(lightTop + 40));

    await tester.tap(find.byKey(const ValueKey('theme-dusk')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const ValueKey('theme-dusk')), findsNothing);
    expect(find.text('Сумерки'), findsOneWidget);
    expect(_settingsScaffold(tester).backgroundColor, Colors.transparent);
    expect(AppColors.surfaceUnified, AppPalettes.dusk.surfaceUnified);
    expect(AppColors.textPrimary, AppPalettes.dusk.textPrimary);

    await tester.pumpWidget(const SizedBox.shrink());
    AppThemeBinding.debugReset();
    await _pumpSettings(tester);
    expect(find.text('Сумерки'), findsOneWidget);
    expect(_settingsScaffold(tester).backgroundColor, Colors.transparent);
    expect(AppColors.surfaceUnified, AppPalettes.dusk.surfaceUnified);
  });

  testWidgets('на широком экране темы стоят в ряд', (tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _pumpSettings(tester);
    await tester.tap(find.byKey(const ValueKey('settings-theme')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final lightTop =
        tester.getTopLeft(find.byKey(const ValueKey('theme-light'))).dy;
    final duskTop =
        tester.getTopLeft(find.byKey(const ValueKey('theme-dusk'))).dy;
    final nightTop =
        tester.getTopLeft(find.byKey(const ValueKey('theme-night'))).dy;
    final neonTop =
        tester.getTopLeft(find.byKey(const ValueKey('theme-neon'))).dy;
    expect((lightTop - duskTop).abs(), lessThan(8));
    expect((nightTop - neonTop).abs(), lessThan(8));
    expect(nightTop, greaterThan(lightTop + 40));
    expect(find.byKey(const ValueKey('theme-neon-buy')), findsOneWidget);
    expect(find.byKey(const ValueKey('settings-theme-close')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('settings-theme-close')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const ValueKey('theme-light')), findsNothing);
    expect(find.text('Светлая'), findsOneWidget);
  });

  testWidgets('некупленный неон из памяти не включается', (tester) async {
    SharedPreferences.setMockInitialValues({appThemePrefsKey: 'neon'});
    await _pumpSettings(tester);
    await tester.pump(const Duration(milliseconds: 80));
    expect(find.text('Светлая'), findsOneWidget);
    expect(_settingsScaffold(tester).backgroundColor, Colors.transparent);
    expect(AppColors.surfaceUnified, AppPalettes.light.surfaceUnified);
  });

  testWidgets('закрытый неон виден, но не включается', (tester) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _pumpSettings(tester);
    await tester.tap(find.byKey(const ValueKey('settings-theme')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const ValueKey('theme-neon')), findsOneWidget);
    expect(find.text('Неон'), findsOneWidget);
    expect(find.text('Закрыто — сначала купите тему'), findsOneWidget);
    expect(find.byKey(const ValueKey('theme-neon-buy')), findsOneWidget);
    expect(find.text('Цена: 25000'), findsNothing);
    expect(find.textContaining('1 серебряная'), findsWidgets);
    expect(find.textContaining('2 золотых'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('theme-neon-buy')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Купить?'), findsOneWidget);
    expect(find.textContaining('1 серебряная'), findsWidgets);
    await tester.tap(find.text('Отмена'));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Купить?'), findsNothing);
    expect(find.byKey(const ValueKey('theme-neon')), findsOneWidget);

    await tester.tap(find.text('Неон'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const ValueKey('theme-neon')), findsOneWidget);
    expect(_settingsScaffold(tester).backgroundColor, Colors.transparent);
    expect(AppColors.surfaceUnified, AppPalettes.light.surfaceUnified);
  });

  testWidgets('битое значение в памяти остаётся светлой темой', (tester) async {
    SharedPreferences.setMockInitialValues({appThemePrefsKey: 'paper'});
    await _pumpSettings(tester);
    expect(find.text('Светлая'), findsOneWidget);
    expect(_settingsScaffold(tester).backgroundColor, Colors.transparent);
    expect(AppColors.surfaceUnified, AppPalettes.light.surfaceUnified);
  });

  testWidgets('фон страницы перекрашивается вместе с темой', (tester) async {
    final host = GlobalKey<_ThemeHostState>();
    await tester.pumpWidget(_ThemeHost(key: host));
    expect(_opaqueColor(tester), AppPalettes.light.surfaceUnified);

    host.currentState!.setPalette(AppPalettes.dusk);
    await tester.pump();
    expect(_opaqueColor(tester), AppPalettes.dusk.surfaceUnified);

    host.currentState!.setPalette(AppPalettes.light);
    await tester.pump();
    expect(_opaqueColor(tester), AppPalettes.light.surfaceUnified);
  });

  testWidgets('const фон оболочки тоже следует теме', (tester) async {
    final host = GlobalKey<_ThemeHostState>();
    await tester.pumpWidget(_ThemeHost(key: host, background: true));
    expect(
      tester
          .widget<ColoredBox>(
            find.descendant(
              of: find.byType(GradientBackground),
              matching: find.byType(ColoredBox),
            ),
          )
          .color,
      AppPalettes.light.surfaceUnified,
    );

    host.currentState!.setPalette(AppPalettes.night);
    await tester.pump();
    expect(
      tester
          .widget<ColoredBox>(
            find.descendant(
              of: find.byType(GradientBackground),
              matching: find.byType(ColoredBox),
            ),
          )
          .color,
      AppPalettes.night.surfaceUnified,
    );
  });

  testWidgets('экран без Theme.of перекрашивает карточку после смены темы',
      (tester) async {
    final host = GlobalKey<_ThemeHostState>();
    await tester.pumpWidget(_ThemeHost(key: host, card: true));
    expect(_cardColor(tester), AppPalettes.light.surfaceCardTranslucent);

    host.currentState!.setPalette(AppPalettes.dusk);
    await tester.pump();
    expect(_cardColor(tester), AppPalettes.dusk.surfaceCardTranslucent);
    expect(_cardColor(tester), isNot(AppPalettes.light.surfaceCardTranslucent));
  });
}

class _ThemeHost extends StatefulWidget {
  const _ThemeHost({
    super.key,
    this.background = false,
    this.card = false,
  });

  final bool background;
  final bool card;

  @override
  State<_ThemeHost> createState() => _ThemeHostState();
}

class _ThemeHostState extends State<_ThemeHost> {
  AppPalette palette = AppPalettes.light;

  void setPalette(AppPalette next) => setState(() => palette = next);

  @override
  Widget build(BuildContext context) {
    final home = widget.background
        ? const GradientBackground(child: SizedBox.expand())
        : widget.card
            ? const _PaletteCard()
            : const AppOpaqueSurface(child: SizedBox.expand());
    return MaterialApp(
      theme: buildAppTheme(palette),
      builder: (context, child) => AppThemeRebuildScope(
        themeId: palette.id,
        child: child ?? const SizedBox.shrink(),
      ),
      home: home,
    );
  }
}

class _PaletteCard extends StatelessWidget {
  const _PaletteCard();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      key: const ValueKey('palette-card'),
      color: AppColors.surfaceCard,
      child: const SizedBox.expand(),
    );
  }
}

Color? _opaqueColor(WidgetTester tester) {
  return tester
      .widget<ColoredBox>(
        find.descendant(
          of: find.byType(AppOpaqueSurface),
          matching: find.byType(ColoredBox),
        ),
      )
      .color;
}

Color? _cardColor(WidgetTester tester) {
  return tester
      .widget<ColoredBox>(find.byKey(const ValueKey('palette-card')))
      .color;
}

Future<void> _pumpSettings(WidgetTester tester) async {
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
}

Scaffold _settingsScaffold(WidgetTester tester) {
  return tester.widget<Scaffold>(
    find.descendant(
      of: find.byType(SettingsScreen),
      matching: find.byType(Scaffold),
    ),
  );
}

double _contrast(Color a, Color b) {
  final hi = math.max(_lum(a), _lum(b));
  final lo = math.min(_lum(a), _lum(b));
  return (hi + 0.05) / (lo + 0.05);
}

double _lum(Color color) {
  double channel(double x) {
    return x <= 0.04045
        ? x / 12.92
        : math.pow((x + 0.055) / 1.055, 2.4).toDouble();
  }

  return 0.2126 * channel(color.r) +
      0.7152 * channel(color.g) +
      0.0722 * channel(color.b);
}
