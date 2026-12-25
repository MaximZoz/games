import 'package:flutter/material.dart';
import 'package:multigames_client/ui/app_theme.dart';

import 'seasonal_glass_scope.dart';

enum _AppIconButtonKind { standard, filled, outlined }

/// [IconButton] с регистрацией лупы для сезонных снежинок.
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.onPressed,
    required this.icon,
    this.tooltip,
    this.style,
    this.padding,
    this.constraints,
    this.iconSize,
    this.isSelected = false,
    this.selectedIcon,
    this.autofocus = false,
    this.focusNode,
    this.color,
    this.disabledColor,
    this.visualDensity,
    this.fillColor,
  }) : _kind = _AppIconButtonKind.standard;

  const AppIconButton.filled({
    super.key,
    required this.onPressed,
    required this.icon,
    this.tooltip,
    this.style,
    this.padding,
    this.constraints,
    this.iconSize,
    this.isSelected = false,
    this.selectedIcon,
    this.autofocus = false,
    this.focusNode,
    this.color,
    this.disabledColor,
    this.visualDensity,
    this.fillColor,
  }) : _kind = _AppIconButtonKind.filled;

  const AppIconButton.outlined({
    super.key,
    required this.onPressed,
    required this.icon,
    this.tooltip,
    this.style,
    this.padding,
    this.constraints,
    this.iconSize,
    this.isSelected = false,
    this.selectedIcon,
    this.autofocus = false,
    this.focusNode,
    this.color,
    this.disabledColor,
    this.visualDensity,
    this.fillColor,
  }) : _kind = _AppIconButtonKind.outlined;

  final _AppIconButtonKind _kind;
  final VoidCallback? onPressed;
  final Widget icon;
  final Widget? selectedIcon;
  final String? tooltip;
  final ButtonStyle? style;
  final EdgeInsetsGeometry? padding;
  final BoxConstraints? constraints;
  final double? iconSize;
  final bool isSelected;
  final bool autofocus;
  final FocusNode? focusNode;
  final Color? color;
  final Color? disabledColor;
  final VisualDensity? visualDensity;
  final Color? fillColor;

  @override
  Widget build(BuildContext context) {
    final glassFill = fillColor ??
        (_kind == _AppIconButtonKind.filled
            ? AppColors.buttonFill
            : AppColors.surfaceCard);
    final button = switch (_kind) {
      _AppIconButtonKind.standard => IconButton(
          onPressed: onPressed,
          icon: icon,
          selectedIcon: selectedIcon,
          tooltip: tooltip,
          style: style,
          padding: padding,
          constraints: constraints,
          iconSize: iconSize,
          isSelected: isSelected,
          autofocus: autofocus,
          focusNode: focusNode,
          color: color,
          disabledColor: disabledColor,
          visualDensity: visualDensity,
        ),
      _AppIconButtonKind.filled => IconButton.filled(
          onPressed: onPressed,
          icon: icon,
          selectedIcon: selectedIcon,
          tooltip: tooltip,
          style: style,
          padding: padding,
          constraints: constraints,
          iconSize: iconSize,
          isSelected: isSelected,
          autofocus: autofocus,
          focusNode: focusNode,
          color: color,
          disabledColor: disabledColor,
          visualDensity: visualDensity,
        ),
      _AppIconButtonKind.outlined => IconButton.outlined(
          onPressed: onPressed,
          icon: icon,
          selectedIcon: selectedIcon,
          tooltip: tooltip,
          style: style,
          padding: padding,
          constraints: constraints,
          iconSize: iconSize,
          isSelected: isSelected,
          autofocus: autofocus,
          focusNode: focusNode,
          color: color,
          disabledColor: disabledColor,
          visualDensity: visualDensity,
        ),
    };
    return SeasonalGlassReporter(
      magnify: true,
      fillColor: glassFill,
      child: button,
    );
  }
}