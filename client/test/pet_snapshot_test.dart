import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/pets/pets_repository.dart';

void main() {
  test('стартовый питомец — бесплатный базовый птенец', () {
    final pet = PetSnapshot.starter();
    expect(pet.petClass, 'base');
    expect(pet.appearance, 'base');
    expect(pet.stage, 'chick');
    expect(pet.health, 75);
    expect(pet.bonusPercent, 0);
  });

  test('снимок питомца читает класс, стадию и бонус с сервера', () {
    final pet = PetSnapshot.fromJson({
      'class': 'smart',
      'appearance': 'smart',
      'stage': 'adult',
      'health': 82,
      'hunger': 18,
      'max_health': 100,
      'games_played': 40,
      'gold_fed': 1,
      'progress': 50,
      'bonus_percent': 50,
      'effective_bonus': 50,
      'games_progress': 40,
      'gold_progress': 10,
      'last_win_bonus_bronze': 12,
      'last_win_at': DateTime.now().toUtc().toIso8601String(),
    });
    expect(pet.petClass, 'smart');
    expect(pet.stage, 'adult');
    expect(pet.effectiveBonus, 50);
    expect(pet.lastWinIsFresh, isTrue);
  });
}
