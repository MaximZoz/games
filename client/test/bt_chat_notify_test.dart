import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/bluetooth/bt_chat.dart';
import 'package:multigames_client/bluetooth/bt_providers.dart';
import 'package:multigames_client/chats/bt_chat_notify.dart';
import 'package:multigames_client/l10n/app_localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('баннер BT-чата не зависит от звука, только от категории chat', () {
    expect(
      btChatTrayNotifyAllowed(webPushEnabled: false, chatCategory: false),
      isTrue,
    );
    expect(
      btChatTrayNotifyAllowed(webPushEnabled: true, chatCategory: true),
      isTrue,
    );
    expect(
      btChatTrayNotifyAllowed(webPushEnabled: true, chatCategory: false),
      isFalse,
    );
  });

  test('баннер не показываем для прочитанного диалога', () {
    final entry = BtChatEntry(
      deviceId: 'peer-1',
      name: 'Anna',
      avatarKind: 'letter',
      avatarValue: 'A',
      nearby: true,
      unread: 0,
      last: BtChatMessage(
        id: 'm1',
        mine: false,
        text: 'hi',
        at: DateTime.utc(2026, 1, 1),
      ),
    );
    expect(
      shouldShowBtChatTrayNotification(
        entry: entry,
        currentPath: '/chats',
        lastNotifiedMessageId: null,
      ),
      isFalse,
    );
  });

  test('баннер Bluetooth-чата не ждёт открытия раздела «Сообщения»', () {
    final entry = BtChatEntry(
      deviceId: 'peer-2',
      name: 'Boris',
      avatarKind: 'letter',
      avatarValue: 'B',
      nearby: true,
      unread: 1,
      last: BtChatMessage(
        id: 'm3',
        mine: false,
        text: 'hello',
        at: DateTime.utc(2026, 1, 3),
      ),
    );
    expect(
      shouldShowBtChatTrayNotification(
        entry: entry,
        currentPath: '/games',
        lastNotifiedMessageId: null,
      ),
      isTrue,
    );
  });

  test('баннер для непрочитанного входящего вне комнаты', () {
    final entry = BtChatEntry(
      deviceId: 'peer-1',
      name: 'Anna',
      avatarKind: 'letter',
      avatarValue: 'A',
      nearby: true,
      unread: 2,
      last: BtChatMessage(
        id: 'm2',
        mine: false,
        text: 'ping',
        at: DateTime.utc(2026, 1, 2),
      ),
    );
    expect(
      shouldShowBtChatTrayNotification(
        entry: entry,
        currentPath: '/chats',
        lastNotifiedMessageId: null,
      ),
      isTrue,
    );
    expect(
      shouldShowBtChatTrayNotification(
        entry: entry,
        currentPath: btChatPath('peer-1'),
        lastNotifiedMessageId: null,
      ),
      isFalse,
    );
  });

  test('тело уведомления для фото без подписи', () {
    final l10n = lookupAppLocalizations(const Locale('ru'));
    final body = btChatNotifyBody(
      BtChatMessage(
        id: '1',
        mine: false,
        text: '📷',
        at: DateTime.utc(2026, 1, 1),
        images: const [
          BtChatImage(base64: 'a', mime: 'image/jpeg'),
        ],
      ),
      l10n,
    );
    expect(body, l10n.photo);
  });
}