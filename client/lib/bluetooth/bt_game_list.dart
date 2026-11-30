import 'package:multigames_client/bluetooth/bt_games.dart';
import 'package:multigames_client/games/battleship/battleship_offline_session.dart';
import 'package:multigames_client/games/checkers/checkers_offline_session.dart';
import 'package:multigames_client/games/chess/chess_offline_session.dart';
import 'package:multigames_client/games/domino/domino_offline_session.dart';
import 'package:multigames_client/games/durak/durak_offline_session.dart';
import 'package:multigames_client/games/nardy/nardy_offline_session.dart';
import 'package:multigames_client/games/offline_ttt_session.dart';
import 'package:multigames_client/games/poker/poker_offline_session.dart';
import 'package:multigames_client/games/uno/uno_offline_session.dart';

/// Игры, в которые можно играть по Bluetooth. Игра добавляет сюда адаптер
/// — и на её карточке в офлайне появляется вторая кнопка.
final List<BtGameAdapter> btGameAdapters = [
  checkersBtAdapter,
  chessBtAdapter,
  nardyBtAdapter,
  tictactoeBtAdapter,
  battleshipBtAdapter,
  dominoBtAdapter,
  unoBtAdapter,
  durakBtAdapter,
  pokerBtAdapter,
];

BtGameAdapter? btGameAdapter(String game) {
  for (final adapter in btGameAdapters) {
    if (adapter.game == game) return adapter;
  }
  return null;
}
