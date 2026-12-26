import 'package:flutter/material.dart';

import '../layout/responsive.dart';
import '../theme/app_theme.dart';
import 'gradient_border.dart';

/// Нижняя шторка с той же рамкой, что у кнопок: живой градиент и радиус кнопки.
///
/// Новый экран открывает её через [showAppSheet] и кладёт своё содержимое
/// в [child]. Заголовок и подпись крестика передаёт вызывающий экран.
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

  /// Своя кнопка закрытия, например с обёрткой фокуса. Иначе обычный крестик.
  final Widget? closeButton;
  final Key? closeKey;

  /// Доля высоты экрана. Язык и тема держат одну и ту же высоту.
  final double heightFactor;

  /// На широком экране шторка не растягивается на всю ширину.
  final double? maxWidth;

  /// Ширина рамки как у [AppButton] / текстовой кнопки с градиентом.
  static const double borderWidth = 1.6;

  @override
  Widget build(BuildContext context) {
    dependOnAppTheme(context);
    final media = MediaQuery.of(context);
    final narrow = isNarrow(context);
    final wide = isWide(context);
    final inset = narrow ? 12.0 : 16.0;
    final radius = BorderRadius.circular(AppRadius.button);
    final sheetMaxWidth = maxWidth ?? (wide ? 560.0 : double.infinity);
    final close = closeButton ??
        IconButton(
          key: closeKey,
          tooltip: closeTooltip,
          onPressed: onClose,
          icon: Icon(Icons.close_rounded, color: AppColors.textPrimary),
        );

    final framed = GradientBorder(
      borderWidth: borderWidth,
      borderRadius: radius,
      color: AppColors.surfaceCardOpaque,
      expand: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ColoredBox(
            color: AppColors.surfaceCardOpaque,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(narrow ? 16 : 20, 12, 8, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style:
                              Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                        ),
                      ),
                      close,
                    ],
                  ),
                ),
                Divider(height: 1, color: AppColors.accentSoft),
              ],
            ),
          ),
          Expanded(child: child),
        ],
      ),
    );

    final bottomPad = inset + media.padding.bottom;
    final sheetHeight = (media.size.height * heightFactor - bottomPad)
        .clamp(240.0, media.size.height);

    // Align с heightFactor: 1 не растягивает маршрут на весь экран —
    // свободное поле сверху остаётся барьером и закрывает шторку.
    // Поля вокруг рамки тоже закрывают: они внутри этого же обработчика.
    return Align(
      alignment: Alignment.bottomCenter,
      heightFactor: 1,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onClose,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            inset + media.padding.left,
            0,
            inset + media.padding.right,
            bottomPad,
          ),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {},
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: sheetMaxWidth),
              child: SizedBox(
                height: sheetHeight,
                width: double.infinity,
                child: framed,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Текущая открытая [AppSheet]: новая снимает предыдущую и ждёт её закрытия.
Future<dynamic>? _activeAppSheet;

/// Показывает [AppSheet] снизу. Нажатие на свободное поле закрывает шторку.
/// Если шторка уже открыта, предыдущая снимается — панели не копятся стопкой.
Future<T?> showAppSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) async {
  final navigator = Navigator.of(context, rootNavigator: true);
  final previous = _activeAppSheet;
  if (previous != null) {
    Route<dynamic>? top;
    navigator.popUntil((route) {
      top = route;
      return true;
    });
    if (top is ModalBottomSheetRoute && navigator.canPop()) {
      navigator.pop();
      await previous;
    }
    if (identical(_activeAppSheet, previous)) {
      _activeAppSheet = null;
    }
  }
  if (!context.mounted) return null;
  final future = showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    isDismissible: true,
    enableDrag: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    elevation: 0,
    useRootNavigator: true,
    builder: builder,
  );
  _activeAppSheet = future;
  try {
    return await future;
  } finally {
    if (identical(_activeAppSheet, future)) {
      _activeAppSheet = null;
    }
  }
}
