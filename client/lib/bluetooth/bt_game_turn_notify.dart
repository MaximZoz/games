import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multigames_client/auth/auth_provider.dart';
import 'package:multigames_client/bluetooth/bt_providers.dart';
import 'package:multigames_client/core/locale_provider.dart';
import 'package:multigames_client/core/local_notify.dart';
import 'package:multigames_client/core/push_nav_paths.dart';
import 'package:multigames_client/core/sfx.dart';
import 'package:multigames_client/core/web_push_provider.dart';
import 'package:multigames_client/games/battleship/battleship_offline_session.dart';
import 'package:multigames_client/games/checkers/checkers_offline_session.dart';
import 'package:multigames_client/games/chess/chess_offline_session.dart';
import 'package:multigames_client/games/domino/domino_offline_session.dart';
import 'package:multigames_client/games/durak/durak_offline_session.dart';
import 'package:multigames_client/games/nardy/nardy_offline_session.dart';
import 'package:multigames_client/games/offline_session_hold.dart';
import 'package:multigames_client/games/offline_ttt_session.dart';
import 'package:multigames_client/games/poker/poker_offline_session.dart';
import 'package:multigames_client/games/uno/uno_offline_session.dart';
import 'package:multigames_client/ui/mobile_toolbar_provider.dart';

/// Память хода живёт дольше провайдера: хаб часто шлёт notifyListeners.
class BtGameTurnNotifyMemory {
  bool wasMyTurn = false;
  String? lastGameId;

  /// true — ход только что стал моим, повтор того же хода гасится.
  bool note({required bool isMyTurn, String? gameId}) {
    final id = (gameId ?? '').trim();
    final sameGame = id.isEmpty || id == lastGameId;
    final was = sameGame && wasMyTurn;
    wasMyTurn = isMyTurn;
    if (id.isNotEmpty) lastGameId = id;
    if (!isMyTurn) return false;
    return !was;
  }

  void clear() {
    wasMyTurn = false;
    lastGameId = null;
  }
}

final BtGameTurnNotifyMemory btGameTurnNotifyMemory = BtGameTurnNotifyMemory();

/// Как онлайн-мост: баннер только когда ход впервые стал моим.
@visibleForTesting
bool shouldShowBtGameTurnNotification({
  required bool becameMyTurn,
  required bool watchingBoard,
  required bool background,
}) {
  if (!becameMyTurn) return false;
  if (!background && watchingBoard) return false;
  return true;
}

/// Ход в Bluetooth-партии: локальный баннер, как `game_turn_*` у онлайн-стола.
final btGameTurnLocalNotifyProvider = Provider<void>((ref) {
  if (!ref.watch(btSupportedProvider)) return;
  if (kIsWeb || !localNotificationsSupported()) return;

  unawaited(requestLocalNotificationPermission());

  // Не watch всего хаба: его notifyListeners иначе пересоздаёт провайдер
  // и снова показывает тот же ход.
  final ready = ref.watch(btHubProvider.select((h) => h.ready));
  if (!ready) return;
  final hub = ref.read(btHubProvider);

  final sessions = <Listenable>[];
  late final void Function() scan;

  void detach() {
    for (final session in sessions) {
      session.removeListener(scan);
    }
    sessions.clear();
  }

  scan = () {
    if (ref.read(authStateProvider).valueOrNull == null) return;
    if (!hub.inTable) {
      btGameTurnNotifyMemory.clear();
      return;
    }
    final snap = currentBtTableTurn(
      meId: ref.read(authStateProvider).valueOrNull?.id,
    );
    if (snap == null || snap.isOver) {
      btGameTurnNotifyMemory.note(isMyTurn: false, gameId: snap?.gameId);
      return;
    }
    final became = btGameTurnNotifyMemory.note(
      isMyTurn: snap.isMyTurn,
      gameId: snap.gameId,
    );

    // Онлайн-мост уже шлёт game_turn, если пуш игр включён.
    if (ref.read(webPushEnabledProvider) &&
        ref.read(webPushCategoriesProvider).games) {
      return;
    }

    final path = ref.read(currentRoutePathProvider);
    final life = WidgetsBinding.instance.lifecycleState;
    final background = life != null && life != AppLifecycleState.resumed;
    if (!shouldShowBtGameTurnNotification(
      becameMyTurn: became,
      watchingBoard: GameAwaySfx.isWatchingBoard(path, snap.gameId),
      background: background,
    )) {
      return;
    }

    final l10n = LocaleService.l10n;
    final tag = 'game_turn_${snap.gameId}';
    final url = '/games/${snap.gameType}/offline';
    if (pathsMatch(path, url) && !background) return;
    unawaited(
      showLocalNotification(
        title: l10n.gamesMyTurn,
        body: l10n.settingsPushGames,
        tag: tag,
        id: notificationIdForTag(tag),
        payload: encodeNotificationPayload(url: url, tag: tag),
      ),
    );
  };

  void attachCurrent() {
    detach();
    void listen(Listenable? session) {
      if (session == null) return;
      session.addListener(scan);
      sessions.add(session);
    }

    listen(OfflineCheckersRegistry.instance.current);
    listen(OfflineChessRegistry.instance.current);
    listen(OfflineNardyRegistry.instance.current);
    listen(OfflineBattleshipRegistry.instance.current);
    listen(OfflineDurakRegistry.instance.current);
    listen(OfflineUnoRegistry.instance.current);
    listen(OfflineDominoRegistry.instance.current);
    listen(OfflinePokerRegistry.instance.current);
    listen(OfflineTttRegistry.instance.current);
  }

  void onHub() {
    attachCurrent();
    scan();
  }

  hub.addListener(onHub);
  attachCurrent();
  scan();
  ref.onDispose(() {
    hub.removeListener(onHub);
    detach();
  });
});
