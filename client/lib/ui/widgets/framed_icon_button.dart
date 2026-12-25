import 'package:flutter/material.dart';
import 'package:multigames_client/ui/app_theme.dart';
import 'package:multigames_ui/widgets/framed_icon_button.dart' as ui;

import 'seasonal_glass_scope.dart';

/// [ui.FramedIconButton] с регистрацией лупы для сезонных снежинок.
class FramedIconButton extends StatelessWidget {
  const FramedIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    this.onPressed,
    this.size = 40,
    this.iconSize = 20,
    this.iconColor,
    this.loading = false,
    this.filled = true,
    this.borderWidth = 2,
    this.borderRadius = 12,
    this.borderColor,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final double size;
  final double iconSize;
  final Color? iconColor;
  final bool loading;
  final bool filled;
  final double borderWidth;
  final double borderRadius;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final fill = filled ? AppColors.surfaceCard : Colors.transparent;
    return SeasonalGlassReporter(
      magnify: true,
      fillColor: fill,
      child: ui.FramedIconButton(
        icon: icon,
        tooltip: tooltip,
        onPressed: onPressed,
        size: size,
        iconSize: iconSize,
        iconColor: iconColor,
        loading: loading,
        filled: filled,
        borderWidth: borderWidth,
        borderRadius: borderRadius,
        borderColor: borderColor,
      ),
    );
  }
}