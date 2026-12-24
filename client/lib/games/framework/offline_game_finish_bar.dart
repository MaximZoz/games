import 'package:flutter/material.dart';
import 'package:multigames_client/bluetooth/bt_table.dart';
import 'package:multigames_client/games/games_provider.dart';
import 'package:multigames_client/ui/widgets/game_screen_widgets.dart';

/// Итог офлайн- и Bluetooth-партии: те же кнопки, что онлайн.
class OfflineGameFinishBar extends StatelessWidget {
  const OfflineGameFinishBar({
    super.key,
    required this.session,
    required this.gameType,
    required this.onBotNewGame,
    required this.onOtherOpponent,
    this.compact = true,
  });

  final Listenable session;
  final String gameType;
  final VoidCallback onBotNewGame;
  final VoidCallback onOtherOpponent;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final table = session as BtTableMixin;
    return ListenableBuilder(
      listenable: session,
      builder: (context, _) => _build(context, table),
    );
  }

  Widget _build(BuildContext context, BtTableMixin session) {
    if (!session.isBtTable) {
      return GameRematchSection(
        rematchLobbyId: null,
        rematchDeclined: false,
        iDeclinedRematch: false,
        isRematching: false,
        isAcceptingRematch: false,
        isFindingGame: false,
        peerIds: const [],
        invites: const [],
        onRematch: onBotNewGame,
        onAccept: (_) {},
        onDecline: (_) {},
        onCancelWait: null,
        onFindGame: onOtherOpponent,
        compact: compact,
      );
    }

    final peerIds = [
      for (var i = 0; i < session.btSeats.length; i++)
        if (i != session.btMySeat) session.btSeats[i].publicId,
    ];
    final offerSeat = session.btRematchOfferSeat;
    final invites = <GameInvite>[
      if (session.btRematchIncoming &&
          offerSeat >= 0 &&
          offerSeat < session.btSeats.length)
        GameInvite(
          lobbyId: 'bt-rematch',
          creatorId: session.btSeats[offerSeat].publicId,
          creatorName: session.btSeats[offerSeat].name,
          gameType: gameType,
          stakeBronze: 0,
        ),
    ];
    return GameRematchSection(
      rematchLobbyId: session.btRematchWaiting ? 'bt-rematch-wait' : null,
      rematchDeclined: session.btRematchDeclined && !session.btRematchDeclinedByMe,
      iDeclinedRematch: session.btRematchDeclinedByMe,
      isRematching: false,
      isAcceptingRematch: false,
      isFindingGame: false,
      peerIds: peerIds,
      invites: invites,
      onRematch: () => session.btOfferRematch(),
      onAccept: (_) => session.btAcceptRematch(
        restartNow: () async => onBotNewGame(),
      ),
      onDecline: (_) => session.btDeclineRematch(),
      onCancelWait: () => session.btCancelRematch(),
      onFindGame: onOtherOpponent,
      compact: compact,
      table: RematchTable(gameType: gameType, stakeBronze: 0),
    );
  }
}
