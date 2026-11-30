import 'package:multigames_client/games/checkers/checkers_repository.dart';

/// Вид партии в том же JSON, что отдаёт сервер: хост по Bluetooth шлёт его
/// гостю, а тот разбирает обычным [CheckersGameView.fromJson].
extension CheckersPlayerViewJson on CheckersPlayerView {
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

extension CheckersGameViewJson on CheckersGameView {
  Map<String, dynamic> toJson() => {
        'id': id,
        'lobby_id': lobbyId,
        'game_mode': gameMode,
        'board': board,
        'turn': turn,
        'seq': seq,
        'must_continue': mustContinue,
        'cont_r': contR,
        'cont_c': contC,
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
      };
}
