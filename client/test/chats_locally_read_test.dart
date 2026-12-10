import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/chats/chats_provider.dart';
import 'package:multigames_client/chats/chats_repository.dart';

ChatPreviewItem _chat(String id, {required int unread}) {
  return ChatPreviewItem(
    chatID: id,
    user: ChatUserItem(id: 'u-$id'),
    lastMessage: null,
    unreadCount: unread,
    createdAt: '',
    updatedAt: '',
  );
}

void main() {
  test('открытый чат не поднимает unread после reload списка', () {
    final chats = [
      _chat('a', unread: 2),
      _chat('b', unread: 1),
    ];
    final visible = applyLocallyReadChats(chats, {'a'});
    expect(visible[0].unreadCount, 0);
    expect(visible[1].unreadCount, 1);
    expect(
      visible.fold<int>(0, (sum, item) => sum + item.unreadCount),
      1,
    );
  });

  test('Bluetooth снимает маску, когда хаб уже видит новое входящее', () {
    final chats = [
      _chat('bt-peer', unread: 1),
      _chat('bt-other', unread: 0),
    ];
    final kept = locallyReadIdsToForget(
      localRead: {'bt-peer', 'bt-other', 'gone'},
      chats: chats,
      bluetooth: true,
    );
    expect(kept, {'gone'});
    final visible = applyLocallyReadChats(chats, kept);
    expect(visible[0].unreadCount, 1);
    expect(visible[1].unreadCount, 0);
  });

  test('онлайн держит маску, пока сервер отдаёт старый unread', () {
    final chats = [_chat('a', unread: 2)];
    final kept = locallyReadIdsToForget(
      localRead: {'a'},
      chats: chats,
      bluetooth: false,
    );
    expect(kept, {'a'});
    expect(applyLocallyReadChats(chats, kept).single.unreadCount, 0);
  });
}
