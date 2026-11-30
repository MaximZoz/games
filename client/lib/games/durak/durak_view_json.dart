import 'package:multigames_client/games/durak/durak_repository.dart';

/// Вид партии в том же JSON, что отдаёт сервер: хост по Bluetooth шлёт его
/// гостю, а тот разбирает обычным [DurakGameView.fromJson].
extension DurakGameViewJson on DurakGameView {
  Map<String, dynamic> toJson() => {
        'id': id,
        'status': status,
        'lobby_id': lobbyId,
        if (chatId != null) 'chat_id': chatId,
        'mode': mode,
        'deck_size': deckSize,
        'player_ids': playerIds,
        'players': [
          for (final player in players)
            {
              'id': player.id,
              if (player.displayName != null)
                'display_name': player.displayName,
              'avatar_kind': player.avatarKind,
              if (player.avatarValue != null)
                'avatar_value': player.avatarValue,
              if (player.frameCode != null) 'frame_code': player.frameCode,
              if (player.frameColor != null) 'frame_color': player.frameColor,
            },
        ],
        'hands': [
          for (final hand in hands)
            {
              'count': hand.count,
              if (hand.cards != null)
                'cards': [for (final card in hand.cards!) card.toJson()],
            },
        ],
        'deck_count': deckCount,
        'trump': trumpSuit,
        'trump_card': trumpCard.toJson(),
        'table': [
          for (final pair in table)
            {
              'attack': pair.attack.toJson(),
              if (pair.defense != null) 'defense': pair.defense!.toJson(),
            },
        ],
        'bito_count': bitoCount,
        'attacker_index': attackerIndex,
        'defender_index': defenderIndex,
        'phase': phase,
        'my_index': myIndex,
        'legal_attack': [for (final card in legalAttack) card.toJson()],
        'legal_defend': [for (final card in legalDefend) card.toJson()],
        'legal_transfer': [for (final card in legalTransfer) card.toJson()],
        'can_throw_in': canThrowIn,
        'thrower_index': throwerIndex,
        'turn_actor_idx': turnActorIdx,
        'loser_index': loserIndex,
        'finished': finished,
        'eliminated': eliminated,
        'tied_leaders': tiedLeaders,
        'turn_time_sec': turnTimeSec,
        'turn_deadline': turnDeadline,
        'stake_bronze': stakeBronze,
        'draw': isDraw,
        'forfeit': isForfeit,
        'timeout': isTimeout,
        'draw_offer_by': drawOfferBy,
        'last_was_take': lastWasTake,
        'first_round': firstRound,
        if (leadTrump != null) 'lead_trump': leadTrump!.toJson(),
      };
}
