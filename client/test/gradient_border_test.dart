import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/shop/theme_unlock.dart';
import 'package:multigames_client/ui/app_theme.dart';
import 'package:multigames_client/ui/widgets/coin_icon.dart';
import 'package:multigames_client/ui/widgets/gradient_card.dart';
import 'package:multigames_ui/widgets/border_animation_scope.dart';
import 'package:multigames_ui/widgets/gradient_border.dart';

import 'test_locale.dart';

void main() {
  setUp(setUpTestLocaleRu);

  tearDown(() {
    debugForceBorderAnimation = false;
    AppThemeBinding.debugReset();
  });

  test('цена неона — 1 серебро, то есть 100 бронзы', () {
    expect(neonThemePriceBronze, 100);
    expect(formatRewardBronze(neonThemePriceBronze), contains('серебрян'));
    expect(neonThemePriceBronze, isNot(25000));
  });

  test('градиент рамки свой у каждой темы и едет по кругу', () {
    for (final palette in AppPalettes.all) {
      AppThemeBinding.apply(palette);
      final start = AppGradients.borderSweep(0);
      final later = AppGradients.borderSweep(0.35);
      expect(start.colors, isNotEmpty);
      expect(start.colors.first, isNot(const Color(0xFFFFFFFF)));
      expect(later.transform, isNot(start.transform));
      if (palette.id == AppThemeId.light) {
        expect(
          start.colors.first.computeLuminance(),
          lessThan(0.55),
          reason: 'на светлой теме рамка не бледная',
        );
      }
    }
  });

  testWidgets('рамка карточки переливается, когда анимация включена',
      (tester) async {
    debugForceBorderAnimation = true;
    await tester.pumpWidget(
      const MaterialApp(
        home: BorderAnimationScope(
          child: Scaffold(
            body: GradientCard(
              animate: false,
              child: Text('рамка'),
            ),
          ),
        ),
      ),
    );
    SweepGradient frameGradient() {
      final containers = tester.widgetList<Container>(
        find.descendant(
          of: find.byType(GradientBorder),
          matching: find.byType(Container),
        ),
      );
      return containers
          .map((box) => box.decoration)
          .whereType<BoxDecoration>()
          .map((decoration) => decoration.gradient)
          .whereType<SweepGradient>()
          .first;
    }

    final before = frameGradient().transform;
    await tester.pump(const Duration(seconds: 2));
    final after = frameGradient().transform;
    expect(after, isNot(before));
  });

  testWidgets('внутри карточки нет градиентной заливки', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: GradientCard(
            animate: false,
            child: Text('внутри'),
          ),
        ),
      ),
    );

    final fills = tester.widgetList<Container>(
      find.descendant(
        of: find.byType(GradientBorder),
        matching: find.byType(Container),
      ),
    );
    final inner = fills.where((box) {
      final decoration = box.decoration;
      return decoration is BoxDecoration && decoration.color != null;
    }).toList();
    expect(inner, isNotEmpty);
    for (final box in inner) {
      final decoration = box.decoration! as BoxDecoration;
      expect(decoration.gradient, isNull);
      expect(decoration.color!.a, lessThan(0.2));
    }
    expect(
      fills.any((box) =>
          box.decoration is BoxDecoration &&
          (box.decoration! as BoxDecoration).gradient is SweepGradient),
      isTrue,
    );
  });
}
