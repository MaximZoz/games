import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/bluetooth/bt_hub.dart';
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

  test('сосед сразу видит только что созданное лобби', () async {
    final air = BtMemoryAir();
    BtHub hub(String address, String name) {
      return BtHub(
        radio: air.join(address),
        supported: true,
        store: BtMemoryStore(),
        meshBuilder: btFastMesh,
        games: (game) => game == 'checkers' ? checkersBtAdapter : null,
        resetSessions: () {},
      )..setProfile(BtProfile(authId: 'user-$address', name: name));
    }

    final host = hub('addr-host', 'Аня');
    final guest = hub('addr-guest', 'Борис');
    addTearDown(() async {
      host.dispose();
      guest.dispose();
    });
    await host.init();
    await guest.init();
    await host.enable();
    await guest.enable();
    await btWaitFor(
      () => host.mesh.isConnected(guest.mesh.identity.deviceId),
    );
    host.lobby.open(
      game: 'checkers',
      settings: const {'mode': 'russian'},
      minPlayers: 2,
      maxPlayers: 2,
    );
    await btWaitFor(
      () => btVisibleLobbies(guest).any(
        (lobby) => lobby.hostId == host.mesh.identity.deviceId,
      ),
    );
    final seen = btVisibleLobbies(guest).firstWhere(
      (lobby) => lobby.hostId == host.mesh.identity.deviceId,
    );
    expect(seen.game, 'checkers');
    expect(seen.hostName, 'Аня');
  });
}