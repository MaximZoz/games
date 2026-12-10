import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/bluetooth/bt_chat.dart';
import 'package:multigames_client/chats/bt_chat_notify.dart';
import 'package:multigames_client/l10n/app_localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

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