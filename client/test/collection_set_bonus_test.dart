import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/shop/collection_widgets.dart';

void main() {
  test('бонус за собранную коллекцию в бронзе/день', () {
    expect(collectionSetBonusBronze('celebration'), 500);
    expect(collectionSetBonusBronze('nature'), 500);
    expect(collectionSetBonusBronze('cosmic'), 1000);
    expect(collectionSetBonusBronze('adventure'), 2000);
    expect(collectionSetBonusBronze('legends'), 5000);
    expect(collectionSetBonusBronze('jewels'), 50000);
    expect(collectionSetBonusBronze('seasonal'), 3000);
    expect(collectionSetBonusBronze('other'), 0);
  });

  test('группы коллекций сортируются по бонусу за сбор', () {
    final sets = [...collectionSetOrder]..sort(
        (a, b) => compareCollectionSetsByDaily(a, b, collectionSetBonusBronze),
      );
    expect(sets, [
      'celebration',
      'nature',
      'cosmic',
      'adventure',
      'seasonal',
      'legends',
      'jewels',
    ]);
  });
}
