import 'package:flutter/material.dart';
import 'package:multigames_client/ui/app_theme.dart';

import 'seasonal_glass_scope.dart';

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
  });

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
    return SeasonalGlassReporter(
      magnify: true,
      fillColor: fillColor ?? AppColors.surfaceCard,
      child: IconButton(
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
    );
  }
}