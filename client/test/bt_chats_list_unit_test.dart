import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/auth/auth_provider.dart';
import 'package:multigames_client/auth/auth_repository.dart';
import 'package:multigames_client/bluetooth/bt_hub.dart';
import 'package:multigames_client/bluetooth/bt_memory_radio.dart';
import 'package:multigames_client/bluetooth/bt_providers.dart';
import 'package:multigames_client/chats/bt_chat_bridge.dart';
import 'package:multigames_client/chats/chats_provider.dart';

import 'support/bt_test_kit.dart';

class _BtListAuth extends AuthStateNotifier {
  _BtListAuth(super.ref) {
    state = AsyncValue.data(
      AuthUser(id: 'u-bt-ui', email: 'bt@test.com', displayName: 'Аня'),
    );
  }
}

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

  test('btChatsListFromHub догоняет хаб после входящего, не снимок при входе',
      () async {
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
    final bId = b.mesh.identity.deviceId;

    final container = ProviderContainer();
    addTearDown(container.dispose);

    final atOpen = btChatsListPreviewsForHub(a, 'u-bt-ui');
    expect(atOpen, isNotEmpty);
    updateChatsListCacheState(
      container.read(chatsListCacheProvider.notifier),
      atOpen,
    );

    expect(b.chat.send(a.mesh.identity.deviceId, 'новое после входа'), isTrue);
    await btWaitFor(() => a.chat.totalUnread == 1);

    final stale = container.read(chatsListCacheProvider)!.chats;
    expect(stale.any((c) => c.lastMessage?.body == 'новое после входа'), isFalse);

    final fresh = btChatsListPreviewsForHub(a, 'u-bt-ui');
    expect(
      fresh.any(
        (c) =>
            c.user.id == bId && (c.lastMessage?.body ?? '').contains('новое'),
      ),
      isTrue,
    );
    expect(fresh.any((c) => c.user.id == bId && c.unreadCount == 1), isTrue);
  });
}