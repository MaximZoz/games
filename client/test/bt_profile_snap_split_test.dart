import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/bluetooth/bt_frame.dart';
import 'package:multigames_client/bluetooth/bt_profile_sync.dart';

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
}
