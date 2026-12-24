import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/ui/app_theme.dart';
import 'package:multigames_game_kit/multigames_game_kit.dart';

void main() {
  tearDown(AppThemeBinding.debugReset);

  test('светлая тема сохраняет прежние цвета стола и доски', () {
    AppThemeBinding.debugReset();
    expect(GamePalette.tableTop, const Color(0xFFF4F2FF));
    expect(GamePalette.tableBottom, const Color(0xFFE4E8FA));
    expect(GamePalette.tableInk, const Color(0xFF3F3D73));
    expect(GamePalette.boardLight, const Color(0xFFEEF0FF));
    expect(GamePalette.boardDark, const Color(0xFF9396E6));
    expect(GamePalette.sideDark, const Color(0xFF3730A3));
    expect(GamePalette.tableGlow, const Color(0xFFC7D2FE));
  });

  test('тёмные темы делают стол и доску тёмными и читаемыми', () {
    for (final palette in [AppPalettes.dusk, AppPalettes.night, AppPalettes.neon]) {
      AppThemeBinding.apply(palette);
      expect(GamePalette.tableTop, palette.surfaceCard);
      expect(
        _contrast(GamePalette.tableInk, GamePalette.tableTop),
        greaterThan(7),
      );
      expect(
        _contrast(GamePalette.tableInkSoft, GamePalette.tableTop),
        greaterThan(4.5),
      );
      expect(
        _contrast(GamePalette.boardLight, GamePalette.boardDark),
        greaterThan(1.35),
      );
      expect(
        _contrast(GamePalette.sideLight, GamePalette.boardLight),
        greaterThan(3),
      );
      expect(
        _contrast(GamePalette.sideDark, GamePalette.boardDark),
        greaterThan(2.4),
      );
      expect(
        _contrast(GamePalette.pieceFace, GamePalette.tableTop),
        greaterThan(7),
      );
      expect(
        _lum(GamePalette.tableTop),
        lessThan(_lum(palette.surfaceCard) + 0.01),
      );
      expect(_lum(GamePalette.boardLight), lessThan(0.35));
      expect(_lum(GamePalette.boardDark), lessThan(0.2));
    }
  });

  test('неон даёт свои клетки, стол и подсветку хода', () {
    AppThemeBinding.apply(AppPalettes.neon);
    expect(GamePalette.boardLight, const Color(0xFF16343C));
    expect(GamePalette.boardDark, const Color(0xFF0A1218));
    expect(GamePalette.boardMarkLight, isNot(const Color(0xFFFCE588)));
    expect(GamePalette.highlight, AppPalettes.neon.accentStart);
    expect(GamePalette.pieceBackStart, AppPalettes.neon.accentStart);
    expect(GamePalette.feltTop, isNot(const Color(0xFF5850BE)));
    expect(GamePalette.pieceFace, const Color(0xFFFFFFFF));
    expect(GamePalette.cardFace, GamePalette.pieceFace);
    expect(GamePalette.chessDarkFill, GamePalette.sideDark);
    expect(GamePalette.chessDarkFill, isNot(GamePalette.boardDark));
    expect(GamePalette.chessDarkFill, isNot(GamePalette.boardLight));
    expect(
      _contrast(GamePalette.pieceFace, GamePalette.boardDark),
      greaterThan(7),
    );
    expect(
      _contrast(GamePalette.chessDarkFill, GamePalette.boardDark),
      greaterThan(3),
    );
    expect(
      _contrast(GamePalette.sideLight, GamePalette.boardDark),
      greaterThan(7),
    );
    AppThemeBinding.apply(AppPalettes.night);
    expect(GamePalette.boardLight, const Color(0xFF4A5288));
    expect(GamePalette.highlight, AppPalettes.light.accentStart);
    expect(GamePalette.feltTop, const Color(0xFF5850BE));
  });

  testWidgets('поверхность стола в ночи берёт тёмную карточку темы',
      (tester) async {
    AppThemeBinding.apply(AppPalettes.night);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(AppPalettes.night),
        home: const GameTableSurface(child: SizedBox.expand()),
      ),
    );
    final box = tester.widget<DecoratedBox>(find.byType(DecoratedBox));
    final gradient = box.decoration as BoxDecoration;
    expect(gradient.gradient, isA<LinearGradient>());
    expect(
      (gradient.gradient! as LinearGradient).colors.first,
      AppPalettes.night.surfaceCard,
    );
  });
}

double _contrast(Color a, Color b) {
  final hi = math.max(_lum(a), _lum(b));
  final lo = math.min(_lum(a), _lum(b));
  return (hi + 0.05) / (lo + 0.05);
}

double _lum(Color color) {
  double channel(double x) {
    return x <= 0.04045
        ? x / 12.92
        : math.pow((x + 0.055) / 1.055, 2.4).toDouble();
  }

  return 0.2126 * channel(color.r) +
      0.7152 * channel(color.g) +
      0.0722 * channel(color.b);
}
