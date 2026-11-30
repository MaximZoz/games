import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:multigames_client/auth/auth_repository.dart';
import 'package:multigames_client/core/api_client.dart';
import 'package:multigames_client/core/api_config.dart';
import 'package:multigames_client/core/locale_provider.dart';
import 'package:multigames_client/game_engine/game_engine.dart';
import 'package:multigames_client/games/checkers/checkers_engine.dart';
import 'package:multigames_client/games/domino/domino_mode.dart';
import 'package:multigames_client/games/game_rules_template.dart';
import 'package:multigames_client/games/chess/chess_rules.dart';
import 'package:multigames_client/games/offline_ttt_session.dart';
import 'package:multigames_client/l10n/app_localizations.dart';
import 'package:multigames_client/l10n/display_names.dart';
import 'package:multigames_client/ui/app_theme.dart';
import 'package:multigames_client/ui/widgets/coin_icon.dart';

class GamesException implements Exception {
  GamesException(this.statusCode, this.message, {this.errorKey = ''});
  final int statusCode;
  final String message;

  /// Канонический ключ с сервера (`error` в JSON), без локали.
  final String errorKey;

  @override
  String toString() => 'GamesException($statusCode): $message';
}

/// Допустимые значения времени на ход (сек): 0=∞, 20, 60=1м, 600=10м
const List<int> turnTimeOptions = [20, 60, 600, 0];

/// Размеры сетки теперь выводятся из режима; список оставлен для API-совместимости.
const List<int> gridSizeOptions = [3, 8, 9, 10, 15];

const List<String> variantOptions = allGameVariants;

String variantLabel(String variant) {
  final l10n = LocaleService.l10n;
  switch (parseVariant(variant)) {
    case variantGomoku:
      return l10n.gamesVariantGomoku;
    case variantUltimate:
      return l10n.gamesVariantUltimate;
    case variantMulti3:
      return l10n.gamesVariantMulti3;
    case variantMulti4:
      return l10n.gamesVariantMulti4;
    case variantClassic:
    default:
      return l10n.gamesVariantClassic;
  }
}

String variantShortLabel(String variant) => variantLabel(variant);

int gridSizeForVariant(String variant) => configForVariant(variant).gridSize;

int winLengthForVariant(String variant) => configForVariant(variant).winLength;

/// Базовые ставки в бронзе (без покупки в магазине).
const List<int> freeStakeOptions = [2, 10, 50];

/// Fallback, если capabilities ещё не загружены.
const List<int> stakeOptions = freeStakeOptions;

/// Сохранённая в БД конфигурация создания игры.
class UserGameSettings {
  const UserGameSettings({
    this.gameType = 'tictactoe',
    this.turnTimeSec = 0,
    this.variant = variantClassic,
    int? gridSize,
    this.swapRule = false,
    this.firstMoveRestriction = false,
    this.stakeBronze = 2,
    this.deckSize = 36,
    this.maxPlayers = 2,
    this.gameMode = 'podkidnoi',
  }) : gridSize = gridSize ??
            (variant == variantGomoku
                ? 15
                : variant == variantUltimate
                    ? 9
                    : variant == variantMulti3
                        ? 8
                        : variant == variantMulti4
                            ? 10
                            : 3);

  final String gameType;
  final int turnTimeSec;
  final String variant;
  final int gridSize;
  final bool swapRule;
  final bool firstMoveRestriction;
  final int stakeBronze;

  /// Дурак: размер колоды (24/36/52).
  final int deckSize;

  /// Дурак: число игроков (2–4).
  final int maxPlayers;

  /// Дурак: podkidnoi | perevodnoi.
  final String gameMode;

  static const defaults = UserGameSettings();

  static const durakDefaults = UserGameSettings(
    gameType: 'durak',
    turnTimeSec: 60,
    variant: 'podkidnoi',
    stakeBronze: 2,
    deckSize: 36,
    maxPlayers: 2,
    gameMode: 'podkidnoi',
  );

  static const pokerDefaults = UserGameSettings(
    gameType: 'poker',
    turnTimeSec: 60,
    variant: 'holdem',
    stakeBronze: 2,
    deckSize: 52,
    maxPlayers: 2,
    gameMode: 'holdem',
  );

  static const unoDefaults = UserGameSettings(
    gameType: 'uno',
    turnTimeSec: 60,
    variant: 'classic',
    stakeBronze: 2,
    deckSize: 108,
    maxPlayers: 2,
    gameMode: 'classic',
  );

  static const dominoDefaults = UserGameSettings(
    gameType: 'domino',
    turnTimeSec: 60,
    variant: 'kozel',
    stakeBronze: 2,
    deckSize: 28,
    maxPlayers: 2,
    gameMode: 'kozel',
  );

  static const nardyDefaults = UserGameSettings(
    gameType: 'nardy',
    turnTimeSec: 60,
    variant: 'short',
    stakeBronze: 2,
    maxPlayers: 2,
    gameMode: 'short',
  );

  static const checkersDefaults = UserGameSettings(
    gameType: 'checkers',
    turnTimeSec: 60,
    variant: 'russian',
    stakeBronze: 2,
    maxPlayers: 2,
    gameMode: 'russian',
  );

  static UserGameSettings defaultsFor(String gameType) {
    switch (gameType) {
      case 'durak':
        return durakDefaults;
      case 'poker':
        return pokerDefaults;
      case 'uno':
        return unoDefaults;
      case 'domino':
        return dominoDefaults;
      case 'nardy':
        return nardyDefaults;
      case 'checkers':
        return checkersDefaults;
      default:
        return defaults;
    }
  }

  UserGameSettings copyWith({
    String? gameType,
    int? turnTimeSec,
    String? variant,
    int? gridSize,
    bool? swapRule,
    bool? firstMoveRestriction,
    int? stakeBronze,
    int? deckSize,
    int? maxPlayers,
    String? gameMode,
  }) {
    final nextVariant = variant ?? this.variant;
    return UserGameSettings(
      gameType: gameType ?? this.gameType,
      turnTimeSec: turnTimeSec ?? this.turnTimeSec,
      variant: nextVariant,
      gridSize: gridSize ??
          (gameType == 'durak' || this.gameType == 'durak'
              ? 3
              : gridSizeForVariant(nextVariant)),
      swapRule: swapRule ?? this.swapRule,
      firstMoveRestriction: firstMoveRestriction ?? this.firstMoveRestriction,
      stakeBronze: stakeBronze ?? this.stakeBronze,
      deckSize: deckSize ?? this.deckSize,
      maxPlayers: maxPlayers ?? this.maxPlayers,
      gameMode: gameMode ?? this.gameMode,
    );
  }

  factory UserGameSettings.fromJson(Map<String, dynamic> json) {
    final gameType = json['game_type'] as String? ?? 'tictactoe';
    final turn = (json['turn_time_sec'] as num?)?.toInt() ?? 0;
    final grid = (json['grid_size'] as num?)?.toInt() ?? 3;
    final stake = (json['stake_bronze'] as num?)?.toInt() ?? 2;
    final deck = (json['deck_size'] as num?)?.toInt() ?? 36;
    final maxP = (json['max_players'] as num?)?.toInt() ?? 2;
    final modeRaw = json['game_mode']?.toString().trim();
    final gameMode =
        (modeRaw == null || modeRaw.isEmpty) ? 'podkidnoi' : modeRaw;
    if (gameType == 'durak') {
      return UserGameSettings(
        gameType: 'durak',
        turnTimeSec: turnTimeOptions.contains(turn) ? turn : 60,
        variant: gameMode,
        gridSize: 3,
        swapRule: false,
        firstMoveRestriction: false,
        stakeBronze: stake < 2 ? 2 : stake,
        deckSize: const {24, 36, 52}.contains(deck) ? deck : 36,
        maxPlayers: maxP.clamp(2, 4),
        gameMode: gameMode == 'perevodnoi' ? 'perevodnoi' : 'podkidnoi',
      );
    }
    if (gameType == 'poker') {
      return UserGameSettings(
        gameType: 'poker',
        turnTimeSec: turnTimeOptions.contains(turn) ? turn : 60,
        variant: 'holdem',
        gridSize: 3,
        swapRule: false,
        firstMoveRestriction: false,
        stakeBronze: stake < 2 ? 2 : stake,
        deckSize: 52,
        maxPlayers: maxP.clamp(1, 6),
        gameMode: 'holdem',
      );
    }
    if (gameType == 'uno') {
      return UserGameSettings(
        gameType: 'uno',
        turnTimeSec: turnTimeOptions.contains(turn) ? turn : 60,
        variant: 'classic',
        gridSize: 3,
        stakeBronze: stake < 2 ? 2 : stake,
        deckSize: 108,
        maxPlayers: maxP.clamp(2, 4),
        gameMode: 'classic',
      );
    }
    if (gameType == 'domino') {
      final rawMode = (modeRaw == null || modeRaw.isEmpty)
          ? json['variant']?.toString()
          : gameMode;
      final mode = dominoNormalizeMode(rawMode);
      return UserGameSettings(
        gameType: 'domino',
        turnTimeSec: turnTimeOptions.contains(turn) ? turn : 60,
        variant: mode,
        gridSize: 3,
        stakeBronze: stake < 2 ? 2 : stake,
        deckSize: 28,
        maxPlayers: maxP.clamp(1, 4),
        gameMode: mode,
      );
    }
    if (gameType == 'nardy') {
      final mode = gameMode == 'long' ? 'long' : 'short';
      return UserGameSettings(
        gameType: 'nardy',
        turnTimeSec: turnTimeOptions.contains(turn) ? turn : 60,
        variant: mode,
        gridSize: 3,
        stakeBronze: stake < 2 ? 2 : stake,
        maxPlayers: 2,
        gameMode: mode,
      );
    }
    if (gameType == 'chess') {
      final rawMode = (modeRaw == null || modeRaw.isEmpty)
          ? json['variant']?.toString()
          : gameMode;
      final mode = chessNormalizeMode(rawMode);
      return UserGameSettings(
        gameType: 'chess',
        turnTimeSec: chessNormalizeTurnTime(turn),
        variant: mode,
        gridSize: 8,
        stakeBronze: stake < 2 ? 2 : stake,
        maxPlayers: 2,
        gameMode: mode,
      );
    }
    if (gameType == 'checkers') {
      final rawMode = (modeRaw == null || modeRaw.isEmpty)
          ? json['variant']?.toString()
          : gameMode;
      final mode = CheckersEngine.normalizeMode(rawMode);
      return UserGameSettings(
        gameType: 'checkers',
        turnTimeSec: turnTimeOptions.contains(turn) ? turn : 60,
        variant: mode,
        gridSize: 8,
        stakeBronze: stake < 2 ? 2 : stake,
        maxPlayers: 2,
        gameMode: mode,
      );
    }
    final rawVariant = json['variant'] as String?;
    final variant = rawVariant == null || rawVariant.isEmpty
        ? variantFromLegacyGrid(grid)
        : parseVariant(rawVariant);
    return UserGameSettings(
      gameType: gameType,
      turnTimeSec: turnTimeOptions.contains(turn) ? turn : 0,
      variant: variant,
      swapRule: json['swap_rule'] == true,
      firstMoveRestriction: json['first_move_restriction'] == true,
      stakeBronze: stake < 2 ? 2 : stake,
    );
  }

