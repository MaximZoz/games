import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multigames_client/games/battleship/battleship_offline_session.dart';
import 'package:multigames_client/games/checkers/checkers_offline_session.dart';
import 'package:multigames_client/games/chess/chess_offline_session.dart';
import 'package:multigames_client/games/domino/domino_offline_session.dart';
import 'package:multigames_client/games/durak/durak_offline_session.dart';
import 'package:multigames_client/games/framework/game_registry.dart';
import 'package:multigames_client/games/nardy/nardy_offline_session.dart';
import 'package:multigames_client/games/offline_ttt_session.dart';
import 'package:multigames_client/games/poker/poker_offline_session.dart';
import 'package:multigames_client/games/uno/uno_offline_session.dart';

/// Последний путь живой партии (онлайн `/game/:id` или `/offline`).
///
/// Нужен, чтобы тап по «Игры» с другой вкладки вернул к столу, а не в каталог.
final lastGamesSessionPathProvider = StateProvider<String?>((ref) => null);

void rememberGamesSessionPath(WidgetRef ref, String path) {
  final next = nextRememberedGamesSessionPath(
    path,
    ref.read(lastGamesSessionPathProvider),
  );
  if (next != ref.read(lastGamesSessionPathProvider)) {
    ref.read(lastGamesSessionPathProvider.notifier).state = next;
  }
}

/// Вызывается при выходе из партии: Bluetooth-хаб удаляет групповой чат.
void Function()? onLeaveGamesSession;

/// Крестик / сдача — забыть стол и снести локальных ботов.
///
/// Каталог `/games` сам по себе этого не делает: при смене вкладки путь
/// на миг становится `/games`, и иначе партия пропадала.
void leaveGamesSession(WidgetRef ref) {
  if (ref.read(lastGamesSessionPathProvider) != null) {
    ref.read(lastGamesSessionPathProvider.notifier).state = null;
  }
  disposeAllOfflineGameSessions();
  onLeaveGamesSession?.call();
}

String? nextRememberedGamesSessionPath(String path, String? previous) {
  if (gameRegistry.isActiveGamePath(path)) return path;
  final clean = path.split('?').first;
  if (clean.startsWith('/games/') && clean.endsWith('/bluetooth')) return path;
  if (clean == '/games' || clean.startsWith('/chats')) return previous;
  return previous;
}

/// Живая Bluetooth-партия: ход для звука и локального уведомления.
class BtTableTurnSnapshot {
  const BtTableTurnSnapshot({
    required this.gameId,
    required this.gameType,
    required this.isMyTurn,
    required this.isOver,
  });

  final String gameId;
  final String gameType;
  final bool isMyTurn;
  final bool isOver;
}

bool offlineSessionAlive(String gameId) {
  final id = gameId.trim();
  if (id.isEmpty) return false;
  return OfflineCheckersRegistry.instance.get(id) != null ||
      OfflineChessRegistry.instance.get(id) != null ||
      OfflineNardyRegistry.instance.get(id) != null ||
      OfflineBattleshipRegistry.instance.get(id) != null ||
      OfflineDurakRegistry.instance.get(id) != null ||
      OfflineUnoRegistry.instance.get(id) != null ||
      OfflineDominoRegistry.instance.get(id) != null ||
      OfflinePokerRegistry.instance.get(id) != null ||
      OfflineTttRegistry.instance.get(id) != null;
}

BtTableTurnSnapshot? currentBtTableTurn({String? meId}) {
  final checkers = OfflineCheckersRegistry.instance.current;
  if (checkers != null && checkers.isBtTable) {
    return BtTableTurnSnapshot(
      gameId: checkers.gameId,
      gameType: 'checkers',
      isMyTurn: checkers.view.isMyTurn && !checkers.view.isOver,
      isOver: checkers.view.isOver,
    );
  }
  final chess = OfflineChessRegistry.instance.current;
  if (chess != null && chess.isBtTable) {
    return BtTableTurnSnapshot(
      gameId: chess.gameId,
      gameType: 'chess',
      isMyTurn: chess.view.isMyTurn && !chess.view.isOver,
      isOver: chess.view.isOver,
    );
  }
  final nardy = OfflineNardyRegistry.instance.current;
  if (nardy != null && nardy.isBtTable) {
    return BtTableTurnSnapshot(
      gameId: nardy.gameId,
      gameType: 'nardy',
      isMyTurn: nardy.view.isMyTurn && !nardy.view.isOver,
      isOver: nardy.view.isOver,
    );
  }
  final battleship = OfflineBattleshipRegistry.instance.current;
  if (battleship != null && battleship.isBtTable) {
    return BtTableTurnSnapshot(
      gameId: battleship.gameId,
      gameType: 'battleship',
      isMyTurn: battleship.view.isMyTurn && !battleship.view.isOver,
      isOver: battleship.view.isOver,
    );
  }
  final durak = OfflineDurakRegistry.instance.current;
  if (durak != null && durak.isBtTable) {
    return BtTableTurnSnapshot(
      gameId: durak.gameId,
      gameType: 'durak',
      isMyTurn: durak.view.isMyTurn && !durak.view.isOver,
      isOver: durak.view.isOver,
    );
  }
  final uno = OfflineUnoRegistry.instance.current;
  if (uno != null && uno.isBtTable) {
    return BtTableTurnSnapshot(
      gameId: uno.gameId,
      gameType: 'uno',
      isMyTurn: uno.view.isMyTurn && !uno.view.isOver,
      isOver: uno.view.isOver,
    );
  }
  final domino = OfflineDominoRegistry.instance.current;
  if (domino != null && domino.isBtTable) {
    return BtTableTurnSnapshot(
      gameId: domino.gameId,
      gameType: 'domino',
      isMyTurn: domino.view.isMyTurn && !domino.view.isOver,
      isOver: domino.view.isOver,
    );
  }
  final poker = OfflinePokerRegistry.instance.current;
  if (poker != null && poker.isBtTable) {
    return BtTableTurnSnapshot(
      gameId: poker.gameId,
      gameType: 'poker',
      isMyTurn: poker.view.isMyTurn && !poker.view.isOver,
      isOver: poker.view.isOver,
    );
  }
  final ttt = OfflineTttRegistry.instance.current;
  if (ttt != null && ttt.isBtTable) {
    final view = ttt.view;
    final mark = view.markForUser(meId ?? ttt.humanUserId);
    final myTurn = view.status == 'active' &&
        mark != null &&
        view.turn == mark &&
        !view.isEliminated(mark);
    return BtTableTurnSnapshot(
      gameId: ttt.gameId,
      gameType: 'tictactoe',
      isMyTurn: myTurn,
      isOver: view.status != 'active',
    );
  }
  return null;
}

/// Снести локальные бот-партии — каталог «Играть» начинает новую.
void disposeAllOfflineGameSessions() {
  OfflineDurakRegistry.instance.disposeAll();
  OfflineBattleshipRegistry.instance.disposeAll();
  OfflineUnoRegistry.instance.disposeAll();
  OfflineDominoRegistry.instance.disposeAll();
  OfflinePokerRegistry.instance.disposeAll();
  OfflineTttRegistry.instance.disposeAll();
  OfflineNardyRegistry.instance.disposeAll();
  OfflineCheckersRegistry.instance.disposeAll();
  OfflineChessRegistry.instance.disposeAll();
}
