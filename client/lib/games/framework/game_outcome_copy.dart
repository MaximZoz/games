import 'package:multigames_client/l10n/app_localizations.dart';

/// Общий итог партии: одни и те же слова во всех играх.
///
/// Победа — [AppLocalizations.gameYouWon], поражение —
/// [AppLocalizations.gameYouLost], ничья — [AppLocalizations.gameDraw].
/// Новая игра берёт текст отсюда, а не пишет свой статус конца стола.
String sharedGameOutcomeText(
  AppLocalizations l10n, {
  required bool isDraw,
  required bool iWon,
  bool spectator = false,
}) {
  if (spectator) return l10n.gameOverNeutral;
  if (isDraw) return l10n.gameDraw;
  return iWon ? l10n.gameYouWon : l10n.gameYouLost;
}

/// Место за столом на 3+ игроков.
///
/// 1-е место — победа, последнее — поражение, промежуточные — «Вы заняли N-е место».
String sharedGamePlaceText(
  AppLocalizations l10n, {
  required int place,
  required int playerCount,
  bool isDraw = false,
}) {
  if (isDraw) return l10n.gameDraw;
  if (place <= 1) return l10n.gameYouWon;
  if (playerCount > 2 && place >= playerCount) return l10n.gameYouLost;
  if (place > 1) return l10n.gameYouPlaced(place);
  return l10n.gameYouLost;
}
