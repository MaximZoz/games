import 'package:multigames_client/games/uno/uno_repository.dart';

/// Вид партии в том же JSON, что отдаёт сервер: хост по Bluetooth шлёт его
/// гостю, а тот разбирает обычным [UnoGameView.fromJson].
extension UnoPlayerViewJson on UnoPlayerView {
  Map<String, dynamic> toJson() => {
        'user_id': id,
        'seat': seat,
        'hand': [for (final card in hand) card.toJson()],
        'hand_count': handCount,
        'score': score,
        'said_uno': saidUno,
        'forfeited': forfeited,
        if (displayName != null) 'display_name': displayName,
        'avatar_kind': avatarKind,
        if (avatarValue != null) 'avatar_value': avatarValue,
        if (frameCode != null) 'frame_code': frameCode,
        if (frameColor != null) 'frame_color': frameColor,
      };
}

extension UnoGameViewJson on UnoGameView {
  Map<String, dynamic> toJson() => {
        'id': id,
        'lobby_id': lobbyId,
        if (chatId != null) 'chat_id': chatId,
        'players': [for (final player in players) player.toJson()],
        if (topDiscard != null) 'top_discard': topDiscard!.toJson(),
        'draw_count': drawCount,
        'current_color': currentColor.wireName,
        'direction': direction,
        'current_index': currentIndex,
        'current_user_id': currentUserId,
        'my_index': myIndex,
        'status': status,
        'pending_draw': pendingDraw,
        if (drawnCardId != null) 'drawn_card_id': drawnCardId,
        if (lastPlayedBy != null) 'last_played_by': lastPlayedBy,
        'round_number': roundNumber,
        'target_score': targetScore,
        'winner_user_ids': winnerUserIds,
        'eliminated_order': eliminatedOrder,
        'last_round_winner_user_id': lastRoundWinnerUserId,
        'last_round_points': lastRoundPoints,
        'last_round_number': lastRoundNumber,
        'can_challenge_uno': canChallengeUno,
        'can_call_uno': canCallUno,
        'uno_vulnerable_at_ms': unoVulnerableAtMs,
        'can_challenge_wd4': canChallengeWd4,
        'must_choose_color': mustChooseColor,
        'can_keep_or_play_drawn': canKeepOrPlayDrawn,
        'turn_time_sec': turnTimeSec,
        'turn_deadline': turnDeadline,
        'stake_bronze': stakeBronze,
        'is_forfeit': isForfeit,
        'is_timeout': isTimeout,
        'event_seq': eventSeq,
        'last_event_type': lastEventType,
        'last_event_actor': lastEventActor,
        'last_draw_user_id': lastDrawUserId,
        'last_draw_count': lastDrawCount,
        if (lastEventCard != null) 'last_event_card': lastEventCard!.toJson(),
        'last_played_cards': [
          for (final card in lastPlayedCards) card.toJson()
        ],
      };
}
