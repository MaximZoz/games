import 'package:flutter/material.dart';
import 'package:multigames_client/ui/app_theme.dart';
import 'package:multigames_ui/widgets/app_button.dart' as ui;

import 'seasonal_glass_scope.dart';

export 'package:multigames_ui/widgets/app_button.dart' show AppButtonStyle;

/// [ui.AppButton] с регистрацией лупы для сезонных снежинок.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.onPressed,
    required this.label,
    this.padding,
    this.style = ui.AppButtonStyle.normal,
    this.isLoading = false,
    this.expanded = false,
    this.animateBorder = true,
  });

  final VoidCallback? onPressed;
  final String label;
  final EdgeInsetsGeometry? padding;
  final ui.AppButtonStyle style;
  final bool isLoading;
  final bool expanded;
  final bool animateBorder;

  @override
  Widget build(BuildContext context) {
    return SeasonalGlassReporter(
      magnify: true,
      fillColor: AppColors.buttonFill,
      child: ui.AppButton(
        onPressed: onPressed,
        label: label,
        padding: padding,
        style: style,
        isLoading: isLoading,
        expanded: expanded,
        animateBorder: animateBorder,
      ),
    );
  }
}