  Map<String, dynamic> toJson() {
    final out = <String, dynamic>{
      'game_type': gameType,
      'turn_time_sec': turnTimeSec,
      'stake_bronze': stakeBronze,
      'swap_rule': false,
      'first_move_restriction': false,
    };
    if (gameType == 'durak') {
      out['variant'] = gameMode;
      out['grid_size'] = 3;
      out['deck_size'] = deckSize;
      out['max_players'] = maxPlayers;
      out['game_mode'] = gameMode;
    } else if (gameType == 'poker') {
      out['variant'] = 'holdem';
      out['grid_size'] = 3;
      out['max_players'] = maxPlayers;
      out['game_mode'] = 'holdem';
    } else if (gameType == 'uno') {
      out['variant'] = 'classic';
      out['grid_size'] = 3;
      out['deck_size'] = 108;
      out['max_players'] = maxPlayers;
      out['game_mode'] = 'classic';
    } else if (gameType == 'domino') {
      final mode = dominoNormalizeMode(gameMode);
      out['variant'] = mode;
      out['grid_size'] = 3;
      out['deck_size'] = 28;
      out['max_players'] = maxPlayers;
      out['game_mode'] = mode;
    } else if (gameType == 'nardy' ||
        gameType == 'checkers' ||
        gameType == 'chess') {
      out['variant'] = gameMode;
      out['grid_size'] =
          (gameType == 'checkers' || gameType == 'chess') ? 8 : 3;
      out['max_players'] = 2;
      out['game_mode'] = gameMode;
    } else if (gameType == 'checkers') {
      out['variant'] = gameMode;
      out['grid_size'] = 3;
      out['max_players'] = 2;
      out['game_mode'] = gameMode;
    } else {
      out['variant'] = parseVariant(variant);
      out['grid_size'] = gridSize;
    }
    return out;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserGameSettings &&
          gameType == other.gameType &&
          turnTimeSec == other.turnTimeSec &&
          variant == other.variant &&
          gridSize == other.gridSize &&
          swapRule == other.swapRule &&
          firstMoveRestriction == other.firstMoveRestriction &&
          stakeBronze == other.stakeBronze &&
          deckSize == other.deckSize &&
          maxPlayers == other.maxPlayers &&
          gameMode == other.gameMode;

  @override
  int get hashCode => Object.hash(
        gameType,
        turnTimeSec,
        variant,
        gridSize,
        swapRule,
        firstMoveRestriction,
        stakeBronze,
        deckSize,
        maxPlayers,
        gameMode,
      );
}

/// Подпись ставки в единицах старшего номинала.
String formatStakeAmount(int stakeBronze) {
  if (stakeBronze >= 10000 && stakeBronze % 10000 == 0) {
    return '${stakeBronze ~/ 10000}';
  }
  if (stakeBronze >= 100 && stakeBronze % 100 == 0) {
    return '${stakeBronze ~/ 100}';
  }
  return '$stakeBronze';
}

/// Тип монеты для отображения ставки.
CoinType stakeCoinType(int stakeBronze) {
  if (stakeBronze >= 10000 && stakeBronze % 10000 == 0) {
    return CoinType.gold;
  }
  if (stakeBronze >= 100 && stakeBronze % 100 == 0) {
    return CoinType.silver;
  }
  return CoinType.bronze;
}

bool stakeIsSilver(int stakeBronze) =>
    stakeCoinType(stakeBronze) == CoinType.silver;

bool stakeIsGold(int stakeBronze) =>
    stakeCoinType(stakeBronze) == CoinType.gold;

String formatTurnTime(int sec) {
  final l10n = LocaleService.l10n;
  if (sec == 0) return '∞';
  if (sec == 60) return l10n.timeOneMin;
  if (sec == 600) return l10n.timeTenMin;
  return l10n.timeSecondsShort(sec);
}

String formatGridSize(int size) => '${size}x$size';

/// Маркер слота иконки монеты в тексте правил (рисуется как [CoinIcon]).
///
/// Формат токена ставки: `{amount}{marker}{bronze}{marker}`.
/// Новые игры: [rulesStakeLine] + [rulesTextLines] / [rulesLineWithStakeIcon].
const String kRulesStakeIconMarker = '\uFFFC';

/// Совместимое имя для тестов крестиков-ноликов.
const String kTictactoeRulesStakeIconMarker = kRulesStakeIconMarker;

/// Видимая сумма + скрытый bronze для типа монеты.
String rulesStakeAmountToken(int stakeBronze) =>
    '${formatStakeAmount(stakeBronze)}$kRulesStakeIconMarker$stakeBronze$kRulesStakeIconMarker';

/// Локализованная строка «Ставка: N {иконка}. …».
String rulesStakeLine(int stakeBronze, [AppLocalizations? l10n]) {
  final t = l10n ?? LocaleService.l10n;
  return t.rulesStake(rulesStakeAmountToken(stakeBronze));
}

/// Текст правил с иконкой монеты вместо [kRulesStakeIconMarker].
///
/// Поддерживает новый токен `{marker}{bronze}{marker}` и старый одиночный маркер
/// (тогда тип монеты берётся из [fallbackStakeBronze]).
Widget rulesLineWithStakeIcon(
  String text, {
  TextStyle? style,
  TextAlign textAlign = TextAlign.start,
  int? fallbackStakeBronze,
}) {
  final baseStyle = style ??
      const TextStyle(
        fontSize: 13,
        height: 1.4,
        color: AppColors.textSecondary,
      );
  const marker = kRulesStakeIconMarker;
  if (!text.contains(marker)) {
    return Text(text, style: baseStyle, textAlign: textAlign);
  }
  final spans = <InlineSpan>[];
  var rest = text;
  final encoded = RegExp('^(\\d+)$marker');
  while (true) {
    final idx = rest.indexOf(marker);
    if (idx < 0) {
      if (rest.isNotEmpty) spans.add(TextSpan(text: rest));
      break;
    }
    if (idx > 0) {
      spans.add(TextSpan(text: rest.substring(0, idx)));
    }
    rest = rest.substring(idx + marker.length);
    var bronze = fallbackStakeBronze ?? 2;
    final match = encoded.firstMatch(rest);
    if (match != null) {
      bronze = int.tryParse(match.group(1) ?? '') ?? bronze;
      rest = rest.substring(match.end);
    }
    final coinSize = (baseStyle.fontSize ?? 13) + 1;
    spans.add(
      WidgetSpan(
        alignment: PlaceholderAlignment.middle,
        child: Padding(
          padding: const EdgeInsets.only(left: 1, right: 1),
          child: CoinIcon(
            coinType: stakeCoinType(bronze),
            size: coinSize,
          ),
        ),
      ),
    );
  }
  return Text.rich(
    TextSpan(style: baseStyle, children: spans),
    textAlign: textAlign,
  );
}

/// Общий формат правил крестиков-ноликов (игра, лобби, приглашения).
///
/// Ставка — число + [kTictactoeRulesStakeIconMarker]; для UI используйте
/// [buildTictactoeRulesTextWidget], чтобы показать иконку монеты.
String buildTictactoeRulesText({
  String variant = variantClassic,
  required int gridSize,
  required int turnTimeSec,
  required bool swapRule,
  required bool firstMoveRestriction,
  int stakeBronze = 2,
  bool includeTurnTime = true,
  bool offlineBot = false,
}) {
  final l10n = LocaleService.l10n;
  final cfg = configForVariant(variant);
  final resolvedGridSize = cfg.gridSize;
  return gameRuleLines(
    stakeBronze: stakeBronze,
    players: cfg.maxPlayers,
    mode: variantLabel(cfg.variant),
    // Офлайн без лимита: строка времени остаётся, но «без ограничения».
    turnTimeSec: includeTurnTime ? turnTimeSec : 0,
    l10n: l10n,
    rules: [
      ..._variantRulesBody(cfg, l10n, resolvedGridSize),
      if (swapRule) offlineBot ? l10n.rulesAlternateStarts : l10n.rulesSwap,
      if (firstMoveRestriction) l10n.rulesNoCenter,
    ],
  ).join('\n\n');
}

/// Текст правил по режиму (после строки «Режим: …»).
List<String> _variantRulesBody(
  GameConfig cfg,
  AppLocalizations l10n,
  int resolvedGridSize,
) {
  switch (cfg.variant) {
    case variantUltimate:
      return [l10n.rulesTttUltimate];
    case variantGomoku:
      return [
        l10n.rulesIntro(formatGridSize(resolvedGridSize)),
        l10n.rulesWin(cfg.winLength),
      ];
    case variantMulti3:
      return [
        l10n.rulesTttMulti3,
        l10n.rulesWin(cfg.winLength),
      ];
    case variantMulti4:
      return [
        l10n.rulesTttMulti4,
        l10n.rulesWin(cfg.winLength),
      ];
    case variantClassic:
    default:
      return [
        l10n.rulesIntro(formatGridSize(resolvedGridSize)),
        l10n.rulesWin(cfg.winLength),
      ];
  }
}

/// Правила с иконкой монеты в строке ставки.
Widget buildTictactoeRulesTextWidget({
  String variant = variantClassic,
  required int gridSize,
  required int turnTimeSec,
  required bool swapRule,
  required bool firstMoveRestriction,
  int stakeBronze = 2,
  bool includeTurnTime = true,
  bool offlineBot = false,
  TextStyle? style,
  TextAlign textAlign = TextAlign.start,
}) {
  final text = buildTictactoeRulesText(
    variant: variant,
    gridSize: gridSize,
    turnTimeSec: turnTimeSec,
    swapRule: swapRule,
    firstMoveRestriction: firstMoveRestriction,
    stakeBronze: stakeBronze,
    includeTurnTime: includeTurnTime,
    offlineBot: offlineBot,
  );
  return rulesLineWithStakeIcon(
    text,
    style: style,
    textAlign: textAlign,
    fallbackStakeBronze: stakeBronze,
  );
}

/// 100 бронзы=1 серебро, 100 серебра=1 золото, 100 золота=1 бриллиант.
String formatBalance(int bronze) {
  final l10n = LocaleService.l10n;
  final br = l10n.balanceAbbrBronze;
  final sil = l10n.balanceAbbrSilver;
  final gld = l10n.balanceAbbrGold;
  if (bronze < 100) return '$bronze $br';
  final silver = bronze ~/ 100;
  final b = bronze % 100;
  if (silver < 100) return b > 0 ? '$silver $sil $b $br' : '$silver $sil';
  final gold = silver ~/ 100;
  final s = silver % 100;
  if (gold < 100) {
    return s > 0 || b > 0 ? '$gold $gld $s $sil $b $br' : '$gold $gld';
  }
  final diamond = gold ~/ 100;
  final g = gold % 100;
  return g > 0 || s > 0 || b > 0 ? '$diamond ◆ $g $gld $s $sil' : '$diamond ◆';
}

class LobbyPlayer {
  final String id;
  final String displayName;
  final String avatarKind;
  final String? avatarValue;
  final String? frameColor;
  final String? frameCode;

