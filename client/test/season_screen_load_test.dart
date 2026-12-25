import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/l10n/l10n.dart';
import 'package:multigames_client/screens/season_screen.dart';
import 'package:multigames_client/season/season_models.dart';
import 'package:multigames_client/season/season_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

SeasonState _wins(int wins) {
  final base = SeasonState.localFallback(DateTime.utc(2026, 12, 24));
  return SeasonState(
    year: base.year,
    month: base.month,
    season: base.season,
    stage: base.stage,
    stageCount: base.stageCount,
    startsAt: base.startsAt,
    endsAt: base.endsAt,
    wins: wins,
    targetWins: base.targetWins,
    ownedCount: 0,
    ownedTotal: 12,
    rewardOwned: false,
    canClaimReward: false,
    topUpPriceBronze: base.topUpPriceBronze,
    basePriceBronze: base.basePriceBronze,
    pastPriceBronze: base.pastPriceBronze,
    launchedAt: '',
    milestones: base.milestones,
    slots: const [],
    unclaimedPast: const [],
    unclaimedCount: 0,
  );
}

Future<void> _pump(WidgetTester tester, Override override) async {
  SharedPreferences.setMockInitialValues({});
  await tester.pumpWidget(
    ProviderScope(
      overrides: [override],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('ru'),
        home: SeasonScreen(),
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('первая загрузка не показывает нулевые победы', (tester) async {
    final pending = Completer<SeasonState>();
    await _pump(
      tester,
      seasonStateProvider.overrideWith((ref) => pending.future),
    );
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('0 из 18 побед'), findsNothing);

    pending.complete(_wins(6));
    await tester.pumpAndSettle();
    expect(find.text('6 из 18 побед'), findsWidgets);
  });

  testWidgets('ошибка без прошлого статуса не рисует ноль побед',
      (tester) async {
    await _pump(
      tester,
      seasonStateProvider.overrideWith((ref) async {
        throw Exception('network');
      }),
    );
    await tester.pumpAndSettle();
    expect(find.text('Не удалось загрузить сезон'), findsOneWidget);
    expect(find.text('0 из 18 побед'), findsNothing);
  });
}
