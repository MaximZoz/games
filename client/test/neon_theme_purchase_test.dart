import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/auth/auth_provider.dart';
import 'package:multigames_client/auth/auth_repository.dart';
import 'package:multigames_client/core/app_theme_provider.dart';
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

  test('пока сессия грузится, пустой инвентарь не значит «не куплено»', () {
    expect(
      neonOwnedFromSources(
        auth: const AsyncValue.loading(),
        inventory: const AsyncValue.data(<InventoryItem>[]),
        catalog: const AsyncValue.data(<ShopItem>[]),
      ),
      isNull,
    );
    expect(
      neonOwnedFromSources(
        auth: AsyncValue.data(_user()),
        inventory: const AsyncValue.loading(),
        catalog: const AsyncValue.data(<ShopItem>[]),
      ),
      isNull,
    );
    expect(
      neonOwnedFromSources(
        auth: AsyncValue.data(_user()),
        inventory: const AsyncValue.data(<InventoryItem>[]),
        catalog: const AsyncValue.data(<ShopItem>[]),
      ),
      isFalse,
    );
    expect(
      neonOwnedFromSources(
        auth: const AsyncValue.data(null),
        inventory: const AsyncValue.data(<InventoryItem>[]),
        catalog: const AsyncValue.data(<ShopItem>[]),
      ),
      isFalse,
    );
  });

  testWidgets(
      'на холодном старте купленный неон не сбрасывается пустым инвентарём',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      appThemePrefsKey: 'neon',
      neonThemeOwnedPrefsKey: true,
    });
    final repo = _HoldAuthRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(repo),
          inventoryListProvider.overrideWith((ref) async {
            final user = ref.watch(authStateProvider).valueOrNull;
            if (user == null) return const <InventoryItem>[];
            return const [
              InventoryItem(
                code: neonThemeItemCode,
                kind: 'theme',
                title: 'Неон',
                description: '',
              ),
            ];
          }),
          shopCatalogProvider.overrideWith((ref) async {
            final user = ref.watch(authStateProvider).valueOrNull;
            if (user == null) return const <ShopItem>[];
            return const [
              ShopItem(
                code: neonThemeItemCode,
                kind: 'theme',
                title: 'Неон',
                description: '',
                priceBronze: neonThemePriceBronze,
                owned: true,
              ),
            ];
          }),
        ],
        child: MaterialApp(
          locale: const Locale('ru'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Consumer(
            builder: (context, ref, _) {
              final themeId = ref.watch(appThemeIdProvider);
              return Scaffold(
                backgroundColor: AppPalettes.byId(themeId).surfaceUnified,
                body: Text(themeId.name),
              );
            },
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    expect(find.text('neon'), findsOneWidget);
    expect(
      tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
      AppPalettes.neon.surfaceUnified,
    );
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(neonThemeOwnedPrefsKey), isTrue);

    repo.release(_user());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 80));
    expect(find.text('neon'), findsOneWidget);
    expect(
      tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
      AppPalettes.neon.surfaceUnified,
    );
    expect(prefs.getBool(neonThemeOwnedPrefsKey), isTrue);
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

  testWidgets(
      'включённый неон выбирается, пока инвентарь ещё не подтвердил покупку',
      (tester) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({
      appThemePrefsKey: 'neon',
      neonThemeOwnedPrefsKey: true,
    });
    final repo = _HoldAuthRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(repo),
          inventoryListProvider.overrideWith((ref) async {
            final user = ref.watch(authStateProvider).valueOrNull;
            if (user == null) return const <InventoryItem>[];
            return const [
              InventoryItem(
                code: neonThemeItemCode,
                kind: 'theme',
                title: 'Неон',
                description: '',
              ),
            ];
          }),
          shopCatalogProvider.overrideWith((ref) async {
            final user = ref.watch(authStateProvider).valueOrNull;
            if (user == null) return const <ShopItem>[];
            return const [
              ShopItem(
                code: neonThemeItemCode,
                kind: 'theme',
                title: 'Неон',
                description: '',
                priceBronze: neonThemePriceBronze,
                owned: true,
              ),
            ];
          }),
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
    expect(find.text('Неон'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('settings-theme')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const ValueKey('theme-neon-buy')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('theme-neon')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const ValueKey('theme-neon')), findsNothing);
    expect(find.text('Сначала купите тему «Неон»'), findsNothing);
    expect(find.text('Неон'), findsOneWidget);
    repo.release(_user());
  });
}

AuthUser _user() => AuthUser(
      id: 'u-neon',
      email: 'neon@test.com',
      displayName: 'neon',
    );

class _HoldAuthRepository extends AuthRepository {
  final Completer<AuthUser?> _stored = Completer<AuthUser?>();

  void release(AuthUser user) {
    if (!_stored.isCompleted) _stored.complete(user);
  }

  @override
  Future<AuthUser?> getStoredUser() => _stored.future;

  @override
  Future<AuthUser?> fetchCurrentUser() async =>
      _stored.isCompleted ? _stored.future : null;
}
