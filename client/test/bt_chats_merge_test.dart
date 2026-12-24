import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/bluetooth/bt_hub.dart';
import 'package:multigames_client/bluetooth/bt_memory_radio.dart';
import 'package:multigames_client/chats/bt_chats_merge.dart';
import 'package:multigames_client/chats/chats_repository.dart';

import 'support/bt_test_kit.dart';

ChatPreviewItem _online(String id, String name) {
  return ChatPreviewItem(
    chatID: 'chat-$id',
    user: ChatUserItem(id: id, displayName: name, isOnline: true),
    lastMessage: null,
    unreadCount: 0,
    createdAt: '',
    updatedAt: '2026-01-02T00:00:00Z',
  );
}

void main() {
  test('друг рядом получает значок Bluetooth, незнакомец встаёт сверху',
      () async {
    final air = BtMemoryAir();
    final a = BtHub(
      radio: air.join('a'),
      supported: true,
      store: BtMemoryStore(),
      meshBuilder: btFastMesh,
      resetSessions: () {},
    )..setProfile(const BtProfile(authId: 'u-a', name: 'Аня'));
    final friend = BtHub(
      radio: air.join('b'),
      supported: true,
      store: BtMemoryStore(),
      meshBuilder: btFastMesh,
      resetSessions: () {},
    )..setProfile(const BtProfile(authId: 'u-friend', name: 'Борис'));
    final stranger = BtHub(
      radio: air.join('c'),
      supported: true,
      store: BtMemoryStore(),
      meshBuilder: btFastMesh,
      resetSessions: () {},
    )..setProfile(const BtProfile(authId: 'u-stranger', name: 'Вера'));
    await a.init();
    await friend.init();
    await stranger.init();
    await a.enable();
    await friend.enable();
    await stranger.enable();
    await btWaitFor(() => a.peers.length >= 2);

    final merged = mergeOnlineChatsWithBluetooth(
      online: [_online('u-friend', 'Борис'), _online('u-other', 'Глеб')],
      hub: a,
      selfUserId: 'u-a',
    );

    expect(merged.first.nearbyNow, isTrue);
    expect(merged.any((c) => c.user.displayName == 'Вера' && c.nearbyNow), isTrue);
    final friendRow = merged.firstWhere((c) => c.user.id == 'u-friend');
    expect(friendRow.nearbyBluetooth, isTrue);
    expect(friendRow.chatID, 'chat-u-friend');
    expect(nearbyChatsCount(merged), greaterThanOrEqualTo(2));
    expect(merged.last.user.id, 'u-other');

    a.dispose();
    friend.dispose();
    stranger.dispose();
  });
}
