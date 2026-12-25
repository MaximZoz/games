import 'package:flutter/material.dart';
import 'package:multigames_client/ui/app_theme.dart';

import 'seasonal_glass_scope.dart';

enum _AppFilledButtonKind { plain, icon, tonalIcon }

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
  })  : _kind = _AppFilledButtonKind.plain,
        icon = null,
        label = null;

  const AppFilledButton.icon({
    super.key,
    required this.onPressed,
    required Widget this.icon,
    required Widget this.label,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.clipBehavior = Clip.none,
  })  : _kind = _AppFilledButtonKind.icon,
        child = null;

  const AppFilledButton.tonalIcon({
    super.key,
    required this.onPressed,
    required Widget this.icon,
    required Widget this.label,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.clipBehavior = Clip.none,
  })  : _kind = _AppFilledButtonKind.tonalIcon,
        child = null;

  final _AppFilledButtonKind _kind;
  final VoidCallback? onPressed;
  final Widget? child;
  final Widget? icon;
  final Widget? label;
  final ButtonStyle? style;
  final FocusNode? focusNode;
  final bool autofocus;
  final Clip clipBehavior;

  @override
  Widget build(BuildContext context) {
    final button = switch (_kind) {
      _AppFilledButtonKind.plain => FilledButton(
          style: style,
          onPressed: onPressed,
          focusNode: focusNode,
          autofocus: autofocus,
          clipBehavior: clipBehavior,
          child: child!,
        ),
      _AppFilledButtonKind.icon => FilledButton.icon(
          style: style,
          onPressed: onPressed,
          focusNode: focusNode,
          autofocus: autofocus,
          clipBehavior: clipBehavior,
          icon: icon!,
          label: label!,
        ),
      _AppFilledButtonKind.tonalIcon => FilledButton.tonalIcon(
          style: style,
          onPressed: onPressed,
          focusNode: focusNode,
          autofocus: autofocus,
          clipBehavior: clipBehavior,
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