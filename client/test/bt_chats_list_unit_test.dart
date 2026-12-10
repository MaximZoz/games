import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/bluetooth/bt_hub.dart';
import 'package:multigames_client/bluetooth/bt_memory_radio.dart';
import 'package:multigames_client/chats/bt_chat_bridge.dart';

import 'support/bt_test_kit.dart';

void main() {
  test('btHubChatPreviews видит соседа после enable', () async {
    final air = BtMemoryAir();
    final a = BtHub(
      radio: air.join('a'),
      supported: true,
      store: BtMemoryStore(),
      meshBuilder: btFastMesh,
      resetSessions: () {},
    )
      ..setProfile(const BtProfile(authId: 'u-bt-ui', name: 'Аня'))
      ..setOffline(true);
    final b = BtHub(
      radio: air.join('b'),
      supported: true,
      store: BtMemoryStore(),
      meshBuilder: btFastMesh,
      resetSessions: () {},
    )
      ..setProfile(const BtProfile(authId: 'u-b', name: 'Борис'))
      ..setOffline(true);
    await a.init();
    await b.init();
    await a.enable();
    await b.enable();
    await btWaitFor(() => a.peers.isNotEmpty);

    final previews = btHubChatPreviews(a, 'u-bt-ui');
    expect(previews, isNotEmpty);
    expect(
      previews.any((p) => p.user.displayName == 'Борис'),
      isTrue,
    );
  });
}