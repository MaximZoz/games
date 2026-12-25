import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/auth/auth_provider.dart';
import 'package:multigames_client/auth/auth_repository.dart';
import 'package:multigames_client/core/offline_mode_provider.dart';
import 'package:multigames_client/l10n/app_localizations.dart';
import 'package:multigames_client/pets/pet_profile_block.dart';
import 'package:multigames_client/pets/pet_scene.dart';
import 'package:multigames_client/pets/pets_provider.dart';
import 'package:multigames_client/pets/pets_repository.dart';
import 'package:multigames_client/screens/pet_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_locale.dart';

class _FixedAuth extends AuthStateNotifier {
  _FixedAuth(super.ref, AuthUser user) {
    state = AsyncValue.data(user);
  }
}

void main() {
  setUp(setUpTestLocaleRu);

  testWidgets('блок питомца показывает класс и стадию', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          myPetProvider.overrideWith((ref) async => PetSnapshot.starter()),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale('ru'),
          home: Scaffold(body: OwnPetProfileBlock()),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Питомец'), findsOneWidget);
    expect(find.text('Базовый'), findsOneWidget);
    expect(find.textContaining('Птенец'), findsOneWidget);

    await tester.tap(find.byType(PetScene), warnIfMissed: false);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Бонус к награде'), findsOneWidget);
  });

  testWidgets('экран своего питомца показывает кормление и бонус', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final user = AuthUser(
      id: 'u-pet',
      email: 'pet@test.com',
      displayName: 'PetOwner',
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authStateProvider.overrideWith((ref) => _FixedAuth(ref, user)),
          myPetProvider.overrideWith((ref) async => PetSnapshot.starter()),
          offlineModeProvider.overrideWith(
            (ref) => OfflineModeNotifier(autostart: false),
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale('ru'),
          home: PetScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Питомец'), findsWidgets);
    expect(find.text('Бронза'), findsOneWidget);
    expect(find.text('Серебро'), findsOneWidget);
    expect(find.text('Золото'), findsOneWidget);
    expect(find.text('Бонус к награде'), findsOneWidget);
  });
}
