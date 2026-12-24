import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/l10n/l10n.dart';
import 'package:multigames_client/screens/settings_screen.dart';
import 'package:multigames_client/shop/shop_provider.dart';
import 'package:multigames_client/shop/shop_repository.dart';
import 'package:multigames_client/shop/theme_unlock.dart';
import 'package:multigames_client/ui/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AppThemeBinding.debugReset();
  });

  tearDown(AppThemeBinding.debugReset);

  test('тема и каталог узнают покупку неона', () {
    expect(inventoryOwnsNeon(const []), isFalse);
    expect(
      inventoryOwnsNeon(const [
        InventoryItem(
          code: neonThemeItemCode,
          kind: 'theme',
          title: 'Неон',
          description: '',
        ),
      ]),
      isTrue,
    );
    expect(
      catalogOwnsNeon(const [
        ShopItem(
          code: neonThemeItemCode,
          kind: 'theme',
          title: 'Неон',
          description: '',
          priceBronze: neonThemePriceBronze,
          owned: true,
        ),
      ]),
      isTrue,
    );
    expect(neonThemeItemCode, isNot('frame_neon'));
  });

  testWidgets('купленный неон включается в настройках', (tester) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          inventoryListProvider.overrideWith(
            (ref) async => const [
              InventoryItem(
                code: neonThemeItemCode,
                kind: 'theme',
                title: 'Неон',
                description: '',
              ),
            ],
          ),
          shopCatalogProvider.overrideWith((ref) async => const []),
        ],
        child: MaterialApp(
          locale: const Locale('ru'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const SettingsScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));

    await tester.tap(find.byKey(const ValueKey('settings-theme')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const ValueKey('theme-neon-buy')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('theme-neon')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Неон'), findsOneWidget);
    expect(
      tester
          .widget<Scaffold>(
            find.descendant(
              of: find.byType(SettingsScreen),
              matching: find.byType(Scaffold),
            ),
          )
          .backgroundColor,
      AppPalettes.neon.surfaceUnified,
    );
    expect(AppColors.accentStart, AppPalettes.neon.accentStart);
  });
}