  LobbyPlayer({
    required this.id,
    String? displayName,
    this.avatarKind = 'letter',
    this.avatarValue,
    this.frameColor,
    this.frameCode,
  }) : displayName = localizeDisplayName(displayName);

  factory LobbyPlayer.fromJson(Map<String, dynamic> json) {
    return LobbyPlayer(
      id: json['id'] as String? ?? '',
      displayName: json['display_name'] as String?,
      avatarKind: json['avatar_kind'] as String? ?? 'letter',
      avatarValue: json['avatar_value'] as String?,
      frameColor: json['frame_color'] as String?,
      frameCode: json['frame_code'] as String?,
    );
  }
}

/// Приглашённые из ответа лобби — показываем и тех, кого нет в друзьях.
List<LobbyPlayer> parseLobbyInvited(dynamic raw) {
  if (raw is! List) return const [];
  return raw
      .whereType<Map>()
      .map((e) => LobbyPlayer.fromJson(e.cast<String, dynamic>()))
      .toList();
}

class LobbyItem {
  final String id;
  final String creatorId;
  final String creatorName;
  final String? opponentId;
  final String status;

  /// `matchmake` — открытый поиск («Лобби»); `invite` — «Своя игра» / реванш.
  final String mode;
  final String? gameId;
  final String createdAt;
  final int turnTimeSec;
  final String variant;
  final int gridSize;
  final int maxPlayers;
  final int playersCount;
  final List<String> playerIds;
  final List<LobbyPlayer> players;

  /// Кому уже ушло приглашение и кто ещё не вошёл — виден даже не-друг.
  final List<LobbyPlayer> invited;
  final String? chatId;
  final bool swapRule;
  final bool firstMoveRestriction;
  final int stakeBronze;

  /// Тип игры лобби: 'tictactoe' | 'durak' | 'battleship'.
  final String gameType;

  /// Durak: размер колоды и режим (подкидной/переводной).
  final int deckSize;
  final String gameMode;

  bool get isDurak => gameType == 'durak';

  bool get isBattleship => gameType == 'battleship';

  bool get isPoker => gameType == 'poker';

  bool get isUno => gameType == 'uno';

  bool get isDomino => gameType == 'domino';

  bool get isNardy => gameType == 'nardy';

  bool get isCheckers => gameType == 'checkers';

  bool get isChess => gameType == 'chess';

  /// Режим для чипа на карточке лобби — из реестра, без фейковой «Классики».
  String modeLabel([AppLocalizations? l10n]) => localizedGameModeLabel(
        gameType: gameType,
        variant: variant,
        gameMode: gameMode,
        deckSize: deckSize,
        l10n: l10n,
      );

  LobbyItem({
    required this.id,
    required this.creatorId,
    String? creatorName,
    this.opponentId,
    required this.status,
    this.mode = '',
    this.gameId,
    required this.createdAt,
    this.turnTimeSec = 0,
    this.variant = variantClassic,
    int? gridSize,
    int? maxPlayers,
    int? playersCount,
    List<String>? playerIds,
    List<LobbyPlayer>? players,
    List<LobbyPlayer>? invited,
    this.chatId,
    this.swapRule = false,
    this.firstMoveRestriction = false,
    this.stakeBronze = 2,
    this.gameType = 'tictactoe',
    this.deckSize = 36,
    this.gameMode = 'podkidnoi',
  })  : gridSize = gridSize ?? gridSizeForVariant(variant),
        maxPlayers = maxPlayers ?? configForVariant(variant).maxPlayers,
        players = players ?? const [],
        invited = invited ?? const [],
        playerIds = playerIds ?? const [],
        playersCount =
            playersCount ?? (players?.length ?? playerIds?.length ?? 1),
        creatorName = localizeDisplayName(creatorName);

  factory LobbyItem.fromJson(Map<String, dynamic> json) {
    final legacyGrid = (json['grid_size'] as num?)?.toInt() ?? 3;
    final rawVariant = json['variant'] as String?;
    final variant = rawVariant == null || rawVariant.isEmpty
        ? variantFromLegacyGrid(legacyGrid)
        : parseVariant(rawVariant);
    final cfg = configForVariant(variant);
    final players = _parseLobbyPlayers(json['players']);
    final playerIds = _parseStringList(json['player_ids']);
    return LobbyItem(
      id: json['id'] as String? ?? '',
      creatorId: json['creator_id'] as String? ?? '',
      creatorName: localizeDisplayName(json['creator_name'] as String?),
      opponentId: json['opponent_id'] as String?,
      status: json['status'] as String? ?? '',
      mode: (json['mode'] as String?)?.trim() ?? '',
      gameId: json['game_id'] as String?,
      createdAt: json['created_at'] as String? ?? '',
      turnTimeSec: (json['turn_time_sec'] as num?)?.toInt() ?? 0,
      variant: variant,
      gridSize: cfg.gridSize,
      maxPlayers: (json['max_players'] as num?)?.toInt() ?? cfg.maxPlayers,
      playersCount: (json['players_count'] as num?)?.toInt() ??
          (players.isNotEmpty ? players.length : playerIds.length),
      playerIds: playerIds,
      players: players,
      invited: _parseLobbyPlayers(json['invited']),
      chatId: json['chat_id'] as String?,
      swapRule: json['swap_rule'] == true,
      firstMoveRestriction: json['first_move_restriction'] == true,
      stakeBronze: (json['stake_bronze'] as num?)?.toInt() ?? 2,
      gameType: (json['game_type'] as String?)?.trim().isNotEmpty == true
          ? (json['game_type'] as String).trim()
          : 'tictactoe',
      deckSize: (json['deck_size'] as num?)?.toInt() ?? 36,
      gameMode: (json['game_mode'] as String?)?.trim().isNotEmpty == true
          ? (json['game_mode'] as String).trim()
          : 'podkidnoi',
    );
  }

  static List<LobbyPlayer> _parseLobbyPlayers(dynamic raw) {
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((e) => LobbyPlayer.fromJson(Map<String, dynamic>.from(e)))
        .where((p) => p.id.isNotEmpty)
        .toList(growable: false);
  }

  static List<String> _parseStringList(dynamic raw) {
    if (raw is! List) return const [];
    return raw
        .map((e) => e?.toString() ?? '')
        .where((id) => id.isNotEmpty)
        .toList(growable: false);
  }
}

class GamePlayerMeta {
  const GamePlayerMeta({
    required this.mark,
    required this.userId,
    this.displayName,
    this.avatarKind = 'letter',
    this.avatarValue,
    this.frameColor,
    this.frameCode,
  });

  final String mark;
  final String userId;
  final String? displayName;
  final String avatarKind;
  final String? avatarValue;
  final String? frameColor;
  final String? frameCode;
}

class GameStateItem {
  final String id;
  final List<String> board;
  final String variant;
  final String turn;
  final String? winner;
  final String status;
  final bool forfeit;
  final bool timeout;
  final int turnTimeSec;
  final int? turnDeadline;
  final int gridSize;
  final int maxPlayers;
  final String xUserId;
  final String oUserId;
  final String tUserId;
  final String sUserId;
  final bool swapRule;
  final bool firstMoveRestriction;
  final bool canSwap;
  final int stakeBronze;
  final String? xDisplayName;
  final String? oDisplayName;
  final String xAvatarKind;
  final String? xAvatarValue;

