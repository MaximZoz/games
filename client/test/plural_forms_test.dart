import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/l10n/app_localizations.dart';
import 'package:multigames_client/ui/widgets/coin_icon.dart';

import 'test_locale.dart';

void main() {
  setUp(setUpTestLocaleRu);
  final l10n = lookupAppLocalizations(const Locale('ru'));

  test('возраст склоняется после числа', () {
    expect(l10n.profileAgeYears(1), '1 год');
    expect(l10n.profileAgeYears(2), '2 года');
    expect(l10n.profileAgeYears(5), '5 лет');
    expect(l10n.profileAgeYears(21), '21 год');
    expect(l10n.profileAgeYears(22), '22 года');
    expect(l10n.profileAgeYears(25), '25 лет');
    expect(l10n.profileAgeYears(33), '33 года');
  });

  test('монеты и номиналы склоняются после числа', () {
    expect(l10n.coinsGrantedTitle(1), 'Вам начислена 1 монета');
    expect(l10n.coinsGrantedTitle(2), 'Вам начислено 2 монеты');
    expect(l10n.coinsGrantedTitle(5), 'Вам начислено 5 монет');
    expect(l10n.coinsGrantedTitle(21), 'Вам начислена 21 монета');
    expect(formatRewardBronze(1), '1 бронзовая');
    expect(formatRewardBronze(2), '2 бронзовые');
    expect(formatRewardBronze(5), '5 бронзовых');
    expect(formatRewardBronze(21), '21 бронзовая');
  });
}
