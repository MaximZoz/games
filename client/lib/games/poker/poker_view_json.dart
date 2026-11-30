import 'package:multigames_client/games/poker/poker_repository.dart';

/// Вид стола в том же JSON, что отдаёт сервер: хост по Bluetooth шлёт его
/// гостю, а тот разбирает обычным [PokerGameView.fromJson].
extension PokerPlayerViewJson on PokerPlayerView {
  Map<String, dynamic> toJson() => {
        'id': id,
        if (displayName != null) 'display_name': displayName,
        'avatar_kind': avatarKind,
        if (avatarValue != null) 'avatar_value': avatarValue,
        if (frameCode != null) 'frame_code': frameCode,
        if (frameColor != null) 'frame_color': frameColor,
        if (age != null) 'age': age,
        if (gender != null) 'gender': gender,
        if (about != null) 'about': about,
        'seat': seat,
        'chips': chips,
        'bet': bet,
        'folded': folded,
        'all_in': allIn,
        'is_acting': isActing,
        'shown': shown,
        if (holeCards != null)
          'hole_cards': [for (final card in holeCards!) card.toJson()],
      };
}

extension PokerGameViewJson on PokerGameView {
  Map<String, dynamic> toJson() => {
        'id': id,
        'status': status,
        'street': street,
        'lobby_id': lobbyId,
        if (chatId != null) 'chat_id': chatId,
        'player_ids': playerIds,
        'players': [for (final player in players) player.toJson()],
        'community': [for (final card in community) card.toJson()],
        'pot': pot,
        'current_bet': currentBet,
        'min_raise': minRaise,
        'small_blind': smallBlind,
        'big_blind': bigBlind,
        'dealer_index': dealerIndex,
        'acting_index': actingIndex,
        'my_index': myIndex,
        'legal_actions': legalActions,
        'call_amount': callAmount,
        'min_raise_to': minRaiseTo,
        'max_raise_to': maxRaiseTo,
        'turn_time_sec': turnTimeSec,
        'turn_deadline': turnDeadline,
        'stake_bronze': stakeBronze,
        'winners': winners,
        'winner_ids': winnerIds,
        'is_over': isOver,
        'is_forfeit': isForfeit,
        'is_timeout': isTimeout,
        'hand_number': handNumber,
        'blind_level': blindLevel,
        'hands_per_level': handsPerLevel,
        'is_hand_over': isHandOver,
        'is_table_over': isTableOver,
        'can_show_cards': canShowCards,
        'my_place': myPlace,
        'i_am_eliminated': iAmEliminated,
        'eliminated_order': eliminatedOrder,
        if (myHandRank != null) 'my_hand_rank': myHandRank,
        'my_hand_cards': [for (final card in myHandCards) card.toJson()],
        'highlighted_cards': [
          for (final card in highlightedCards) card.toJson(),
        ],
        'winner_hands': [
          for (final hand in winnerHands)
            {
              'seat': hand.seat,
              if (hand.rank != null) 'rank': hand.rank,
              'cards': [for (final card in hand.cards) card.toJson()],
            },
        ],
      };
}
