import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/bluetooth/bt_frame.dart';
import 'package:multigames_client/bluetooth/bt_profile_sync.dart';
import 'package:multigames_client/profile/profile_photos.dart';
import 'package:multigames_client/shop/shop_repository.dart';

void main() {
  test('фоновый снимок профиля режется до коротких частей', () {
    final parts = BtProfileSync.splitCoreSnap({
      'uid': 'user-1',
      'name': 'Аня',
      'ak': 'letter',
      'stats': {
        'wins': 3,
        'draws': 1,
        'losses': 2,
        'total_played': 6,
        'win_rate': 0.5,
        'total_duration_sec': 120,
      },
      'showcase': [
        for (var i = 0; i < 12; i++)
          {
            'code': 'collection-$i',
            'kind': 'collection',
            'title': 'Коллекция номер $i с длинным названием для проверки',
          },
      ],
    });
    expect(parts, isNotEmpty);
    for (final part in parts) {
      final bytes = utf8.encode(jsonEncode({'k': 'snap', ...part})).length;
      expect(bytes, lessThanOrEqualTo(btBackgroundMessageBytes));
    }
    expect(parts.any((part) => part.containsKey('stats')), isTrue);
  });

  test('куски витрины и фото склеиваются, а не затирают друг друга', () {
    final first = BtProfileSync.mergePeerShowcase(const [], [
      const InventoryItem(
        code: 'collection-a',
        kind: 'collection',
        title: 'A',
        description: '',
      ),
    ]);
    final merged = BtProfileSync.mergePeerShowcase(first, [
      const InventoryItem(
        code: 'collection-b',
        kind: 'collection',
        title: 'B',
        description: '',
      ),
    ]);
    expect(merged.map((e) => e.code), ['collection-a', 'collection-b']);

    final photos = BtProfileSync.mergePeerProfilePhotos(
      const [
        ProfilePhotoMeta(
          id: 'p1',
          userId: 'user-1',
          slot: 0,
          imageMime: 'image/jpeg',
        ),
      ],
      const [
        ProfilePhotoMeta(
          id: 'p2',
          userId: 'user-1',
          slot: 1,
          imageMime: 'image/jpeg',
        ),
      ],
    );
    expect(photos.map((e) => e.id), ['p1', 'p2']);
  });
}
