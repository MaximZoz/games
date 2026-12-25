import 'package:flutter/material.dart';
import 'package:multigames_client/ui/app_theme.dart';

import 'seasonal_glass_scope.dart';

/// [FilledButton] с регистрацией лупы для сезонных снежинок.
class AppFilledButton extends StatelessWidget {
  const AppFilledButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.clipBehavior = Clip.none,
  });

  final VoidCallback? onPressed;
  final Widget child;
  final ButtonStyle? style;
  final FocusNode? focusNode;
  final bool autofocus;
  final Clip clipBehavior;

  @override
  Widget build(BuildContext context) {
    return SeasonalGlassReporter(
      magnify: true,
      fillColor: AppColors.buttonFill,
      child: FilledButton(
        style: style,
        onPressed: onPressed,
        focusNode: focusNode,
        autofocus: autofocus,
        clipBehavior: clipBehavior,
        child: child,
      ),
    );
  }
}