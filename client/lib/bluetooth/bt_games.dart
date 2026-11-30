import 'package:multigames_client/bluetooth/bt_table.dart';

/// Как игра садится за стол по Bluetooth.
class BtGameAdapter {
  const BtGameAdapter({
    required this.game,
    required this.create,
    this.minPlayers = 2,
    this.maxPlayers = _two,
    this.playersKey,
  });

  /// Id игры из реестра (`checkers`, `durak`…).
  final String game;

  /// Создаёт партию и кладёт её в реестр офлайн-партий игры: дальше её
  /// открывает обычный офлайн-экран.
  final BtTable Function(BtTableSetup setup) create;

  final int minPlayers;

  /// Сколько мест в лобби при таких настройках.
  final int Function(Map<String, String> settings) maxPlayers;

  /// Параметр адреса с числом игроков — у игр на 3+ человек.
  final String? playersKey;

  static int _two(Map<String, String> settings) => 2;

  /// Адрес офлайн-экрана с настройками партии.
  String route(Map<String, String> settings, {int? players}) {
    final query = Map<String, String>.of(settings);
    final key = playersKey;
    if (key != null && players != null) query[key] = '$players';
    return Uri(
      path: '/games/$game/offline',
      queryParameters: query.isEmpty ? null : query,
    ).toString();
  }
}
