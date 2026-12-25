import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:multigames_client/auth/auth_repository.dart';
import 'package:multigames_client/core/api_client.dart';
import 'package:multigames_client/core/api_config.dart';
import 'package:multigames_client/core/locale_provider.dart';

class PetSnapshot {
  const PetSnapshot({
    required this.petClass,
    required this.appearance,
    required this.stage,
    required this.health,
    required this.hunger,
    required this.maxHealth,
    required this.gamesPlayed,
    required this.goldFed,
    required this.progress,
    required this.bonusPercent,
    required this.effectiveBonus,
    required this.gamesProgress,
    required this.goldProgress,
    this.lastWinBonusBronze = 0,
    this.lastWinAt,
    this.recentGames = const [],
  });

  final String petClass;
  final String appearance;
  final String stage;
  final int health;
  final int hunger;
  final int maxHealth;
  final int gamesPlayed;
  final int goldFed;
  final int progress;
  final int bonusPercent;
  final int effectiveBonus;
  final int gamesProgress;
  final int goldProgress;
  final int lastWinBonusBronze;
  final String? lastWinAt;
  final List<String> recentGames;

  factory PetSnapshot.starter() => const PetSnapshot(
        petClass: 'base',
        appearance: 'base',
        stage: 'chick',
        health: 75,
        hunger: 25,
        maxHealth: 100,
        gamesPlayed: 0,
        goldFed: 0,
        progress: 0,
        bonusPercent: 0,
        effectiveBonus: 0,
        gamesProgress: 0,
        goldProgress: 0,
      );

  factory PetSnapshot.fromJson(Map<String, dynamic> json) {
    final recent = json['recent_games'];
    return PetSnapshot(
      petClass: (json['class'] as String?)?.trim().isNotEmpty == true
          ? json['class'] as String
          : 'base',
      appearance: (json['appearance'] as String?)?.trim().isNotEmpty == true
          ? json['appearance'] as String
          : 'base',
      stage: (json['stage'] as String?)?.trim().isNotEmpty == true
          ? json['stage'] as String
          : 'chick',
      health: (json['health'] as num?)?.toInt() ?? 75,
      hunger: (json['hunger'] as num?)?.toInt() ?? 25,
      maxHealth: (json['max_health'] as num?)?.toInt() ?? 100,
      gamesPlayed: (json['games_played'] as num?)?.toInt() ?? 0,
      goldFed: (json['gold_fed'] as num?)?.toInt() ?? 0,
      progress: (json['progress'] as num?)?.toInt() ?? 0,
      bonusPercent: (json['bonus_percent'] as num?)?.toInt() ?? 0,
      effectiveBonus: (json['effective_bonus'] as num?)?.toInt() ?? 0,
      gamesProgress: (json['games_progress'] as num?)?.toInt() ?? 0,
      goldProgress: (json['gold_progress'] as num?)?.toInt() ?? 0,
      lastWinBonusBronze: (json['last_win_bonus_bronze'] as num?)?.toInt() ?? 0,
      lastWinAt: json['last_win_at'] as String?,
      recentGames: recent is List
          ? recent.map((e) => e.toString()).toList()
          : const [],
    );
  }

  Map<String, dynamic> toJson() => {
        'class': petClass,
        'appearance': appearance,
        'stage': stage,
        'health': health,
        'hunger': hunger,
        'max_health': maxHealth,
        'games_played': gamesPlayed,
        'gold_fed': goldFed,
        'progress': progress,
        'bonus_percent': bonusPercent,
        'effective_bonus': effectiveBonus,
        'games_progress': gamesProgress,
        'gold_progress': goldProgress,
        'last_win_bonus_bronze': lastWinBonusBronze,
        'last_win_at': lastWinAt,
        'recent_games': recentGames,
      };

  bool get lastWinIsFresh {
    final raw = lastWinAt;
    if (raw == null || raw.isEmpty || lastWinBonusBronze <= 0) return false;
    final at = DateTime.tryParse(raw);
    if (at == null) return false;
    return DateTime.now().toUtc().difference(at.toUtc()) <
        const Duration(minutes: 10);
  }
}

