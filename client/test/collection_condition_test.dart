import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/l10n/app_localizations.dart';
import 'package:multigames_client/shop/collection_condition.dart';
import 'package:multigames_client/shop/collection_widgets.dart';

void main() {
  final acquired = DateTime.utc(2024, 1, 15, 12);

  test('состояние коллекции по возрасту владения', () {
    expect(
      collectionConditionAt(acquired, acquired),
      CollectionCondition.fresh,
    );
    expect(
      collectionConditionAt(acquired, acquired.add(const Duration(days: 6))),
      CollectionCondition.fresh,
    );
    expect(
      collectionConditionAt(acquired, acquired.add(const Duration(days: 7))),
      CollectionCondition.worn,
    );
    expect(
      collectionConditionAt(acquired, DateTime.utc(2024, 2, 15, 12)),
      CollectionCondition.worn,
    );
    expect(
      collectionConditionAt(acquired, DateTime.utc(2024, 3, 15, 12)),
      CollectionCondition.tired,
    );
    expect(
      collectionConditionAt(acquired, DateTime.utc(2024, 7, 15, 12)),
      CollectionCondition.shabby,
    );
    expect(
      collectionConditionAt(acquired, DateTime.utc(2025, 1, 15, 12)),
      CollectionCondition.vintage,
    );
  });

  test('эликсир двигает состояние и не выдаёт винтаж', () {
    final acquired = DateTime.utc(2024, 1, 15, 12);
    final fresh = acquired.add(const Duration(days: 1));
    expect(
      collectionConditionEffective(acquired: acquired, now: fresh, shift: 1),
      CollectionCondition.worn,
    );
    final shabby = DateTime.utc(2024, 9, 15, 12);
    expect(
      collectionConditionEffective(acquired: acquired, now: shabby, shift: 1),
      CollectionCondition.shabby,
    );
    final boost = DateTime.utc(2024, 12, 15, 12);
    expect(
      collectionConditionEffective(
        acquired: acquired,
        now: shabby,
        vintageAt: boost,
      ),
      CollectionCondition.shabby,
    );
    expect(
      collectionConditionEffective(
        acquired: acquired,
        now: boost,
        vintageAt: boost,
      ),
      CollectionCondition.vintage,
    );
    final next = nextCollectionCondition(
      acquired: acquired,
      now: fresh,
      shift: 0,
    );
    expect(next?.condition, CollectionCondition.worn);
    expect(next?.at, acquired.add(const Duration(days: 7)));
    expect(
      nextCollectionCondition(
        acquired: acquired,
        now: DateTime.utc(2026, 1, 15, 12),
      ),
      isNull,
    );
    expect(
      collectionRefundBronze(
        priceBronze: 1000,
        acquiredAt: acquired.toIso8601String(),
        now: DateTime.utc(2024, 4, 15, 12),
        conditionShift: 1,
      ),
      1000,
    );
  });

  test('пустая дата не становится винтажем', () {
    expect(collectionConditionOf(null), CollectionCondition.fresh);
    expect(collectionConditionOf(''), CollectionCondition.fresh);
  });

  test('выкуп: 80, 60, 40, 100 и 300 процентов', () {
    int refund(DateTime at) => collectionRefundBronze(
          priceBronze: 1000,
          acquiredAt: acquired.toIso8601String(),
          now: at,
        );
    expect(refund(acquired.add(const Duration(days: 1))), 800);
    expect(refund(acquired.add(const Duration(days: 20))), 600);
    expect(refund(DateTime.utc(2024, 4, 15)), 400);
    expect(refund(DateTime.utc(2024, 9, 15)), 1000);
    expect(refund(DateTime.utc(2025, 2, 15)), 3000);
    expect(
      collectionRefundBronze(priceBronze: 0, acquiredAt: null),
      0,
    );
  });

  test('подписи состояний на русском', () {
    final l10n = lookupAppLocalizations(const Locale('ru'));
    expect(
      collectionConditionName(l10n, CollectionCondition.fresh),
      'Новое',
    );
    expect(
      collectionConditionName(l10n, CollectionCondition.worn),
      'Потрепанное',
    );
    expect(
      collectionConditionName(l10n, CollectionCondition.tired),
      'Уставшее',
    );
    expect(
      collectionConditionName(l10n, CollectionCondition.shabby),
      'Ветхое',
    );
    expect(
      collectionConditionName(l10n, CollectionCondition.vintage),
      'Винтаж',
    );
    expect(l10n.shopCollectionsHelp, contains('продажа 80% от стоимости'));
    expect(l10n.shopCollectionsHelp, contains('продажа 300% от стоимости'));
    expect(l10n.shopCollectionsHelp, contains('Винтаж'));
    expect(l10n.shopCollectionsHelp, contains('200%'));
    expect(l10n.shopCollectionsHelp, contains('300%'));
  });

  test('дневной доход зависит от состояния', () {
    final acquired = DateTime.utc(2024, 3, 1);
    int income(DateTime at) => collectionDailyIncomeBronze(
          baseBronze: 100,
          acquiredAt: acquired.toIso8601String(),
          now: at,
        );
    expect(income(acquired.add(const Duration(days: 1))), 100);
    expect(income(acquired.add(const Duration(days: 20))), 60);
    expect(income(DateTime.utc(2024, 6, 1)), 40);
    expect(income(DateTime.utc(2024, 11, 1)), 100);
    expect(income(DateTime.utc(2025, 4, 1)), 200);
    expect(collectionSetIncomeBronze('nature', allVintage: false), 500);
    expect(collectionSetIncomeBronze('nature', allVintage: true), 1500);
    expect(collectionSetIncomeBronze('jewels', allVintage: true), 150000);
  });

  test('продать можно только новое или винтаж', () {
    final acquired = DateTime.utc(2024, 3, 1);
    bool can(DateTime at) => collectionCanSell(
          acquiredAt: acquired.toIso8601String(),
          now: at,
        );
    expect(can(acquired.add(const Duration(days: 1))), isTrue);
    expect(can(acquired.add(const Duration(days: 20))), isFalse);
    expect(can(DateTime.utc(2024, 6, 1)), isFalse);
    expect(can(DateTime.utc(2024, 11, 1)), isFalse);
    expect(can(DateTime.utc(2025, 4, 1)), isTrue);
    expect(collectionCanSell(acquiredAt: null), isTrue);
    final l10n = lookupAppLocalizations(const Locale('ru'));
    expect(
      l10n.shopCollectionsHelp.startsWith(
        'Продать можно только новую или винтажную коллекцию',
      ),
      isTrue,
    );
    expect(l10n.inventoryCollectionNotSellable, contains('винтаж'));
    expect(l10n.inventoryCollectionNotSellableTitle, 'Нельзя продать');
    expect(
      l10n.inventoryCollectionNotSellableHint,
      contains('эликсир'),
    );
    expect(
      l10n.inventoryCollectionNotSellableHint,
      contains('новый предмет или винтажный'),
    );
  });

  test('шкала стоит внутри текущего состояния', () {
    final bought = DateTime.utc(2024, 3, 1);
    double at(DateTime now, {int shift = 0, DateTime? vintageAt}) {
      final condition = collectionConditionEffective(
        acquired: bought,
        now: now,
        shift: shift,
        vintageAt: vintageAt,
      );
      return collectionConditionScaleT(
        condition: condition,
        acquired: bought,
        now: now,
        shift: shift,
        vintageAt: vintageAt,
      );
    }

    expect(at(bought), closeTo(0, 0.001));
    expect(
        at(bought.add(const Duration(days: 3, hours: 12))), closeTo(0.1, 0.02));
    final worn = at(bought.add(const Duration(days: 20)));
    expect(worn, greaterThan(0.2));
    expect(worn, lessThan(0.4));
    final shifted = at(DateTime.utc(2024, 6, 1), shift: -1);
    expect(shifted, greaterThan(0.2));
    expect(shifted, lessThan(0.4));
    expect(at(DateTime.utc(2025, 4, 1)), 1);
    expect(
      collectionConditionScaleT(
        condition: CollectionCondition.fresh,
        acquired: null,
        now: bought,
      ),
      0,
    );
  });
}
