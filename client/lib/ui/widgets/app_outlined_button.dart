import 'package:flutter/material.dart';
import 'package:multigames_client/ui/app_theme.dart';

import 'seasonal_glass_scope.dart';

enum _AppOutlinedButtonKind { plain, icon }

/// [OutlinedButton] с регистрацией лупы для сезонных снежинок (OAuth и т.п.).
class AppOutlinedButton extends StatelessWidget {
  const AppOutlinedButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.style,
  })  : _kind = _AppOutlinedButtonKind.plain,
        icon = null,
        label = null;

  const AppOutlinedButton.icon({
    super.key,
    required this.onPressed,
    required Widget this.icon,
    required Widget this.label,
    this.style,
  })  : _kind = _AppOutlinedButtonKind.icon,
        child = null;

  final _AppOutlinedButtonKind _kind;
  final VoidCallback? onPressed;
  final Widget? child;
  final Widget? icon;
  final Widget? label;
  final ButtonStyle? style;

  @override
  Widget build(BuildContext context) {
    final button = switch (_kind) {
      _AppOutlinedButtonKind.plain => OutlinedButton(
          style: style,
          onPressed: onPressed,
          child: child!,
        ),
      _AppOutlinedButtonKind.icon => OutlinedButton.icon(
          style: style,
          onPressed: onPressed,
          icon: icon!,
          label: label!,
        ),
    };
    return SeasonalGlassReporter(
      magnify: true,
      fillColor: AppColors.buttonFill,
      child: button,
    );
  }
}