  /// false — в этом снимке полей аватара не было (типичный WS-ход).
  final bool xAvatarKnown;
  final String? xFrameColor;
  final String? xFrameCode;
  final String oAvatarKind;
  final String? oAvatarValue;
  final bool oAvatarKnown;
  final String? oFrameColor;
  final String? oFrameCode;
  final String? tDisplayName;
  final String? sDisplayName;
  final String tAvatarKind;
  final String? tAvatarValue;
  final bool tAvatarKnown;
  final String? tFrameColor;
  final String? tFrameCode;
  final String sAvatarKind;
  final String? sAvatarValue;
  final bool sAvatarKnown;
  final String? sFrameColor;
  final String? sFrameCode;
  final String? chatId;
  final List<String> eliminatedMarks;
  final List<int>? winningCells;
  final int? nextBoard;
  final List<String> metaBoard;

  /// User id того, кто предложил ничью; null — предложения нет.
  final String? drawOfferBy;

  GameStateItem({
    required this.id,
    required this.board,
    this.variant = variantClassic,
    required this.turn,
    this.winner,
    required this.status,
    this.forfeit = false,
    this.timeout = false,
    this.turnTimeSec = 0,
    this.turnDeadline,
    this.gridSize = 3,
    this.maxPlayers = 2,
    required this.xUserId,
    required this.oUserId,
    this.tUserId = '',
    this.sUserId = '',
    this.swapRule = false,
    this.firstMoveRestriction = false,
    this.canSwap = false,
    this.stakeBronze = 2,
    this.xDisplayName,
    this.oDisplayName,
    this.xAvatarKind = 'letter',
    this.xAvatarValue,
    this.xAvatarKnown = false,
    this.xFrameColor,
    this.xFrameCode,
    this.oAvatarKind = 'letter',
    this.oAvatarValue,
    this.oAvatarKnown = false,
    this.oFrameColor,
    this.oFrameCode,
    this.tDisplayName,
    this.sDisplayName,
    this.tAvatarKind = 'letter',
    this.tAvatarValue,
    this.tAvatarKnown = false,
    this.tFrameColor,
    this.tFrameCode,
    this.sAvatarKind = 'letter',
    this.sAvatarValue,
    this.sAvatarKnown = false,
    this.sFrameColor,
    this.sFrameCode,
    this.chatId,
    this.eliminatedMarks = const [],
    this.winningCells,
    this.nextBoard,
    this.metaBoard = const [],
    this.drawOfferBy,
  });

  bool isTurnOf(String? userId) {
    if (userId == null || status != 'active') return false;
    return markForUser(userId) == turn;
  }

  String? markForUser(String? userId) {
    if (userId == null) return null;
    if (xUserId == userId) return 'x';
    if (oUserId == userId) return 'o';
    if (tUserId == userId) return 't';
    if (sUserId == userId) return 's';
    return null;
  }

  List<String> get playerUserIds => [
        xUserId,
        oUserId,
        if (tUserId.isNotEmpty) tUserId,
        if (sUserId.isNotEmpty) sUserId,
      ].where((id) => id.isNotEmpty).toList(growable: false);

  List<GamePlayerMeta> get playerMetas => [
        GamePlayerMeta(
          mark: 'x',
          userId: xUserId,
          displayName: xDisplayName,
          avatarKind: xAvatarKind,
          avatarValue: xAvatarValue,
          frameColor: xFrameColor,
          frameCode: xFrameCode,
        ),
        GamePlayerMeta(
          mark: 'o',
          userId: oUserId,
          displayName: oDisplayName,
          avatarKind: oAvatarKind,
          avatarValue: oAvatarValue,
          frameColor: oFrameColor,
          frameCode: oFrameCode,
        ),
        if (tUserId.isNotEmpty)
          GamePlayerMeta(
            mark: 't',
            userId: tUserId,
            displayName: tDisplayName,
            avatarKind: tAvatarKind,
            avatarValue: tAvatarValue,
            frameColor: tFrameColor,
            frameCode: tFrameCode,
          ),
        if (sUserId.isNotEmpty)
          GamePlayerMeta(
            mark: 's',
            userId: sUserId,
            displayName: sDisplayName,
            avatarKind: sAvatarKind,
            avatarValue: sAvatarValue,
            frameColor: sFrameColor,
            frameCode: sFrameCode,
          ),
      ].where((p) => p.userId.isNotEmpty).toList(growable: false);

  /// Чужие участники партии. Без [userId] — пусто (не показываем «себя» по ошибке).
  List<GamePlayerMeta> opponentsOf(String? userId) {
    final me = userId?.trim() ?? '';
    if (me.isEmpty) return const [];
    return playerMetas
        .where((p) => p.userId.trim() != me)
        .toList(growable: false);
  }

  bool isEliminated(String mark) =>
      eliminatedMarks.contains(mark.trim().toLowerCase());

  GamePlayerMeta? playerMeta(String mark) {
    final target = mark.trim().toLowerCase();
    for (final p in playerMetas) {
      if (p.mark == target) return p;
    }
    return null;
  }

  bool get isActivePvp =>
      status == 'active' && playerUserIds.every((id) => !id.startsWith('bot:'));

  int get filledCellCount => board.where((c) => c.trim().isNotEmpty).length;

  /// WS крестиков часто без имён/id — оставляем их с последнего HTTP.
  GameStateItem mergePreservingIdentity(GameStateItem incoming) {
    String pickId(String next, String prev) =>
        next.trim().isNotEmpty ? next : prev;
    return GameStateItem(
      id: pickId(incoming.id, id),
      board: incoming.board,
      variant: incoming.variant,
      turn: incoming.turn,
      winner: incoming.winner ?? winner,
      status: incoming.status,
      forfeit: incoming.forfeit || forfeit,
      timeout: incoming.timeout || timeout,
      turnTimeSec:
          incoming.turnTimeSec > 0 ? incoming.turnTimeSec : turnTimeSec,
      turnDeadline: incoming.turnDeadline ?? turnDeadline,
      gridSize: incoming.gridSize,
      maxPlayers: incoming.maxPlayers > 0 ? incoming.maxPlayers : maxPlayers,
      xUserId: pickId(incoming.xUserId, xUserId),
      oUserId: pickId(incoming.oUserId, oUserId),
      tUserId: pickId(incoming.tUserId, tUserId),
      sUserId: pickId(incoming.sUserId, sUserId),
      swapRule: incoming.swapRule || swapRule,
      firstMoveRestriction:
          incoming.firstMoveRestriction || firstMoveRestriction,
      canSwap: incoming.canSwap,
      stakeBronze:
          incoming.stakeBronze != 0 ? incoming.stakeBronze : stakeBronze,
      xDisplayName: incoming.xDisplayName ?? xDisplayName,
      oDisplayName: incoming.oDisplayName ?? oDisplayName,
      xAvatarKind: incoming.xAvatarKnown ? incoming.xAvatarKind : xAvatarKind,
      xAvatarValue:
          incoming.xAvatarKnown ? incoming.xAvatarValue : xAvatarValue,
      xAvatarKnown: xAvatarKnown || incoming.xAvatarKnown,
      xFrameColor: incoming.xFrameColor ?? xFrameColor,
      xFrameCode: incoming.xFrameCode ?? xFrameCode,
      oAvatarKind: incoming.oAvatarKnown ? incoming.oAvatarKind : oAvatarKind,
      oAvatarValue:
          incoming.oAvatarKnown ? incoming.oAvatarValue : oAvatarValue,
      oAvatarKnown: oAvatarKnown || incoming.oAvatarKnown,
      oFrameColor: incoming.oFrameColor ?? oFrameColor,
      oFrameCode: incoming.oFrameCode ?? oFrameCode,
      tDisplayName: incoming.tDisplayName ?? tDisplayName,
      sDisplayName: incoming.sDisplayName ?? sDisplayName,
      tAvatarKind: incoming.tAvatarKnown ? incoming.tAvatarKind : tAvatarKind,
      tAvatarValue:
          incoming.tAvatarKnown ? incoming.tAvatarValue : tAvatarValue,
      tAvatarKnown: tAvatarKnown || incoming.tAvatarKnown,
      tFrameColor: incoming.tFrameColor ?? tFrameColor,
      tFrameCode: incoming.tFrameCode ?? tFrameCode,
      sAvatarKind: incoming.sAvatarKnown ? incoming.sAvatarKind : sAvatarKind,
      sAvatarValue:
          incoming.sAvatarKnown ? incoming.sAvatarValue : sAvatarValue,
      sAvatarKnown: sAvatarKnown || incoming.sAvatarKnown,
      sFrameColor: incoming.sFrameColor ?? sFrameColor,
      sFrameCode: incoming.sFrameCode ?? sFrameCode,
      chatId: incoming.chatId ?? chatId,
      eliminatedMarks: incoming.eliminatedMarks.isNotEmpty
          ? incoming.eliminatedMarks
          : eliminatedMarks,
      winningCells: incoming.winningCells ?? winningCells,
      nextBoard: incoming.nextBoard ?? nextBoard,
      metaBoard: incoming.metaBoard.isNotEmpty ? incoming.metaBoard : metaBoard,
      drawOfferBy: incoming.drawOfferBy,
    );
  }

