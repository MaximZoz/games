import 'package:flutter/material.dart';
import 'package:multigames_client/ui/app_theme.dart';
import 'package:multigames_ui/widgets/app_sheet.dart' as ui;

import 'app_icon_button.dart';

export 'package:multigames_ui/widgets/app_sheet.dart' show showAppSheet;

/// Нижняя шторка с крестиком через [AppIconButton] (лупа для снежинок).
class AppSheet extends StatelessWidget {
  const AppSheet({
    super.key,
    required this.title,
    required this.closeTooltip,
    required this.onClose,
    required this.child,
    this.closeButton,
    this.closeKey,
    this.heightFactor = 0.75,
    this.maxWidth,
  });

  final String title;
  final String closeTooltip;
  final VoidCallback onClose;
  final Widget child;
  final Widget? closeButton;
  final Key? closeKey;
  final double heightFactor;
  final double? maxWidth;

  /// Ширина рамки как у [AppButton] / текстовой кнопки с градиентом.
  static const double borderWidth = ui.AppSheet.borderWidth;

  @override
  Widget build(BuildContext context) {
    return ui.AppSheet(
      title: title,
      closeTooltip: closeTooltip,
      onClose: onClose,
      heightFactor: heightFactor,
      maxWidth: maxWidth,
      closeKey: closeKey,
      closeButton: closeButton ??
          AppIconButton(
            key: closeKey,
            tooltip: closeTooltip,
            onPressed: onClose,
            fillColor: Colors.transparent,
            icon: Icon(Icons.close_rounded, color: AppColors.textPrimary),
          ),
      child: child,
    );
  }
}