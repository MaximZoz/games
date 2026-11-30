import 'package:multigames_client/games/chess/chess_repository.dart';

/// Вид партии в том же JSON, что отдаёт сервер: хост по Bluetooth шлёт его
/// гостю, а тот разбирает обычным [ChessGameView.fromJson].
extension ChessPlayerViewJson on ChessPlayerView {
  Map<String, dynamic> toJson() => {
        'user_id': userId,
        'seat': seat,
        'display_name': displayName,
        'is_bot': isBot,
        'avatar_kind': avatarKind,
        if (avatarValue != null) 'avatar_value': avatarValue,
        if (frameCode != null) 'frame_code': frameCode,
        if (frameColor != null) 'frame_color': frameColor,
      };
}

extension ChessGameViewJson on ChessGameView {
  Map<String, dynamic> toJson() => {
        'id': id,
        'lobby_id': lobbyId,
        'game_mode': gameMode,
        'board': board,
        'turn': turn,
        'seq': seq,
        'in_check': inCheck,
        'last_from_r': lastFromR,
        'last_from_c': lastFromC,
        'last_to_r': lastToR,
        'last_to_c': lastToC,
        'players': [for (final player in players) player.toJson()],
        'player_ids': playerIds,
        'legal_moves': [for (final move in legalMoves) move.toJson()],
        'my_index': myIndex,
        'is_my_turn': isMyTurn,
        'turn_time_sec': turnTimeSec,
        'turn_deadline': turnDeadline,
        'stake_bronze': stakeBronze,
        'is_over': isOver,
        'winner_index': winnerIndex,
        'winner_user_id': winnerUserId,
        'is_draw': isDraw,
        'draw_reason': drawReason,
        'is_forfeit': isForfeit,
        'is_timeout': isTimeout,
        if (drawOfferBy != null) 'draw_offer_by': drawOfferBy,
        'has_clock': hasClock,
        'clock_ms_0': clockMs0,
        'clock_ms_1': clockMs1,
        'clock_inc_ms': clockIncMs,
        'clock_running': clockRunning,
      };
}
