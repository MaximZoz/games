import 'package:multigames_client/games/nardy/nardy_repository.dart';

/// Вид партии в том же JSON, что отдаёт сервер: хост по Bluetooth шлёт его
/// гостю, а тот разбирает обычным [NardyGameView.fromJson].
extension NardyPlayerViewJson on NardyPlayerView {
  Map<String, dynamic> toJson() => {
        'user_id': userId,
        'seat': seat,
        'display_name': displayName,
        'off': off,
        'bar': bar,
        'pips': pips,
        'is_bot': isBot,
        'avatar_kind': avatarKind,
        if (avatarValue != null) 'avatar_value': avatarValue,
        if (frameCode != null) 'frame_code': frameCode,
        if (frameColor != null) 'frame_color': frameColor,
      };
}

extension NardyGameViewJson on NardyGameView {
  Map<String, dynamic> toJson() => {
        'id': id,
        'lobby_id': lobbyId,
        'game_mode': gameMode,
        'board': board,
        'bar': bar,
        'off': off,
        'dice': dice,
        'rolled': rolled,
        'turn': turn,
        'turn_no': turnNo,
        'seq': seq,
        'head_moved': headMoved,
        'players': [for (final player in players) player.toJson()],
        'player_ids': playerIds,
        'legal_moves': [
          for (final move in legalMoves) {'from': move.from, 'die': move.die},
        ],
        'my_index': myIndex,
        'is_my_turn': isMyTurn,
        'needs_roll': needsRoll,
        'can_undo': canUndo,
        'turn_complete': turnComplete,
        'current_turn': [
          for (final move in currentTurn)
            {
              'from': move.from,
              'to': move.to,
              'die': move.die,
              'bore_off': move.boreOff,
            },
        ],
        'last_turn': [
          for (final move in lastTurn)
            {
              'from_point': move.fromPoint,
              'to_point': move.toPoint,
              'from_bar': move.fromBar,
              'bore_off': move.boreOff,
              'hit': move.hit,
            },
        ],
        'last_turn_seat': lastTurnSeat,
        'turn_time_sec': turnTimeSec,
        'turn_deadline': turnDeadline,
        'stake_bronze': stakeBronze,
        'is_over': isOver,
        'winner_index': winnerIndex,
        'winner_user_id': winnerUserId,
        'win_kind': winKind,
        'is_forfeit': isForfeit,
        'is_timeout': isTimeout,
      };
}