  factory GameStateItem.fromJson(Map<String, dynamic> json) {
    final legacyGrid = (json['grid_size'] as num?)?.toInt() ?? 3;
    final rawVariant = json['variant'] as String?;
    final variant = rawVariant == null || rawVariant.isEmpty
        ? variantFromLegacyGrid(legacyGrid)
        : parseVariant(rawVariant);
    final cfg = configForVariant(variant);
    final gridSize = cfg.gridSize;
    final n = cfg.cellCount;
    final boardRaw = json['board'];
    List<String> board = List.filled(n, '');
    if (boardRaw is List) {
      for (var i = 0; i < boardRaw.length && i < n; i++) {
        board[i] = (boardRaw[i] as String? ?? '').toString();
      }
    }
    final turnDeadlineRaw = json['turn_deadline'];
    int? turnDeadline;
    if (turnDeadlineRaw != null) {
      turnDeadline = (turnDeadlineRaw is int)
          ? turnDeadlineRaw
          : (turnDeadlineRaw is num ? turnDeadlineRaw.toInt() : null);
    }
    return GameStateItem(
      id: json['id'] as String? ?? json['game_id'] as String? ?? '',
      board: board,
      variant: variant,
      turn: json['turn'] as String? ?? 'x',
      winner: json['winner'] as String?,
      status: json['status'] as String? ?? 'active',
      forfeit: json['forfeit'] == true,
      timeout: json['timeout'] == true,
      turnTimeSec: (json['turn_time_sec'] as num?)?.toInt() ?? 0,
      turnDeadline: turnDeadline,
      gridSize: gridSize,
      maxPlayers: (json['max_players'] as num?)?.toInt() ?? cfg.maxPlayers,
      xUserId: json['x_user_id'] as String? ?? '',
      oUserId: json['o_user_id'] as String? ?? '',
      tUserId: json['t_user_id'] as String? ?? '',
      sUserId: json['s_user_id'] as String? ?? '',
      swapRule: json['swap_rule'] == true,
      firstMoveRestriction: json['first_move_restriction'] == true,
      canSwap: json['can_swap'] == true,
      stakeBronze: (json['stake_bronze'] as num?)?.toInt() ?? 2,
      xDisplayName: () {
        final raw = json['x_display_name'] as String?;
        if (raw == null || raw.trim().isEmpty) return null;
        return localizeDisplayName(raw);
      }(),
      oDisplayName: () {
        final raw = json['o_display_name'] as String?;
        if (raw == null || raw.trim().isEmpty) return null;
        return localizeDisplayName(raw);
      }(),
      xAvatarKind: json['x_avatar_kind'] as String? ?? 'letter',
      xAvatarValue: json['x_avatar_value'] as String?,
      xAvatarKnown: _avatarSpecified(json, 'x'),
      xFrameColor: json['x_frame_color'] as String?,
      xFrameCode: json['x_frame_code'] as String?,
      oAvatarKind: json['o_avatar_kind'] as String? ?? 'letter',
      oAvatarValue: json['o_avatar_value'] as String?,
      oAvatarKnown: _avatarSpecified(json, 'o'),
      oFrameColor: json['o_frame_color'] as String?,
      oFrameCode: json['o_frame_code'] as String?,
      tDisplayName: _localizedOptionalName(json['t_display_name']),
      sDisplayName: _localizedOptionalName(json['s_display_name']),
      tAvatarKind: json['t_avatar_kind'] as String? ?? 'letter',
      tAvatarValue: json['t_avatar_value'] as String?,
      tAvatarKnown: _avatarSpecified(json, 't'),
      tFrameColor: json['t_frame_color'] as String?,
      tFrameCode: json['t_frame_code'] as String?,
      sAvatarKind: json['s_avatar_kind'] as String? ?? 'letter',
      sAvatarValue: json['s_avatar_value'] as String?,
      sAvatarKnown: _avatarSpecified(json, 's'),
      sFrameColor: json['s_frame_color'] as String?,
      sFrameCode: json['s_frame_code'] as String?,
      chatId: json['chat_id'] as String?,
      eliminatedMarks: _parseStringList(json['eliminated_marks']),
      winningCells: _parseWinningCells(json['winning_cells']),
      nextBoard: () {
        final raw = json['next_board'];
        if (raw is num) return raw.toInt();
        return null;
      }(),
      metaBoard: _parseMetaBoard(json['meta_board']),
      drawOfferBy: () {
        final raw = json['draw_offer_by'] as String?;
        if (raw == null || raw.trim().isEmpty) return null;
        return raw.trim();
      }(),
    );
  }

  static bool _avatarSpecified(Map<String, dynamic> json, String side) =>
      json.containsKey('${side}_avatar_kind') ||
      json.containsKey('${side}_avatar_value');

  static List<int>? _parseWinningCells(dynamic raw) {
    if (raw is! List || raw.length < 3 || raw.length > 9) return null;
    final list = <int>[];
    for (final e in raw) {
      final n = (e is num) ? e.toInt() : null;
      if (n == null || n < 0) return null;
      list.add(n);
    }
    return list;
  }

  static List<String> _parseMetaBoard(dynamic raw) {
    if (raw is! List) return const [];
    final out = List<String>.filled(9, '');
    for (var i = 0; i < raw.length && i < 9; i++) {
      out[i] = raw[i]?.toString() ?? '';
    }
    return out;
  }

  static List<String> _parseStringList(dynamic raw) {
    if (raw is! List) return const [];
    return raw
        .map((e) => e?.toString().trim().toLowerCase() ?? '')
        .where((e) => e.isNotEmpty)
        .toList(growable: false);
  }

  static String? _localizedOptionalName(dynamic rawValue) {
    final raw = rawValue as String?;
    if (raw == null || raw.trim().isEmpty) return null;
    return localizeDisplayName(raw);
  }

  /// Победная линия: из winningCells или вычисленная по доске.
  List<int>? get effectiveWinningCells {
    final winLen = GameStateItem.winLength(gridSize, variant: variant);
    if (winningCells != null && winningCells!.length == winLen) {
      return winningCells;
    }
    final mark = winner;
    if (mark == null || mark.isEmpty) return null;
    if (!status.endsWith('_won')) return null;
    return _computeWinningCells(board, mark, gridSize, winLen);
  }

  static int winLength(int gridSize, {String? variant}) {
    if (variant != null && variant.isNotEmpty) {
      return configForVariant(variant).winLength;
    }
    if (gridSize == 15) return 5;
    if (gridSize == 8 || gridSize == 10) return 4;
    return 3;
  }

  static List<int>? _computeWinningCells(
      List<String> board, String mark, int gridSize, int winLen) {
    final n = gridSize * gridSize;
    if (board.length < n) return null;
    if (winLen > gridSize) return null;
    // Горизонтали
    for (var row = 0; row < gridSize; row++) {
      for (var col = 0; col <= gridSize - winLen; col++) {
        var allMatch = true;
        final line = <int>[];
        for (var k = 0; k < winLen; k++) {
          final idx = row * gridSize + col + k;
          line.add(idx);
          if (board[idx] != mark) {
            allMatch = false;
            break;
          }
        }
        if (allMatch) return line;
      }
    }
    // Вертикали
    for (var col = 0; col < gridSize; col++) {
      for (var row = 0; row <= gridSize - winLen; row++) {
        var allMatch = true;
        final line = <int>[];
        for (var k = 0; k < winLen; k++) {
          final idx = (row + k) * gridSize + col;
          line.add(idx);
          if (board[idx] != mark) {
            allMatch = false;
            break;
          }
        }
        if (allMatch) return line;
      }
    }
    // Диагональ \
    for (var row = 0; row <= gridSize - winLen; row++) {
      for (var col = 0; col <= gridSize - winLen; col++) {
        var allMatch = true;
        final line = <int>[];
        for (var k = 0; k < winLen; k++) {
          final idx = (row + k) * gridSize + col + k;
          line.add(idx);
          if (board[idx] != mark) {
            allMatch = false;
            break;
          }
        }
        if (allMatch) return line;
      }
    }
    // Диагональ /
    for (var row = 0; row <= gridSize - winLen; row++) {
      for (var col = winLen - 1; col < gridSize; col++) {
        var allMatch = true;
        final line = <int>[];
        for (var k = 0; k < winLen; k++) {
          final idx = (row + k) * gridSize + (col - k);
          line.add(idx);
          if (board[idx] != mark) {
            allMatch = false;
            break;
          }
        }
        if (allMatch) return line;
      }
    }
    return null;
  }
}

/// Результат GET /api/games/tictactoe/active — живая сессия (играю / лобби).
class ActiveGameItem {
  final String type; // "game" | "lobby"
  final String? gameId;
  final String? lobbyId;
  final bool isMyTurn;

  /// Тип игры: 'tictactoe' | 'durak'. От него зависит роутинг обратно
  /// в лобби/партию. Default 'tictactoe' сохраняет обратную совместимость.
  final String gameType;

  /// `invite` — «Своя игра»; `matchmake` — «Лобби». Пусто, пока неизвестно.
  final String mode;

  ActiveGameItem({
    required this.type,
    this.gameId,
    this.lobbyId,
    this.isMyTurn = false,
    this.gameType = 'tictactoe',
    this.mode = '',
  });

  factory ActiveGameItem.fromJson(Map<String, dynamic> json) {
    return ActiveGameItem(
      type: json['type'] as String? ?? 'lobby',
      gameId: json['game_id'] as String?,
      lobbyId: json['lobby_id'] as String?,
      isMyTurn: json['is_my_turn'] as bool? ?? false,
      gameType: (json['game_type'] as String?)?.trim().isNotEmpty == true
          ? (json['game_type'] as String).trim()
          : 'tictactoe',
      mode: (json['mode'] as String?)?.trim() ?? '',
    );
  }

