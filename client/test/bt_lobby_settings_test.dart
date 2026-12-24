import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/bluetooth/bt_lobby_settings.dart';

void main() {
  test('служебные ключи адреса не входят в настройки партии', () {
    expect(
      btLobbySettingsFromQuery({
        'deck': '24',
        'join': 'abc',
        'invite': '1',
      }),
      {'deck': '24'},
    );
  });

  test('24 и 36 карт — разные настройки, третьего варианта нет', () {
    expect(
      btLobbySettingsMatch({'deck': '24'}, {'deck': '36'}),
      isFalse,
    );
    expect(
      btLobbySettingsMatch({'deck': 24}, {'deck': '24'}),
      isTrue,
    );
  });
}
