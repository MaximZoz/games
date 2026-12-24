import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/game_engine/game_engine.dart';
import 'package:multigames_client/games/offline_ttt_session.dart';

import 'support/bt_test_kit.dart';

void main() {
  late BtTestTables<OfflineTttSession> tables;

  Future<void> open() async {
    tables = await BtTestTables.open<OfflineTttSession>(
      tictactoeBtAdapter,
      settings: {'variant': variantClassic, 'swap': '1'},
    );
  }

  tearDown(() => tables.dispose());

  OfflineTttSession host() => tables.tables[0];
  OfflineTttSession guest() => tables.tables[1];

  Future<void> finish() async {
    await host().forfeit();
    await btWaitFor(() => host().btOver && guest().btOver);
  }

  test('реванш по Bluetooth начинается только после согласия', () async {
    await open();
    await finish();

    await guest().btOfferRematch();
    await btWaitFor(() => host().btRematchIncoming);
    expect(host().btOver, isTrue);
    expect(guest().btOver, isTrue);
    expect(guest().btRematchWaiting, isTrue);

    await host().btAcceptRematch(restartNow: () async => host().restart());
    await btWaitFor(() => !host().btOver && !guest().btOver);
    expect(host().view.filledCellCount, 0);
    expect(guest().view.filledCellCount, 0);
  });

  test('отказ от реванша не начинает новую партию', () async {
    await open();
    await finish();

    await host().btOfferRematch();
    await btWaitFor(() => guest().btRematchIncoming);
    await guest().btDeclineRematch();
    await btWaitFor(() => host().btRematchDeclined);
    expect(host().btOver, isTrue);
    expect(guest().btOver, isTrue);
  });

  test('отмена ожидания снимает предложение реванша', () async {
    await open();
    await finish();

    await guest().btOfferRematch();
    await btWaitFor(() => host().btRematchIncoming);
    await guest().btCancelRematch();
    await btWaitFor(() => !host().btRematchIncoming && !guest().btRematchWaiting);
    expect(host().btOver, isTrue);
  });
}