  ActiveGameItem copyWith({
    String? type,
    String? gameId,
    String? lobbyId,
    bool? isMyTurn,
    String? gameType,
    String? mode,
  }) {
    return ActiveGameItem(
      type: type ?? this.type,
      gameId: gameId ?? this.gameId,
      lobbyId: lobbyId ?? this.lobbyId,
      isMyTurn: isMyTurn ?? this.isMyTurn,
      gameType: gameType ?? this.gameType,
      mode: mode ?? this.mode,
    );
  }
}

/// Обновить `is_my_turn` из WS `game_state` / `game_started`.
///
/// GetActive не дергается на каждый ход — без этого бейдж «ваш ход» и звук
/// с вкладки сообщений остаются на старом значении. `null` — кадр не про
/// эту партию или ход не изменился.
ActiveGameItem? applyActiveGameTurnFromEvent(
  ActiveGameItem? current,
  Map<String, dynamic> event,
) {
  if (current == null || current.type != 'game') return null;
  final type = event['type']?.toString() ?? '';
  if (type != 'game_state' && type != 'game_started') return null;
  if (!event.containsKey('is_my_turn')) return null;
  final gameId = event['game_id']?.toString().trim() ?? '';
  final currentId = current.gameId?.trim() ?? '';
  if (gameId.isNotEmpty && currentId.isNotEmpty && gameId != currentId) {
    return null;
  }
  final isMyTurn = event['is_my_turn'] == true;
  if (current.isMyTurn == isMyTurn) return null;
  return current.copyWith(isMyTurn: isMyTurn);
}

/// Наблюдение за multi-партией после выбывания (пока лобби/партия жива).
class ObservationItem {
  final String gameId;
  final String? lobbyId;

  /// Тип игры для роутинга карточки «Наблюдение».
  final String gameType;

  const ObservationItem({
    required this.gameId,
    this.lobbyId,
    this.gameType = 'tictactoe',
  });

  factory ObservationItem.fromJson(Map<String, dynamic> json) {
    return ObservationItem(
      gameId: json['game_id'] as String? ?? '',
      lobbyId: json['lobby_id'] as String?,
      gameType: (json['game_type'] as String?)?.trim().isNotEmpty == true
          ? (json['game_type'] as String).trim()
          : 'tictactoe',
    );
  }
}

/// Ответ GetActive: active и/или observation.
class ActiveSessionResult {
  final ActiveGameItem? active;
  final ObservationItem? observation;

  const ActiveSessionResult({this.active, this.observation});

  factory ActiveSessionResult.fromJson(Map<String, dynamic> json) {
    ObservationItem? obs;
    final rawObs = json['observation'];
    if (rawObs is Map) {
      final item = ObservationItem.fromJson(
        Map<String, dynamic>.from(rawObs),
      );
      if (item.gameId.trim().isNotEmpty) obs = item;
    }
    final type = json['type']?.toString();
    ActiveGameItem? active;
    if (type == 'game' || type == 'lobby') {
      active = ActiveGameItem.fromJson(json);
    }
    return ActiveSessionResult(active: active, observation: obs);
  }
}

class CreateLobbyResult {
  final String lobbyId;
  final String? gameId;
  final bool matched;
  final String status;
  final String createdAt;
  final String creatorId;

  CreateLobbyResult({
    required this.lobbyId,
    this.gameId,
    this.matched = false,
    required this.status,
    required this.createdAt,
    required this.creatorId,
  });

  factory CreateLobbyResult.fromJson(Map<String, dynamic> json) {
    return CreateLobbyResult(
      lobbyId: json['lobby_id'] as String? ?? '',
      gameId: json['game_id'] as String?,
      matched: json['matched'] as bool? ?? false,
      status: json['status'] as String? ?? '',
      createdAt: json['created_at'] as String? ?? '',
      creatorId: json['creator_id'] as String? ?? '',
    );
  }
}

class RematchResult {
  final String lobbyId;
  final String status;
  final bool matched;
  final String? gameId;

  RematchResult({
    required this.lobbyId,
    required this.status,
    this.matched = false,
    this.gameId,
  });

  factory RematchResult.fromJson(Map<String, dynamic> json) {
    return RematchResult(
      lobbyId: json['lobby_id'] as String? ?? '',
      status: json['status'] as String? ?? '',
      matched: json['matched'] as bool? ?? false,
      gameId: json['game_id'] as String?,
    );
  }
}

class JoinLobbyResult {
  final bool joined;
  final String? gameId;
  final String? status;
  final bool waitingMore;
  final String? chatId;
  final int? playersCount;
  final int? maxPlayers;

  JoinLobbyResult({
    required this.joined,
    this.gameId,
    this.status,
    this.waitingMore = false,
    this.chatId,
    this.playersCount,
    this.maxPlayers,
  });

  factory JoinLobbyResult.fromJson(Map<String, dynamic> json) {
    return JoinLobbyResult(
      joined: json['joined'] as bool? ?? false,
      gameId: json['game_id'] as String?,
      status: json['status'] as String?,
      waitingMore: json['waiting_more'] as bool? ?? false,
      chatId: json['chat_id'] as String?,
      playersCount: (json['players_count'] as num?)?.toInt(),
      maxPlayers: (json['max_players'] as num?)?.toInt(),
    );
  }
}

/// Агрегированная статистика игрока (W/D/L, win-rate, время в игре).
class GameStats {
  const GameStats({
    required this.wins,
    required this.draws,
    required this.losses,
    required this.totalPlayed,
    required this.winRate,
    required this.totalDurationSec,
    required this.topWon,
    required this.topDrawn,
    required this.topLost,
    this.games = const [],
    this.modes = const [],
    this.recent = const [],
  });

  final int wins;
  final int draws;
  final int losses;
  final int totalPlayed;
  final double winRate;
  final int totalDurationSec;
  final List<OpponentStat> topWon;
  final List<OpponentStat> topDrawn;
  final List<OpponentStat> topLost;

  /// Разбивка по типам игр.
  final List<GameTypeScore> games;

  /// Разбивка по режиму внутри типа игры.
  final List<GameModeScore> modes;

  /// Последние партии (уже склеенные столы).
  final List<RecentGame> recent;

  bool get isEmpty => totalPlayed == 0;

  factory GameStats.fromJson(Map<String, dynamic> json) {
    final gamesRaw = json['games'];
    final games = gamesRaw is List
        ? gamesRaw
            .whereType<Map>()
            .map((e) => GameTypeScore.fromJson(Map<String, dynamic>.from(e)))
            .where((g) => !g.isEmpty)
            .toList(growable: false)
        : const <GameTypeScore>[];
    return GameStats(
      wins: (json['wins'] as num?)?.toInt() ?? 0,
      draws: (json['draws'] as num?)?.toInt() ?? 0,
      losses: (json['losses'] as num?)?.toInt() ?? 0,
      totalPlayed: (json['total_played'] as num?)?.toInt() ?? 0,
      winRate: (json['win_rate'] as num?)?.toDouble() ?? 0,
      totalDurationSec: (json['total_duration_sec'] as num?)?.toInt() ?? 0,
      topWon: _opponentList(json['top_won']),
      topDrawn: _opponentList(json['top_drawn']),
      topLost: _opponentList(json['top_lost']),
      games: games,
      modes: _modeList(json['modes']),
      recent: _recentList(json['recent']),
    );
  }

  static List<GameModeScore> _modeList(dynamic raw) {
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((e) => GameModeScore.fromJson(Map<String, dynamic>.from(e)))
        .where((g) => g.mode.isNotEmpty && !g.isEmpty)
        .toList(growable: false);
  }

  static List<RecentGame> _recentList(dynamic raw) {
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((e) => RecentGame.fromJson(Map<String, dynamic>.from(e)))
        .toList(growable: false);
  }

  static List<OpponentStat> _opponentList(dynamic raw) {
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((e) => OpponentStat.fromJson(Map<String, dynamic>.from(e)))
        .toList(growable: false);
  }
}

/// Счёт против конкретного соперника (для топа и head-to-head).
class OpponentStat {
  const OpponentStat({
    required this.opponentId,
    required this.displayName,
    required this.won,
    required this.drawn,
    required this.lost,
  });

  final String opponentId;
  final String displayName;
  final int won;
  final int drawn;
  final int lost;

  int get total => won + drawn + lost;

