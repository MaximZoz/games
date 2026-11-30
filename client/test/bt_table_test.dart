import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/bluetooth/bt_games.dart';
import 'package:multigames_client/bluetooth/bt_table.dart';
import 'package:multigames_client/games/games_repository.dart'
    show GamesException;

import 'support/bt_test_kit.dart';

/// Стол-счётчик: одно действие меняет его несколько раз подряд.
class _Counter extends ChangeNotifier with BtTableMixin {
  _Counter(BtTableSetup setup) : gameId = setup.gameId {
    btSeats = setup.seats;
    btGuest = setup.guest;
    final first = setup.firstView;
    if (first != null) btShow(first);
  }

  @override
  final String gameId;

  int value = 0;

  /// Гость: что показал хост.
  final List<int> shown = [];

  @override
  bool get btOver => false;

  @override
  Map<String, dynamic> btView(int seat) => {
        'value': value,
        // Вид потяжелее: в эфире он идёт несколькими кусками.
        'pad': List.filled(40, 'x' * 20),
      };

  @override
  Future<void> btAct(int seat, Map<String, dynamic> action) async {
    final steps = action['steps'] as int;
    if (steps < 0) throw GamesException(400, 'bad steps');
    for (var i = 0; i < steps; i++) {
      value++;
      notifyListeners();
      // Следующая перемена застаёт прошлый вид ещё в пути.
      await Future<void>.delayed(Duration.zero);
    }
  }

  @override
  void btSeatLeft(int seat) {}

  @override
  void btShow(Map<String, dynamic> view) {
    shown.add(view['value'] as int);
    notifyListeners();
  }

  @override
  void dispose() {
    btDisposed();
    super.dispose();
  }
}

final BtGameAdapter _adapter =
    BtGameAdapter(game: 'test', create: _Counter.new);

void main() {
  late BtTestTables<_Counter> tables;

  tearDown(() => tables.dispose());

  test('ответ хоста приходит после вида с результатом действия', () async {
    tables = await BtTestTables.open<_Counter>(_adapter);
    final guest = tables.tables[1];
    for (var round = 1; round <= 5; round++) {
      await guest.btSend({'steps': 3});
      // Ждать ничего не надо: стол гостя уже в новом состоянии.
      expect(guest.shown.last, round * 3);
    }
  });

  test('отклонённое действие: ошибка доходит, стол не меняется', () async {
    tables = await BtTestTables.open<_Counter>(_adapter);
    final guest = tables.tables[1];
    await guest.btSend({'steps': 2});
    await expectLater(
      guest.btSend({'steps': -1}),
      throwsA(isA<GamesException>()),
    );
    expect(guest.shown.last, 2);
    expect(tables.hostTable.value, 2);
  });
}
