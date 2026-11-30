import 'package:multigames_client/games/domino/domino_repository.dart';

/// Вид партии в том же JSON, что отдаёт сервер: хост по Bluetooth шлёт его
/// гостю, а тот разбирает обычным [DominoGameView.fromJson].
extension DominoPlayerViewJson on DominoPlayerView {
  Map<String, dynamic> toJson() => {
        'user_id': id,
        'seat': seat,
        'hand': hand,
        'hand_count': handCount,
        'score': score,
        'forfeited': forfeited,
        'round_pips': roundPips,
        'round_delta': roundDelta,
        if (displayName != null) 'display_name': displayName,
        'avatar_kind': avatarKind,
        if (avatarValue != null) 'avatar_value': avatarValue,
        if (frameCode != null) 'frame_code': frameCode,
        if (frameColor != null) 'frame_color': frameColor,
      };
}

extension DominoGameViewJson on DominoGameView {
  Map<String, dynamic> toJson() => {
        'id': id,
        'lobby_id': lobbyId,
        if (chatId != null) 'chat_id': chatId,
        'players': [for (final player in players) player.toJson()],
        'chain': [for (final tile in chain) tile.toJson()],
        'left_end': leftEnd,
        'right_end': rightEnd,
        'boneyard_count': boneyardCount,
        'turn': turn,
        'forced_tile': forcedTile,
        'round': round,
        'status': status,
        'starter': starter,
        'round_kind': roundKind,
        'out_seat': outSeat,
        'goat_seat': goatSeat,
        'winner_user_ids': winnerUserIds,
        'legal': [for (final move in legal) move.toJson()],
        'target_score': targetScore,
        'mode': mode,
        'last_action': lastAction,
        'last_tile': lastTile,
        'last_tile2': lastTile2,
        'can_pair': canPair,
        'last_end': lastEnd,
        'last_actor': lastActor,
        'event_seq': eventSeq,
        'my_index': myIndex,
        'turn_time_sec': turnTimeSec,
        'turn_deadline': turnDeadline,
        'stake_bronze': stakeBronze,
        'is_forfeit': isForfeit,
        'is_timeout': isTimeout,
        'is_my_turn': isMyTurnFlag,
      };
}
