// Включили офлайн на экране, который живёт только на API, — роутер уводит.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/core/offline_mode_provider.dart';
import 'package:multigames_client/core/server_link.dart';
import 'package:multigames_client/router.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Offline extends OfflineModeNotifier {
  _Offline() : super(autostart: false);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(ServerLink.instance.reset);
  tearDown(ServerLink.instance.reset);

  test('сетевые экраны в офлайне уводят на доступные', () {
    expect(offlineRedirectFor('/friends'), '/games');
    expect(offlineRedirectFor('/chats'), '/games');
    expect(offlineRedirectFor('/chats/room-1'), '/games');
    expect(offlineRedirectFor('/games/durak/lobby/abc'), '/games');
    expect(offlineRedirectFor('/games/durak/game/abc'), '/games');
    expect(offlineRedirectFor('/shop/stakes'), '/shop');
    expect(offlineRedirectFor('/stats'), '/');
    expect(offlineRedirectFor('/admin'), '/games');
  });

  test('экраны, которые работают без сервера, остаются', () {
    expect(offlineRedirectFor('/'), isNull);
    expect(offlineRedirectFor('/games'), isNull);
    expect(offlineRedirectFor('/profile'), isNull);
    expect(offlineRedirectFor('/settings'), isNull);
    expect(offlineRedirectFor('/games/durak/offline'), isNull);
    expect(
      offlineRedirectFor('/games/durak/game/offline%3Aabc'),
      isNull,
    );
  });

  test('с Bluetooth в офлайне остаются «Сообщения» с соседями', () {
    expect(offlineRedirectFor('/chats', bluetooth: true), isNull);
    expect(offlineRedirectFor('/chats/bt-abc123', bluetooth: true), isNull);
    // Серверный диалог без сети не открыть — показываем список соседей.
    expect(offlineRedirectFor('/chats/room-1', bluetooth: true), '/chats');
    // Друзья и сетевые партии Bluetooth не возвращает.
    expect(offlineRedirectFor('/friends', bluetooth: true), '/games');
    expect(
      offlineRedirectFor('/games/durak/lobby/abc', bluetooth: true),
      '/games',
    );
  });

  test('лобби по Bluetooth открывается только там, где он есть', () {
    expect(isBtLobbyPath('/games/checkers/bluetooth'), isTrue);
    expect(isBtLobbyPath('/games/checkers/offline'), isFalse);
    expect(isBtLobbyPath('/games'), isFalse);
    expect(
      offlineRedirectFor('/games/checkers/bluetooth', bluetooth: true),
      isNull,
    );
    expect(offlineRedirectFor('/games/checkers/bluetooth'), '/games');
    // Адрес переписки с соседом без Bluetooth тоже уводит в каталог.
    expect(offlineRedirectFor('/chats/bt-abc123'), '/games');
  });

  test('редирект видит офлайн уже в слушателе смены режима',
      () async {
    SharedPreferences.setMockInitialValues({});
    final offline = _Offline();
    final container = ProviderContainer(
      overrides: [offlineModeProvider.overrideWith((ref) => offline)],
    );
    addTearDown(container.dispose);

    // Как в роутере: режим читается прямо в слушателе offlineModeProvider.
    bool? seenInListener;
    final watcher = Provider<void>((ref) {
      ref.listen<OfflineModeState>(offlineModeProvider, (_, __) {
        seenInListener = routerSeesOffline(ref);
      });
    });
    container.read(watcher);
    // В приложении производный провайдер уже посчитан и на него подписаны.
    container.listen<bool>(isOfflineProvider, (_, __) {});

    await offline.setPreference(OfflinePreference.offline);

    expect(seenInListener, isTrue);
  });
}
