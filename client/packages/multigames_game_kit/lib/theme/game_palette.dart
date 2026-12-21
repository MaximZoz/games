import 'package:flutter/material.dart';
import 'package:multigames_ui/theme/app_theme.dart';

/// Единая палитра игровых столов.
///
/// Стол, фишки и подсветка во всех играх берутся отсюда, а не из литералов
/// в экране: новая игра выглядит как остальные, не выбирая свои цвета.
/// Светлая тема повторяет прежние константы. В сумерках и ночи стол, доска
/// и подписи следуют выбранной палитре, а карты и кости остаются светлыми.
class GamePalette {
  GamePalette._();

  static AppPalette get _theme => AppThemeBinding.current;

  static bool get _dark => _theme.brightness == Brightness.dark;

  /// Поверхность стола: светлая лаванда поверх фона приложения.
  static Color get tableTop =>
      _dark ? _theme.surfaceCard : const Color(0xFFF4F2FF);
  static Color get tableBottom => _dark
      ? Color.lerp(_theme.surfaceCard, _theme.surfaceUnified, 0.42)!
      : const Color(0xFFE4E8FA);
  static Color get tableBorder =>
      _dark ? _theme.buttonBorder : AppPalettes.lightButtonBorder;

  /// Подписи и счётчики на столе.
  static Color get tableInk =>
      _dark ? _theme.textPrimary : const Color(0xFF3F3D73);
  static Color get tableInkSoft =>
      _dark ? _theme.textSecondary : const Color(0xFF7C7AA8);

  /// Лицо фишки (кость, карта, шашка).
  static const Color pieceFace = Color(0xFFFFFFFF);
  static const Color pieceFaceShade = Color(0xFFEFEEFA);
  static const Color pieceEdge = Color(0xFFB9B6E6);
  static const Color pieceInk = Color(0xFF26244A);

  /// Рубашка фишки — акцент приложения.
  static const Color pieceBackStart = AppPalettes.lightAccentStart;
  static const Color pieceBackEnd = AppPalettes.lightAccentEnd;
  static const Color pieceBackInk = Color(0xFFE0E7FF);

  /// Выбранная / доступная для хода фишка.
  static const Color highlight = AppPalettes.lightAccentStart;
  static Color get highlightSoft =>
      _dark ? _theme.accentSoft : AppPalettes.lightAccentSoft;

  /// Тень под фишкой.
  static Color get shadow =>
      _dark ? const Color(0x66000000) : const Color(0x2E3F3D73);

  /// Клетчатая доска (шахматы, шашки): светлая и тёмная клетка.
  static Color get boardLight {
    switch (_theme.id) {
      case AppThemeId.dusk:
        return const Color(0xFF6A5478);
      case AppThemeId.night:
        return const Color(0xFF4A5288);
      case AppThemeId.light:
        return const Color(0xFFEEF0FF);
    }
  }

  static Color get boardDark {
    switch (_theme.id) {
      case AppThemeId.dusk:
        return const Color(0xFF2E2436);
      case AppThemeId.night:
        return const Color(0xFF1E2438);
      case AppThemeId.light:
        return const Color(0xFF9396E6);
    }
  }

  /// Клетки последнего хода — янтарь, чуть разный на светлой и тёмной.
  static const Color boardMarkLight = Color(0xFFFCE588);
  static const Color boardMarkDark = Color(0xFFF2BE45);

  /// Точка «сюда можно пойти» и рамка курсора геймпада на доске.
  static Color get boardDot => _dark
      ? _theme.textPrimary.withValues(alpha: 0.62)
      : const Color(0x7326244A);
  static Color get boardCursor =>
      _dark ? _theme.buttonBorder : const Color(0xFF312E81);

  /// Тёмное сукно: стол покера, доска нард, овал колоды Уно.
  static const Color feltTop = Color(0xFF5850BE);
  static const Color feltBottom = Color(0xFF3B3486);
  static const Color feltEdge = Color(0xFF2A2560);
  static const Color feltDeep = Color(0xFF241C3B);
  static const Color feltFrame = Color(0xFF3B2F63);

  /// Полосы на тёмном сукне (пункты нард): светлая и тёмная.
  static const Color feltStripeLight = Color(0xFF7C68C4);
  static const Color feltStripeDark = Color(0xFF43376F);
  static const Color feltInk = Color(0xFFFFFFFF);
  static const Color feltInkSoft = Color(0xB3FFFFFF);

  /// Тень под светлой подписью на сукне.
  static const Color feltShadow = Color(0x99000000);

  /// Плашка поверх сукна: место игрока, подпись банка.
  static const Color feltPlate = Color(0xFF1E1B4B);
  static const Color feltPlateDim = Color(0xFF34306B);

  /// Две стороны партии: светлые и тёмные фишки.
  static const Color sideLight = Color(0xFFF6F1FF);
  static const Color sideLightEdge = Color(0xFF9C8FD6);
  static Color get sideDark =>
      _dark ? const Color(0xFF6D66D8) : const Color(0xFF3730A3);
  static Color get sideDarkEdge =>
      _dark ? const Color(0xFFC4B5FD) : const Color(0xFF1E1B4B);

  /// Объём круглой фишки: тень светлой стороны и блик тёмной.
  static const Color sideLightShade = Color(0xFFCFC8F2);
  static Color get sideDarkShine =>
      _dark ? const Color(0xFF9B94F0) : const Color(0xFF6D66D8);

  /// Светлая канавка на тёмной шашке.
  static const Color darkPieceGroove = Color(0xFFC7D2FE);

  /// Янтарь — второй акцент: фишки банка, корона дамки, тёплая сторона
  /// на тёмной доске, «последний ход».
  static const Color amber = Color(0xFFFBBF24);
  static const Color amberDeep = Color(0xFFD97706);
  static const Color amberSoft = Color(0xFFFDE68A);
  static const Color amberInk = Color(0xFF5C3B00);

  /// Опасность: шах, взятие, попадание, штраф.
  static const Color danger = Color(0xFFE53935);
  static const Color dangerDeep = Color(0xFFB71C1C);
  static const Color dangerSoft = Color(0xFFE57373);

  /// «Можно»: допустимая клетка, цель хода.
  static const Color go = Color(0xFF56E39F);
  static const Color goDeep = Color(0xFF12996A);

  /// Мягкое свечение в центре стола (карточные игры).
  static Color get tableGlow => _dark
      ? Color.lerp(_theme.accentSoft, _theme.surfaceUnified, 0.28)!
      : const Color(0xFFC7D2FE);

  /// Вода Морского боя: обычная клетка и клетка, по которой идёт выстрел.
  static Color get water => tableGlow;
  static Color get waterSoft => highlightSoft;

  /// Курсор геймпада на тёмном сукне.
  static const Color focus = Color(0xFF7EE0FF);

  static LinearGradient get tableGradient => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [tableTop, tableBottom],
      );

  static const LinearGradient feltGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [feltTop, feltBottom],
  );

  static const LinearGradient pieceBackGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [pieceBackStart, pieceBackEnd],
  );
}