class PetPublicSnapshot {
  const PetPublicSnapshot({
    required this.petClass,
    required this.appearance,
    required this.stage,
    required this.health,
  });

  final String petClass;
  final String appearance;
  final String stage;
  final int health;

  factory PetPublicSnapshot.fromJson(Map<String, dynamic> json) {
    return PetPublicSnapshot(
      petClass: (json['class'] as String?) ?? 'base',
      appearance: (json['appearance'] as String?) ?? 'base',
      stage: (json['stage'] as String?) ?? 'chick',
      health: (json['health'] as num?)?.toInt() ?? 75,
    );
  }

  Map<String, dynamic> toJson() => {
        'class': petClass,
        'appearance': appearance,
        'stage': stage,
        'health': health,
      };

  factory PetPublicSnapshot.fromOwn(PetSnapshot pet) => PetPublicSnapshot(
        petClass: pet.petClass,
        appearance: pet.appearance,
        stage: pet.stage,
        health: pet.health,
      );
}

class PetFindResult {
  const PetFindResult({
    required this.found,
    this.coin,
    this.amountBronze = 0,
    this.balanceBronze = 0,
  });

  final bool found;
  final String? coin;
  final int amountBronze;
  final int balanceBronze;

  factory PetFindResult.fromJson(Map<String, dynamic> json) {
    return PetFindResult(
      found: json['found'] == true,
      coin: json['coin'] as String?,
      amountBronze: (json['amount_bronze'] as num?)?.toInt() ?? 0,
      balanceBronze: (json['balance_bronze'] as num?)?.toInt() ?? 0,
    );
  }
}

class PetsRepository {
  PetsRepository(this._auth);

  final AuthRepository _auth;

  Never _throw(http.Response response) {
    final l10n = LocaleService.l10n;
    if (response.statusCode == 401) {
      throw AuthException(401, l10n.sessionExpired);
    }
    var message = response.body.trim();
    try {
      final body = jsonDecode(response.body);
      if (body is Map) {
        message =
            (body['message'] ?? body['error'] ?? message).toString().trim();
      }
    } catch (_) {}
    if (response.statusCode == 402) {
      throw AuthException(402, l10n.commonInsufficientCoins);
    }
    throw AuthException(
      response.statusCode,
      message.isEmpty ? l10n.commonGenericError : message,
    );
  }

  Future<PetSnapshot> fetchMine() async {
    final response = await _auth.sendAuthorized(
      (token) => ApiClient.get(
        Uri.parse('$apiBaseUrl/api/pets/me'),
        headers: {'Authorization': 'Bearer $token'},
        operation: 'PetsRepository.fetchMine',
      ),
    );
    if (response.statusCode != 200) _throw(response);
    return PetSnapshot.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<PetPublicSnapshot> fetchPublic(String userId) async {
    final response = await _auth.sendAuthorized(
      (token) => ApiClient.get(
        Uri.parse('$apiBaseUrl/api/pets/user/$userId'),
        headers: {'Authorization': 'Bearer $token'},
        operation: 'PetsRepository.fetchPublic',
      ),
    );
    if (response.statusCode != 200) _throw(response);
    return PetPublicSnapshot.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<PetSnapshot> feed(String food) async {
    final response = await _auth.sendAuthorized(
      (token) => ApiClient.post(
        Uri.parse('$apiBaseUrl/api/pets/feed'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'food': food}),
        operation: 'PetsRepository.feed',
      ),
    );
    if (response.statusCode != 200) _throw(response);
    return PetSnapshot.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<PetFindResult> findTick({String? gameId}) async {
    final response = await _auth.sendAuthorized(
      (token) => ApiClient.post(
        Uri.parse('$apiBaseUrl/api/pets/find-tick'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          if (gameId != null && gameId.isNotEmpty) 'game_id': gameId,
        }),
        operation: 'PetsRepository.findTick',
      ),
    );
    if (response.statusCode != 200) {
      return const PetFindResult(found: false);
    }
    return PetFindResult.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }
}
