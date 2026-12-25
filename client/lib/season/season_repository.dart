import 'dart:convert';

import 'package:multigames_client/auth/auth_repository.dart';
import 'package:multigames_client/core/api_client.dart';
import 'package:multigames_client/core/api_config.dart';
import 'package:multigames_client/core/locale_provider.dart';
import 'package:multigames_client/season/season_models.dart';

class SeasonException implements Exception {
  SeasonException(this.message);
  final String message;
  @override
  String toString() => message;
}

class SeasonRepository {
  SeasonRepository(this._auth);

  final AuthRepository _auth;

  Future<SeasonState> fetch() async {
    final cacheBuster = DateTime.now().millisecondsSinceEpoch;
    final response = await _auth.sendAuthorized(
      (token) => ApiClient.get(
        Uri.parse('$apiBaseUrl/api/season?_=$cacheBuster'),
        headers: {'Authorization': 'Bearer $token'},
        operation: 'SeasonRepository.fetch',
      ),
    );
    if (response.statusCode != 200) {
      throw SeasonException(_message(response.body));
    }
    final body = jsonDecode(response.body);
    if (body is! Map) {
      throw SeasonException(LocaleService.l10n.commonGenericError);
    }
    return SeasonState.fromJson(Map<String, dynamic>.from(body));
  }

  Future<int> claimMilestone({
    required int year,
    required int month,
    required int wins,
  }) async {
    final response = await _auth.sendAuthorized(
      (token) => ApiClient.post(
        Uri.parse('$apiBaseUrl/api/season/claim-milestone'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'year': year, 'month': month, 'wins': wins}),
        operation: 'SeasonRepository.claimMilestone',
      ),
    );
    if (response.statusCode != 200) {
      throw SeasonException(_message(response.body));
    }
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    return (body['balance_bronze'] as num?)?.toInt() ?? 0;
  }

  Future<void> claimReward({required int year, required int month}) async {
    final response = await _auth.sendAuthorized(
      (token) => ApiClient.post(
        Uri.parse('$apiBaseUrl/api/season/claim-reward'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'year': year, 'month': month}),
        operation: 'SeasonRepository.claimReward',
      ),
    );
    if (response.statusCode != 200) {
      throw SeasonException(_message(response.body));
    }
  }

  Future<int> buyReward({required int year, required int month}) async {
    final response = await _auth.sendAuthorized(
      (token) => ApiClient.post(
        Uri.parse('$apiBaseUrl/api/season/buy-reward'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'year': year, 'month': month}),
        operation: 'SeasonRepository.buyReward',
      ),
    );
    if (response.statusCode != 200) {
      throw SeasonException(_message(response.body));
    }
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    return (body['balance_bronze'] as num?)?.toInt() ?? 0;
  }

  String _message(String raw) {
    try {
      final map = jsonDecode(raw);
      if (map is Map) {
        final msg = (map['message'] ?? map['error'] ?? '').toString().trim();
        if (msg.isNotEmpty) return msg;
      }
    } catch (_) {}
    return LocaleService.l10n.commonGenericError;
  }
}