  factory OpponentStat.fromJson(Map<String, dynamic> json) {
    return OpponentStat(
      opponentId: json['opponent_id'] as String? ?? '',
      displayName: json['display_name'] as String? ?? '',
      won: (json['won'] as num?)?.toInt() ?? 0,
      drawn: (json['drawn'] as num?)?.toInt() ?? 0,
      lost: (json['lost'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Счёт / статистика по одному типу игры.
class GameTypeScore {
  const GameTypeScore({
    required this.gameType,
    required this.won,
    required this.drawn,
    required this.lost,
    this.totalDurationSec = 0,
    this.topWon = const [],
    this.topDrawn = const [],
    this.topLost = const [],
  });

  final String gameType;
  final int won;
  final int drawn;
  final int lost;
  final int totalDurationSec;
  final List<OpponentStat> topWon;
  final List<OpponentStat> topDrawn;
  final List<OpponentStat> topLost;

  bool get isEmpty => won == 0 && drawn == 0 && lost == 0;

  factory GameTypeScore.fromJson(Map<String, dynamic> json) {
    return GameTypeScore(
      gameType: json['game_type'] as String? ?? 'tictactoe',
      won: (json['won'] as num?)?.toInt() ?? 0,
      drawn: (json['drawn'] as num?)?.toInt() ?? 0,
      lost: (json['lost'] as num?)?.toInt() ?? 0,
      totalDurationSec: (json['total_duration_sec'] as num?)?.toInt() ?? 0,
      topWon: GameStats._opponentList(json['top_won']),
      topDrawn: GameStats._opponentList(json['top_drawn']),
      topLost: GameStats._opponentList(json['top_lost']),
    );
  }
}

/// Статистика одного режима внутри типа игры.
class GameModeScore {
  const GameModeScore({
    required this.gameType,
    required this.mode,
    required this.won,
    required this.drawn,
    required this.lost,
    this.totalDurationSec = 0,
    this.topWon = const [],
    this.topDrawn = const [],
    this.topLost = const [],
  });

  final String gameType;
  final String mode;
  final int won;
  final int drawn;
  final int lost;
  final int totalDurationSec;
  final List<OpponentStat> topWon;
  final List<OpponentStat> topDrawn;
  final List<OpponentStat> topLost;

  bool get isEmpty => won == 0 && drawn == 0 && lost == 0;

  factory GameModeScore.fromJson(Map<String, dynamic> json) {
    return GameModeScore(
      gameType: json['game_type'] as String? ?? '',
      mode: json['mode'] as String? ?? '',
      won: (json['won'] as num?)?.toInt() ?? 0,
      drawn: (json['drawn'] as num?)?.toInt() ?? 0,
      lost: (json['lost'] as num?)?.toInt() ?? 0,
      totalDurationSec: (json['total_duration_sec'] as num?)?.toInt() ?? 0,
      topWon: GameStats._opponentList(json['top_won']),
      topDrawn: GameStats._opponentList(json['top_drawn']),
      topLost: GameStats._opponentList(json['top_lost']),
    );
  }
}

/// Соперник в карточке последней партии.
class RecentOpponent {
  const RecentOpponent({
    required this.displayName,
    this.opponentId = '',
    this.avatarKind = 'letter',
    this.avatarValue,
    this.frameCode,
    this.frameColor,
    this.bot = false,
  });

  final String opponentId;
  final String displayName;
  final String avatarKind;
  final String? avatarValue;
  final String? frameCode;
  final String? frameColor;
  final bool bot;

  factory RecentOpponent.fromJson(Map<String, dynamic> json) {
    return RecentOpponent(
      opponentId: json['opponent_id'] as String? ?? '',
      displayName: json['display_name'] as String? ?? '',
      avatarKind: json['avatar_kind'] as String? ?? 'letter',
      avatarValue: json['avatar_value'] as String?,
      frameCode: json['frame_code'] as String?,
      frameColor: json['frame_color'] as String?,
      bot: json['bot'] as bool? ?? false,
    );
  }
}

/// Последняя партия: исход и соперники.
class RecentGame {
  const RecentGame({
    required this.gameType,
    required this.outcome,
    this.mode = '',
    this.opponents = const [],
  });

  final String gameType;
  final String mode;
  final String outcome;
  final List<RecentOpponent> opponents;

  factory RecentGame.fromJson(Map<String, dynamic> json) {
    final raw = json['opponents'];
    final opponents = raw is List
        ? raw
            .whereType<Map>()
            .map((e) => RecentOpponent.fromJson(Map<String, dynamic>.from(e)))
            .toList(growable: false)
        : const <RecentOpponent>[];
    return RecentGame(
      gameType: json['game_type'] as String? ?? 'tictactoe',
      mode: json['mode'] as String? ?? '',
      outcome: json['outcome'] as String? ?? 'draw',
      opponents: opponents,
    );
  }
}

/// Результат head-to-head: счёт между мной и соперником.
class HeadToHead {
  const HeadToHead({
    required this.opponentId,
    required this.displayName,
    required this.won,
    required this.drawn,
    required this.lost,
    this.games = const [],
    this.showStatsToOthers = false,
  });

  final String opponentId;
  final String displayName;
  final int won;
  final int drawn;
  final int lost;

  /// Счёт по каждой игре (tictactoe, …).
  final List<GameTypeScore> games;

  /// Разрешил ли соперник показывать свою статистику другим.
  final bool showStatsToOthers;

  bool get isEmpty => won == 0 && drawn == 0 && lost == 0 && games.isEmpty;

  factory HeadToHead.fromJson(Map<String, dynamic> json) {
    final gamesRaw = json['games'];
    final games = gamesRaw is List
        ? gamesRaw
            .whereType<Map>()
            .map((e) => GameTypeScore.fromJson(Map<String, dynamic>.from(e)))
            .where((g) => !g.isEmpty)
            .toList(growable: false)
        : const <GameTypeScore>[];
    // Обратная совместимость: если games нет, собираем из суммарных полей.
    final fallbackGames = games.isNotEmpty
        ? games
        : (() {
            final won = (json['won'] as num?)?.toInt() ?? 0;
            final drawn = (json['drawn'] as num?)?.toInt() ?? 0;
            final lost = (json['lost'] as num?)?.toInt() ?? 0;
            if (won == 0 && drawn == 0 && lost == 0) {
              return const <GameTypeScore>[];
            }
            return [
              GameTypeScore(
                gameType: 'tictactoe',
                won: won,
                drawn: drawn,
                lost: lost,
              ),
            ];
          })();
    return HeadToHead(
      opponentId: json['opponent_id'] as String? ?? '',
      displayName: json['display_name'] as String? ?? '',
      won: (json['won'] as num?)?.toInt() ?? 0,
      drawn: (json['drawn'] as num?)?.toInt() ?? 0,
      lost: (json['lost'] as num?)?.toInt() ?? 0,
      games: fallbackGames,
      showStatsToOthers: json['show_stats_to_others'] as bool? ?? false,
    );
  }
}

class GamesRepository {
  GamesRepository({required AuthRepository authRepository})
      : _auth = authRepository;

  final AuthRepository _auth;

  Future<http.Response> _authorizedRequest(
    Future<http.Response> Function(String token) request,
  ) async {
    try {
      return await _auth.sendAuthorized(request);
    } on AuthException catch (e) {
      throw GamesException(
        e.statusCode,
        e.statusCode == 401 ? LocaleService.l10n.sessionExpired : e.message,
      );
    }
  }

  static String _messageFromBody(String msg) {
    final trimmed = msg.trim();
    if (trimmed.isEmpty) return LocaleService.l10n.commonServerErrorShort;
    return trimmed;
  }

  Never _throwForErrorResponse(http.Response response) {
    var message = response.body.trim();
    var errorKey = '';
    try {
      final body = jsonDecode(response.body);
      if (body is Map) {
        errorKey = (body['error'] ?? body['code'] ?? '').toString().trim();
        message = (body['message'] ?? body['error'] ?? message).toString();
      }
    } catch (_) {}

    final l10n = LocaleService.l10n;
    if (response.statusCode == 401) {
      throw GamesException(401, l10n.sessionExpired, errorKey: errorKey);
    }
    if (response.statusCode == 402) {
      throw GamesException(
        402,
        message.trim().isEmpty ? l10n.commonInsufficientCoins : message.trim(),
        errorKey: errorKey,
      );
    }
    if (response.statusCode == 403 && message.trim().isEmpty) {
      throw GamesException(403, l10n.commonForbidden, errorKey: errorKey);
    }
    if (response.statusCode == 404 && message.trim().isEmpty) {
      throw GamesException(404, l10n.commonNotFound, errorKey: errorKey);
    }
    final keyLower = errorKey.toLowerCase();
    final msgLower = message.toLowerCase();
    if (keyLower.contains('temporarily unavailable') ||
        msgLower.contains('temporarily unavailable')) {
      throw GamesException(
        response.statusCode == 0 ? 503 : response.statusCode,
        l10n.commonTryLater,
        errorKey: errorKey.isEmpty ? 'temporarily unavailable' : errorKey,
      );
    }
    if (response.statusCode == 503 && message.trim().isEmpty) {
      throw GamesException(503, l10n.errGamesUnavailable, errorKey: errorKey);
    }
    throw GamesException(
      response.statusCode,
      _messageFromBody(message),
      errorKey: errorKey,
    );
  }

  Future<RematchResult> rematch(String gameId) async {
    final response = await _authorizedRequest(
      (token) => ApiClient.post(
        Uri.parse('$apiBaseUrl/api/games/tictactoe/rematch'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'game_id': gameId}),
        operation: 'GamesRepository.rematch',
      ),
    );
    if (response.statusCode != 200) {
      _throwForErrorResponse(response);
    }
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    return RematchResult.fromJson(body);
  }

  Future<CreateLobbyResult> createLobby({
    required String mode,
    int turnTimeSec = 0,
    String variant = variantClassic,
    int gridSize = 3,
    bool swapRule = false,
    bool firstMoveRestriction = false,
    int stakeBronze = 2,
  }) async {
    final parsedVariant = parseVariant(variant);
    final body = <String, dynamic>{
      'mode': mode,
      'stake_bronze': stakeBronze.clamp(2, 999999),
      'turn_time_sec': turnTimeSec,
      'variant': parsedVariant,
      'grid_size': gridSizeForVariant(parsedVariant),
      'swap_rule': false,
      'first_move_restriction': false,
    };
    final response = await _authorizedRequest(
      (token) => ApiClient.post(
        Uri.parse('$apiBaseUrl/api/games/tictactoe/lobby'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(body),
        operation: 'GamesRepository.createLobby',
      ),
    );
    if (response.statusCode != 200) {
      _throwForErrorResponse(response);
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return CreateLobbyResult.fromJson(data);
  }

  Future<List<LobbyItem>> listLobbies() async {
    final response = await _authorizedRequest(
      (token) => ApiClient.get(
        Uri.parse('$apiBaseUrl/api/games/tictactoe/lobbies'),
        headers: {'Authorization': 'Bearer $token'},
        operation: 'GamesRepository.listLobbies',
      ),
    );
    if (response.statusCode != 200) {
      _throwForErrorResponse(response);
    }
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final list = body['lobbies'] as List<dynamic>? ?? [];
    return list
        .map((e) => LobbyItem.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<LobbyItem> getLobby(String lobbyId) async {
    final response = await _authorizedRequest(
      (token) => ApiClient.get(
        Uri.parse('$apiBaseUrl/api/games/tictactoe/lobby/$lobbyId'),
        headers: {'Authorization': 'Bearer $token'},
        operation: 'GamesRepository.getLobby',
      ),
    );
    if (response.statusCode != 200) {
      _throwForErrorResponse(response);
    }
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    return LobbyItem.fromJson(body);
  }

  Future<void> inviteToLobby(String lobbyId, String friendUserId) async {
    final response = await _authorizedRequest(
      (token) => ApiClient.post(
        Uri.parse('$apiBaseUrl/api/games/tictactoe/lobby/$lobbyId/invite'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'friend_user_id': friendUserId}),
        operation: 'GamesRepository.inviteToLobby',
      ),
    );
    if (response.statusCode != 200) {
      _throwForErrorResponse(response);
    }
  }

  Future<void> cancelLobbyInvite(String lobbyId, String friendUserId) async {
    final response = await _authorizedRequest(
      (token) => ApiClient.post(
        Uri.parse(
            '$apiBaseUrl/api/games/tictactoe/lobby/$lobbyId/cancel-invite'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'friend_user_id': friendUserId}),
        operation: 'GamesRepository.cancelLobbyInvite',
      ),
    );
    if (response.statusCode != 200) {
      _throwForErrorResponse(response);
    }
  }

  /// Открыть свою игру для поиска соперника — лобби становится публичным.
  Future<void> startLobbyMatchmake(String lobbyId) async {
    final response = await _authorizedRequest(
      (token) => ApiClient.post(
        Uri.parse('$apiBaseUrl/api/games/tictactoe/lobby/$lobbyId/matchmake'),
        headers: {'Authorization': 'Bearer $token'},
        operation: 'GamesRepository.startLobbyMatchmake',
      ),
    );
    if (response.statusCode != 200) {
      _throwForErrorResponse(response);
    }
  }

  Future<JoinLobbyResult> joinLobby(String lobbyId) async {
    final response = await _authorizedRequest(
      (token) => ApiClient.post(
        Uri.parse('$apiBaseUrl/api/games/tictactoe/lobby/$lobbyId/join'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: '{}',
        operation: 'GamesRepository.joinLobby',
      ),
    );
    if (response.statusCode != 200) {
      _throwForErrorResponse(response);
    }
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    return JoinLobbyResult.fromJson(body);
  }

  Future<void> declineLobby(String lobbyId) async {
    final response = await _authorizedRequest(
      (token) => ApiClient.post(
        Uri.parse('$apiBaseUrl/api/games/tictactoe/lobby/$lobbyId/decline'),
        headers: {'Authorization': 'Bearer $token'},
        operation: 'GamesRepository.declineLobby',
      ),
    );
    if (response.statusCode != 200) {
      _throwForErrorResponse(response);
    }
  }

  Future<void> leaveLobby(String lobbyId) async {
    final response = await _authorizedRequest(
      (token) => ApiClient.post(
        Uri.parse('$apiBaseUrl/api/games/tictactoe/lobby/$lobbyId/leave'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: '{}',
        operation: 'GamesRepository.leaveLobby',
      ),
    );
    if (response.statusCode != 200) {
      _throwForErrorResponse(response);
    }
  }

  Future<GameStateItem> getGame(String gameId) async {
    if (OfflineTttRegistry.instance.isOffline(gameId)) {
      final session = OfflineTttRegistry.instance.get(gameId);
      if (session == null) {
        throw GamesException(404, 'offline game not found');
      }
      return session.view;
    }
    final response = await _authorizedRequest(
      (token) => ApiClient.get(
        Uri.parse('$apiBaseUrl/api/games/tictactoe/game/$gameId'),
        headers: {'Authorization': 'Bearer $token'},
        operation: 'GamesRepository.getGame',
      ),
    );
    if (response.statusCode != 200) {
      _throwForErrorResponse(response);
    }
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    return GameStateItem.fromJson(body);
  }

  Future<ActiveSessionResult> getActiveSession() async {
    final response = await _authorizedRequest(
      (token) => ApiClient.get(
        Uri.parse('$apiBaseUrl/api/games/tictactoe/active'),
        headers: {'Authorization': 'Bearer $token'},
        operation: 'GamesRepository.getActive',
      ),
    );
    if (response.statusCode == 204 || response.statusCode == 404) {
      return const ActiveSessionResult();
    }
    if (response.statusCode != 200) {
      _throwForErrorResponse(response);
    }
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    return ActiveSessionResult.fromJson(body);
  }

  /// Только active (игра/лобби). Observation — через [getActiveSession].
  Future<ActiveGameItem?> getActive() async {
    final session = await getActiveSession();
    return session.active;
  }

  Future<void> forfeitGame(String gameId) async {
    if (OfflineTttRegistry.instance.isOffline(gameId)) {
      final session = OfflineTttRegistry.instance.get(gameId);
      if (session == null) {
        throw GamesException(404, 'offline game not found');
      }
      await session.forfeit();
      return;
    }
    final response = await _authorizedRequest(
      (token) => ApiClient.post(
        Uri.parse('$apiBaseUrl/api/games/tictactoe/game/$gameId/forfeit'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: '{}',
        operation: 'GamesRepository.forfeitGame',
      ),
    );
    if (response.statusCode != 200) {
      _throwForErrorResponse(response);
    }
  }

  Future<void> offerDraw(String gameId) async {
    if (OfflineTttRegistry.instance.isOffline(gameId)) {
      await OfflineTttRegistry.instance.get(gameId)?.offerDraw();
      return;
    }
    final response = await _authorizedRequest(
      (token) => ApiClient.post(
        Uri.parse('$apiBaseUrl/api/games/tictactoe/game/$gameId/draw-offer'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: '{}',
        operation: 'GamesRepository.offerDraw',
      ),
    );
    if (response.statusCode != 200) {
      _throwForErrorResponse(response);
    }
  }

  Future<void> acceptDraw(String gameId) async {
    if (OfflineTttRegistry.instance.isOffline(gameId)) {
      await OfflineTttRegistry.instance.get(gameId)?.acceptDraw();
      return;
    }
    final response = await _authorizedRequest(
      (token) => ApiClient.post(
        Uri.parse('$apiBaseUrl/api/games/tictactoe/game/$gameId/draw-accept'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: '{}',
        operation: 'GamesRepository.acceptDraw',
      ),
    );
    if (response.statusCode != 200) {
      _throwForErrorResponse(response);
    }
  }

  Future<GameStateItem> swapSides(String gameId) async {
    final response = await _authorizedRequest(
      (token) => ApiClient.post(
        Uri.parse('$apiBaseUrl/api/games/tictactoe/game/$gameId/swap'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: '{}',
        operation: 'GamesRepository.swapSides',
      ),
    );
    if (response.statusCode != 200) {
      _throwForErrorResponse(response);
    }
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    return GameStateItem.fromJson(body);
  }

  Future<GameStateItem> makeMove(String gameId, int cell) async {
    if (OfflineTttRegistry.instance.isOffline(gameId)) {
      final session = OfflineTttRegistry.instance.get(gameId);
      if (session == null) {
        throw GamesException(404, 'offline game not found');
      }
      return session.makeMove(cell);
    }
    final response = await _authorizedRequest(
      (token) => ApiClient.post(
        Uri.parse('$apiBaseUrl/api/games/tictactoe/game/$gameId/move'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'cell': cell}),
        operation: 'GamesRepository.makeMove',
      ),
    );
    if (response.statusCode != 200) {
      _throwForErrorResponse(response);
    }
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    return GameStateItem.fromJson(body);
  }

  Future<UserGameSettings> getGameSettings({
    String gameType = 'tictactoe',
  }) async {
    final cacheBuster = DateTime.now().millisecondsSinceEpoch;
    final response = await _authorizedRequest(
      (token) => ApiClient.get(
        Uri.parse(
          '$apiBaseUrl/api/games/settings?game_type=$gameType&_=$cacheBuster',
        ),
        headers: {'Authorization': 'Bearer $token'},
        operation: 'GamesRepository.getGameSettings',
      ),
    );
    if (response.statusCode != 200) {
      _throwForErrorResponse(response);
    }
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    return UserGameSettings.fromJson(body);
  }

  Future<UserGameSettings> saveGameSettings(UserGameSettings settings) async {
    final response = await _authorizedRequest(
      (token) => ApiClient.put(
        Uri.parse('$apiBaseUrl/api/games/settings'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(settings.toJson()),
        operation: 'GamesRepository.saveGameSettings',
      ),
    );
    if (response.statusCode != 200) {
      _throwForErrorResponse(response);
    }
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    return UserGameSettings.fromJson(body);
  }

  /// GET /api/games/invites — активные приглашения (после reconnect).
  Future<List<Map<String, dynamic>>> listPendingInvites() async {
    final response = await _authorizedRequest(
      (token) => ApiClient.get(
        Uri.parse('$apiBaseUrl/api/games/invites'),
        headers: {'Authorization': 'Bearer $token'},
        operation: 'GamesRepository.listPendingInvites',
      ),
    );
    if (response.statusCode == 204 || response.statusCode == 404) {
      return const [];
    }
    if (response.statusCode != 200) {
      _throwForErrorResponse(response);
    }
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final list = body['invites'] as List<dynamic>? ?? [];
    return list
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .where((m) => (m['lobby_id']?.toString() ?? '').isNotEmpty)
        .toList();
  }

  /// GET /api/games/stats — статистика (W/D/L, win-rate, время, топ соперников).
  /// Без [userId] — своя статистика; с [userId] — статистика другого игрока.
  Future<GameStats> getStats({String? userId}) async {
    final uri = userId == null || userId.isEmpty
        ? Uri.parse('$apiBaseUrl/api/games/stats')
        : Uri.parse('$apiBaseUrl/api/games/stats?user_id=$userId');
    final response = await _authorizedRequest(
      (token) => ApiClient.get(
        uri,
        headers: {'Authorization': 'Bearer $token'},
        operation: 'GamesRepository.getStats',
      ),
    );
    if (response.statusCode != 200) {
      _throwForErrorResponse(response);
    }
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    return GameStats.fromJson(body);
  }

  /// GET /api/games/head-to-head?user_id=... — счёт между мной и соперником.
  Future<HeadToHead> getHeadToHead(String opponentUserId) async {
    final response = await _authorizedRequest(
      (token) => ApiClient.get(
        Uri.parse(
          '$apiBaseUrl/api/games/head-to-head?user_id=$opponentUserId',
        ),
        headers: {'Authorization': 'Bearer $token'},
        operation: 'GamesRepository.getHeadToHead',
      ),
    );
    if (response.statusCode != 200) {
      _throwForErrorResponse(response);
    }
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    return HeadToHead.fromJson(body);
  }
}
