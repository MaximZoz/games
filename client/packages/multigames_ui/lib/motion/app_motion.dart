import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Общий набор движения интерфейса: появление, нажатие, переход.
///
/// Одинаковые длительности и кривые на главной, в лобби, чатах, профиле
/// и магазине. На слабом устройстве и при «уменьшить движение» анимации
/// короче или сразу встают в конечный кадр.
class AppMotion {
  AppMotion._();

  static const Duration appear = Duration(milliseconds: 280);
  static const Duration press = Duration(milliseconds: 110);
  static const Duration route = Duration(milliseconds: 200);
  static const Duration routeReverse = Duration(milliseconds: 150);
  static const Duration tab = Duration(milliseconds: 220);
  static const Duration sheen = Duration(milliseconds: 2400);

  static const Curve appearCurve = Curves.easeOutCubic;
  static const Curve pressCurve = Curves.easeOutCubic;
  static const Curve routeCurve = Curves.easeOutCubic;

  static const double pressScale = 0.96;
  static const double appearScale = 0.96;
  static const double appearSlide = 10;

  /// Системное «уменьшить движение», выключенные анимации или упрощённая графика.
  static bool reduce(BuildContext context) {
    if (AppGraphicsBinding.simplified) return true;
    final media = MediaQuery.maybeOf(context);
    if (media == null) return false;
    return media.disableAnimations || media.accessibleNavigation;
  }

  static Duration of(BuildContext context, Duration duration) {
    return reduce(context) ? Duration.zero : duration;
  }
}
