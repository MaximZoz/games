import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/bluetooth/bt_hub.dart';
import 'package:multigames_client/bluetooth/bt_lobby.dart';
import 'package:multigames_client/bluetooth/bt_memory_radio.dart';
import 'package:multigames_client/bluetooth/bt_visible_lobbies.dart';
import 'package:multigames_client/games/checkers/checkers_offline_session.dart';

import 'support/bt_test_kit.dart';

void main() {
  test('btVisibleLobbies включает своё активное лобби', () async {
    final radio = BtMemoryAir().join('addr-visible');
    final hub = BtHub(
      radio: radio,
      supported: true,
      games: (game) => game == 'checkers' ? checkersBtAdapter : null,
    );
    await hub.init();
    await hub.enable();
    hub.lobby.open(
      game: 'checkers',
      settings: const {'mode': 'russian'},
      minPlayers: 2,
      maxPlayers: 2,
    );
    expect(hub.ready, isTrue);
    final visible = btVisibleLobbies(hub);
    expect(visible, isNotEmpty);
    expect(visible.first.game, 'checkers');
    expect(visible.first.hostId, hub.mesh.identity.deviceId);
  });
}