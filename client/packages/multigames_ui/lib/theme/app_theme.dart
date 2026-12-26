import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Оформление приложения. Светлая — текущий вид, две тёмные отличаются фоном.
/// «Неон» — платная киберпанк-палитра со своим акцентом.
enum AppThemeId {
  light,
  dusk,
  night,
  neon;

  String get storageKey => name;

  /// Платная тема: без покупки на аккаунте её нельзя включить.
  bool get isPaid => this == AppThemeId.neon;

  static AppThemeId fromStorage(String? raw) {
    switch (raw?.trim()) {
      case 'dusk':
        return AppThemeId.dusk;
      case 'night':
        return AppThemeId.night;
      case 'neon':
        return AppThemeId.neon;
      default:
        return AppThemeId.light;
    }
  }
}

/// Набор цветов одного оформления.
///
/// У светлой, сумерек и ночи акцент индиго общий: им рисуются крестики,
/// рамки хода и рубашки фишек. У «Неон» акцент свой — циан и маджента.
/// Меняются фон, карточки, текст, рамка кнопок, стол и доска.
class AppPalette {
  const AppPalette({
    required this.id,
    required this.brightness,
    required this.surfaceUnified,
    required this.surfaceCard,
    required this.textPrimary,
    required this.textSecondary,
    required this.accentStart,
    required this.accentEnd,
    required this.accentSoft,
    required this.danger,
    required this.success,
    required this.navPill,
    required this.buttonBorder,
    required this.onAccent,
    required this.shimmerColors,
    required this.borderCycle,
  });

  final AppThemeId id;
  final Brightness brightness;
  final Color surfaceUnified;
  final Color surfaceCard;
  final Color textPrimary;
  final Color textSecondary;
  final Color accentStart;
  final Color accentEnd;
  final Color accentSoft;
  final Color danger;
  final Color success;
  final Color navPill;
  final Color buttonBorder;
  final Color onAccent;
  final List<Color> shimmerColors;
  final List<Color> borderCycle;

  /// Кнопки залиты тем же цветом, что фон страницы.
  Color get buttonFill => surfaceUnified;

  /// Кнопки залиты тем же цветом, что фон страницы (непрозрачно).
  Color get buttonFillOpaque => surfaceUnified;

  /// Полупрозрачная заливка кнопок для сезонной лупы.
  Color get buttonFillTranslucent => surfaceUnified.withValues(
      alpha: brightness == Brightness.light ? 0.52 : 0.48);

  /// Тонкая обводка пузырей и чипов: на тёмном фоне чёрная линия не видна.
  Color get hairline => brightness == Brightness.dark
      ? textSecondary.withValues(alpha: 0.28)
      : const Color(0x14000000);

  /// Тонкая сетка и линии сканирования — только у киберпанк-темы.
  bool get scanlines => id == AppThemeId.neon;

  /// Едва заметный тон внутри карточки: рамка читается, градиент внутрь не заливается.
  Color get surfaceCardTranslucent => surfaceCard.withValues(
      alpha: brightness == Brightness.light ? 0.10 : 0.12);

  /// Непрозрачная заливка карточки (рамки аватара и т.п.).
  Color get surfaceCardOpaque => surfaceCard;
}

/// Упрощённая графика и сезонные эффекты. Ставит оболочка до перестроения дерева.
class AppGraphicsBinding {
  AppGraphicsBinding._();

  /// Без частиц, лупы, блика кнопок и анимации рамки.
  static bool simplified = false;

  /// Сезонный фон включён в настройках.
  static bool seasonalEffects = false;

  /// Лупа и регистрация стекла нужны только при живых сезонных эффектах.
  static bool get seasonalGlass => seasonalEffects && !simplified;

  @visibleForTesting
  static void debugReset() {
    simplified = false;
    seasonalEffects = false;
  }
}

/// Подписка на [Theme]: статические [AppColors] сами кадр не перестраивают.
void dependOnAppTheme(BuildContext context) {
  Theme.of(context);
}

/// Перестраивает всё поддерево при смене темы.
///
/// Экраны читают [AppColors] без [Theme.of], а фон страницы часто висит
/// в уже открытом route. Без полного прохода карточки успевают стать
/// тёмными, а фон остаётся от прошлого оформления.
class AppThemeRebuildScope extends StatefulWidget {
  const AppThemeRebuildScope({
    super.key,
    required this.themeId,
    required this.child,
  });

  final Object themeId;
  final Widget child;

  @override
  State<AppThemeRebuildScope> createState() => _AppThemeRebuildScopeState();
}

class _AppThemeRebuildScopeState extends State<AppThemeRebuildScope> {
  @override
  void didUpdateWidget(covariant AppThemeRebuildScope oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.themeId != widget.themeId) {
      _rebuildSubtree();
    }
  }

  void _rebuildSubtree() {
    void rebuild(Element element) {
      element.markNeedsBuild();
      element.visitChildren(rebuild);
    }

    (context as Element).visitChildren(rebuild);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Готовые палитры. Светлая повторяет прежние константы один в один.
class AppPalettes {
  AppPalettes._();

  /// Константы светлой темы. Их можно брать в `const`: поле палитры — нет.
  static const Color lightSurfaceUnified = Color(0xFFE8ECF4);
  static const Color lightSurfaceCard = Color(0xFFFFFFFF);
  static const Color lightTextPrimary = Color(0xFF000000);
  static const Color lightTextSecondary = Color(0xFF333333);
  static const Color lightAccentStart = Color(0xFF6366F1);
  static const Color lightAccentEnd = Color(0xFF8B5CF6);
  static const Color lightAccentSoft = Color(0xFFE0E7FF);
  static const Color lightDanger = Color(0xFFE53935);
  static const Color lightSuccess = Color(0xFF2E7D32);
  static const Color lightNavPill = Color(0x296366F1);
  static const Color lightButtonBorder = Color(0xFFB3B3E6);
  static const Color lightOnAccent = Color(0xFFFFFFFF);
  static const List<Color> lightShimmerColors = [
    Color(0xFFE8ECF4),
    Color(0xFFE0E7FF),
    Color(0xFFDDE5F4),
    Color(0xFFEDE9FE),
    Color(0xFFE8ECF4),
  ];
  static const List<Color> lightBorderCycle = [
    Color(0xFF4F46E5),
    Color(0xFF7C3AED),
    Color(0xFF2563EB),
    Color(0xFF4F46E5),
  ];

  static const light = AppPalette(
    id: AppThemeId.light,
    brightness: Brightness.light,
    surfaceUnified: lightSurfaceUnified,
    surfaceCard: lightSurfaceCard,
    textPrimary: lightTextPrimary,
    textSecondary: lightTextSecondary,
    accentStart: lightAccentStart,
    accentEnd: lightAccentEnd,
    accentSoft: lightAccentSoft,
    danger: lightDanger,
    success: lightSuccess,
    navPill: lightNavPill,
    buttonBorder: lightButtonBorder,
    onAccent: lightOnAccent,
    shimmerColors: lightShimmerColors,
    borderCycle: lightBorderCycle,
  );

  /// Тёплый тёмный фон, кремовые подписи, персиковая рамка кнопок.
  static const dusk = AppPalette(
    id: AppThemeId.dusk,
    brightness: Brightness.dark,
    surfaceUnified: Color(0xFF241E2A),
    surfaceCard: Color(0xFF3C3144),
    textPrimary: Color(0xFFFFF6EE),
    textSecondary: Color(0xFFE4D4C6),
    accentStart: Color(0xFF6366F1),
    accentEnd: Color(0xFF8B5CF6),
    accentSoft: Color(0xFF5C4A68),
    danger: Color(0xFFFFAB91),
    success: Color(0xFF81C784),
    navPill: Color(0x40E8B48A),
    buttonBorder: Color(0xFFD7B59A),
    onAccent: Color(0xFFFFFFFF),
    shimmerColors: [
      Color(0xFF241E2A),
      Color(0xFF322436),
      Color(0xFF2A2232),
      Color(0xFF3A2834),
      Color(0xFF241E2A),
    ],
    borderCycle: [
      Color(0xFFD7B59A),
      Color(0xFFC4B5FD),
      Color(0xFFE8C4A8),
      Color(0xFFD7B59A),
    ],
  );

  /// Холодный тёмный фон и светлый текст. Акцент тот же индиго.
  static const night = AppPalette(
    id: AppThemeId.night,
    brightness: Brightness.dark,
    surfaceUnified: Color(0xFF141722),
    surfaceCard: Color(0xFF272D40),
    textPrimary: Color(0xFFF4F6FB),
    textSecondary: Color(0xFFC5CBDC),
    accentStart: Color(0xFF6366F1),
    accentEnd: Color(0xFF8B5CF6),
    accentSoft: Color(0xFF3A4266),
    danger: Color(0xFFFF8A80),
    success: Color(0xFF69F0AE),
    navPill: Color(0x406366F1),
    buttonBorder: Color(0xFF8E96D8),
    onAccent: Color(0xFFFFFFFF),
    shimmerColors: [
      Color(0xFF141722),
      Color(0xFF1C2438),
      Color(0xFF181C2E),
      Color(0xFF241C34),
      Color(0xFF141722),
    ],
    borderCycle: [
      Color(0xFFA5B4FC),
      Color(0xFFC4B5FD),
      Color(0xFF93C5FD),
      Color(0xFFA5B4FC),
    ],
  );

  /// Почти чёрный фон, неоновый циан и маджента. Не оттенок «Ночи».
  static const neon = AppPalette(
    id: AppThemeId.neon,
    brightness: Brightness.dark,
    surfaceUnified: Color(0xFF07080D),
    surfaceCard: Color(0xFF1A2230),
    textPrimary: Color(0xFFE7FBFF),
    textSecondary: Color(0xFF9AD4DE),
    accentStart: Color(0xFF00F0FF),
    accentEnd: Color(0xFFFF2BD6),
    accentSoft: Color(0xFF1A2A36),
    danger: Color(0xFFFF4D6D),
    success: Color(0xFF39FF14),
    navPill: Color(0x4000F0FF),
    buttonBorder: Color(0xFF00E5FF),
    onAccent: Color(0xFF07080D),
    shimmerColors: [
      Color(0xFF07080D),
      Color(0xFF0C1A22),
      Color(0xFF101018),
      Color(0xFF1A1020),
      Color(0xFF07080D),
    ],
    borderCycle: [
      Color(0xFF00F0FF),
      Color(0xFFFF2BD6),
      Color(0xFF7A5CFF),
      Color(0xFF00F0FF),
    ],
  );

  static const all = <AppPalette>[light, dusk, night, neon];

  static AppPalette byId(AppThemeId id) {
    switch (id) {
      case AppThemeId.light:
        return light;
      case AppThemeId.dusk:
        return dusk;
      case AppThemeId.night:
        return night;
      case AppThemeId.neon:
        return neon;
    }
  }
}

/// Текущая палитра. Её ставит провайдер настроек до перестроения дерева.
class AppThemeBinding {
  AppThemeBinding._();

  static AppPalette current = AppPalettes.light;

  static void apply(AppPalette palette) {
    current = palette;
  }

  @visibleForTesting
  static void debugReset() => apply(AppPalettes.light);
}

/// Цвета экрана. Читают текущую палитру, поэтому в `const` их брать нельзя.
class AppColors {
  AppColors._();

  static AppPalette get _palette => AppThemeBinding.current;

  static Color get surfaceUnified => _palette.surfaceUnified;

  /// Заливка карточек в UI — полупрозрачная, как витрина коллекций.
  static Color get surfaceCard => _palette.surfaceCardTranslucent;
  static Color get surfaceCardTranslucent => _palette.surfaceCardTranslucent;
  static Color get surfaceCardOpaque => _palette.surfaceCardOpaque;
  static Color get buttonFillTranslucent => _palette.buttonFillTranslucent;
  static Color get buttonFillOpaque => _palette.buttonFillOpaque;
  static Color get textPrimary => _palette.textPrimary;
  static Color get textSecondary => _palette.textSecondary;
  static Color get accentStart => _palette.accentStart;
  static Color get accentEnd => _palette.accentEnd;
  static Color get accentSoft => _palette.accentSoft;
  static Color get danger => _palette.danger;
  static Color get success => _palette.success;
  static Color get navPill => _palette.navPill;
  static Color get buttonFill => _palette.buttonFill;
  static Color get buttonBorder => _palette.buttonBorder;
  static Color get hairline => _palette.hairline;
  static List<Color> get shimmerColors => _palette.shimmerColors;
  static List<Color> get borderCycle => _palette.borderCycle;
}

/// Единый вид текстовых кнопок: фон приложения, рамка темы, цвет текста темы.
class AppButtonStyles {
  AppButtonStyles._();

  static TextStyle get label => TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: AppColors.textPrimary,
        decoration: TextDecoration.none,
      );

  static RoundedRectangleBorder shape([double radius = AppRadius.button]) =>
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius));

  static ButtonStyle of({
    EdgeInsetsGeometry? padding,
    Size? minimumSize,
    Size? maximumSize,
    OutlinedBorder? shape,
    VisualDensity? visualDensity,
    MaterialTapTargetSize? tapTargetSize,
    AlignmentGeometry? alignment,
    TextStyle? textStyle,
    Color? foregroundColor,
    double? radius,
  }) {
    final fg = foregroundColor ?? AppColors.textPrimary;
    return ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return AppColors.buttonFill.withValues(alpha: 0.65);
        }
        return AppColors.buttonFill;
      }),
      foregroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return fg.withValues(alpha: 0.45);
        }
        return fg;
      }),
      overlayColor: WidgetStatePropertyAll(
        AppColors.buttonBorder.withValues(alpha: 0.18),
      ),
      elevation: const WidgetStatePropertyAll(0),
      shadowColor: const WidgetStatePropertyAll(Colors.transparent),
      surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
      padding: WidgetStatePropertyAll(
        padding ?? const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      ),
      minimumSize:
          minimumSize == null ? null : WidgetStatePropertyAll(minimumSize),
      maximumSize:
          maximumSize == null ? null : WidgetStatePropertyAll(maximumSize),
      visualDensity: visualDensity,
      tapTargetSize: tapTargetSize,
      alignment: alignment,
      textStyle: WidgetStatePropertyAll(textStyle ?? label),
      iconColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return fg.withValues(alpha: 0.45);
        }
        return fg;
      }),
      side: WidgetStatePropertyAll(
        BorderSide(color: AppColors.buttonBorder),
      ),
      shape: WidgetStatePropertyAll(
        shape ?? AppButtonStyles.shape(radius ?? AppRadius.button),
      ),
    );
  }
}

/// Градиенты (для анимированного бордера и т.п.).
class AppGradients {
  AppGradients._();

  /// Градиент рамки: цвета темы едут по контуру при росте [t].
  static SweepGradient borderSweep(double t, {double opacity = 1}) {
    final raw = AppColors.borderCycle;
    final fade = opacity.clamp(0.0, 1.0);
    final colors = <Color>[
      for (final color in raw) color.withValues(alpha: color.a * fade),
    ];
    if (colors.isEmpty) {
      colors.addAll([
        AppColors.accentStart.withValues(alpha: fade),
        AppColors.accentEnd.withValues(alpha: fade),
        AppColors.accentStart.withValues(alpha: fade),
      ]);
    } else if (colors.first != colors.last) {
      colors.add(colors.first);
    }
    return SweepGradient(
      colors: colors,
      transform: GradientRotation(t * 2 * math.pi),
    );
  }

  static Gradient borderAt(double t) => borderSweep(t);

  /// Рамка текстовых кнопок следует акценту текущей темы.
  static LinearGradient get buttonBorder {
    final palette = AppThemeBinding.current;
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        palette.accentStart,
        palette.accentEnd,
        palette.borderCycle[2],
        palette.accentStart,
      ],
      stops: const [0.0, 0.38, 0.72, 1.0],
    );
  }
}

/// Радиусы и отступы.
class AppRadius {
  AppRadius._();

  static const double card = 20;
  static const double input = 12;
  static const double button = 14;
  static const double badge = 8;
}

/// Отступы.
class AppSpacing {
  AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
}

/// Статус-бар / навигация Android: тот же цвет, что фон (без серого scrim).
class AppOverlays {
  AppOverlays._();

  static SystemUiOverlayStyle get systemUi =>
      forPalette(AppThemeBinding.current);

  static SystemUiOverlayStyle forPalette(AppPalette palette) {
    final darkBg = palette.brightness == Brightness.dark;
    final icons = darkBg ? Brightness.light : Brightness.dark;
    return SystemUiOverlayStyle(
      statusBarColor: palette.surfaceUnified,
      statusBarIconBrightness: icons,
      statusBarBrightness: darkBg ? Brightness.dark : Brightness.light,
      systemStatusBarContrastEnforced: false,
      systemNavigationBarColor: palette.surfaceUnified,
      systemNavigationBarIconBrightness: icons,
      systemNavigationBarContrastEnforced: false,
      systemNavigationBarDividerColor: palette.surfaceUnified,
    );
  }
}

/// Длительности анимаций.
class AppDurations {
  AppDurations._();

  static const Duration short = Duration(milliseconds: 200);
  static const Duration medium = Duration(milliseconds: 350);
  static const Duration long = Duration(milliseconds: 500);
}

/// Непрозрачный корень экрана.
///
/// На Android Impeller + прозрачный Scaffold / IndexedStack на кадр-два
/// показывает предыдущий route: Flutter уже снял старый слой, а новый ещё
/// не закрыл поверхность. Корень каждой страницы должен быть opaque.
/// Нативный `android:windowBackground` остаётся светлым `#E8ECF4` — это
/// цвет до первого кадра. Дальше фон берётся из выбранной темы.
class AppOpaqueSurface extends StatelessWidget {
  const AppOpaqueSurface({
    super.key,
    required this.child,
    this.transparent = false,
  });

  final Widget child;

  /// Прозрачный корень — сезонный слой из оболочки виден сквозь экран.
  final bool transparent;

  @override
  Widget build(BuildContext context) {
    dependOnAppTheme(context);
    return ColoredBox(
      color: transparent ? Colors.transparent : AppColors.surfaceUnified,
      child: child,
    );
  }
}

TextTheme _textThemeNoUnderline(TextTheme base, Color color) {
  TextStyle noUnderline(TextStyle? style) =>
      (style ?? const TextStyle()).copyWith(decoration: TextDecoration.none);
  return TextTheme(
    displayLarge: noUnderline(base.displayLarge),
    displayMedium: noUnderline(base.displayMedium),
    displaySmall: noUnderline(base.displaySmall),
    headlineLarge: noUnderline(base.headlineLarge),
    headlineMedium: noUnderline(base.headlineMedium),
    headlineSmall: noUnderline(base.headlineSmall),
    titleLarge: noUnderline(base.titleLarge),
    titleMedium: noUnderline(base.titleMedium),
    titleSmall: noUnderline(base.titleSmall),
    bodyLarge: noUnderline(base.bodyLarge),
    bodyMedium: noUnderline(base.bodyMedium),
    bodySmall: noUnderline(base.bodySmall),
    labelLarge: noUnderline(base.labelLarge),
    labelMedium: noUnderline(base.labelMedium),
    labelSmall: noUnderline(base.labelSmall),
  ).apply(bodyColor: color, displayColor: color);
}

/// Тема Material. Светлая собирается так же, как раньше; тёмные задают
/// `Brightness.dark`, чтобы системные контролы не остались чёрными.
/// У «Неон» `onPrimary` тёмный: циан слишком светлый для белой подписи.
ThemeData buildAppTheme(AppPalette palette) {
  AppThemeBinding.apply(palette);
  final baseText = palette.brightness == Brightness.dark
      ? ThemeData.dark().textTheme
      : ThemeData.light().textTheme;
  var scheme = ColorScheme.fromSeed(
    seedColor: palette.accentStart,
    brightness: palette.brightness,
    primary: palette.accentStart,
    surface: palette.surfaceUnified,
    surfaceTint: Colors.transparent,
  );
  if (palette.brightness == Brightness.dark) {
    scheme = scheme.copyWith(
      onSurface: palette.textPrimary,
      onPrimary: palette.onAccent,
      error: palette.danger,
    );
  }
  return ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    canvasColor: palette.surfaceUnified,
    applyElevationOverlayColor: false,
    scaffoldBackgroundColor: palette.surfaceUnified,
    // ZoomPageTransitions (дефолт Android) на кадр рисует предыдущий route.
    // CupertinoPageTransitionsBuilder() не const на Flutter 3.44 / dart2js.
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
        TargetPlatform.iOS: FadeUpwardsPageTransitionsBuilder(),
        TargetPlatform.macOS: FadeUpwardsPageTransitionsBuilder(),
        TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
        TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
      },
    ),
    // «Предметы», «Монеты за вход» и все AppBar-заголовки — по центру.
    appBarTheme: AppBarTheme(
      centerTitle: true,
      backgroundColor: Colors.transparent,
      foregroundColor: palette.textPrimary,
      iconTheme: IconThemeData(color: palette.textPrimary),
      elevation: 0,
      scrolledUnderElevation: 0,
      systemOverlayStyle: AppOverlays.forPalette(palette),
    ),
    iconTheme: IconThemeData(color: palette.textPrimary),
    textSelectionTheme: TextSelectionThemeData(
      selectionColor: palette.accentSoft.withValues(alpha: 0.5),
      cursorColor: palette.textPrimary,
      selectionHandleColor: palette.accentStart,
    ),
    textTheme: _textThemeNoUnderline(baseText, palette.textPrimary),
    inputDecorationTheme: InputDecorationTheme(
      filled: false,
      hintStyle: TextStyle(
        color: palette.textSecondary.withValues(alpha: 0.85),
      ),
      labelStyle: TextStyle(color: palette.textSecondary),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.input),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.input),
        borderSide: BorderSide(color: palette.accentSoft),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.input),
        borderSide: BorderSide(color: palette.accentStart, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: palette.surfaceCardOpaque,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: palette.surfaceCardOpaque,
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: palette.surfaceCardOpaque,
      textStyle: TextStyle(color: palette.textPrimary),
    ),
    menuTheme: MenuThemeData(
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(palette.surfaceCardOpaque),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
    ),
    dropdownMenuTheme: DropdownMenuThemeData(
      menuStyle: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(palette.surfaceCardOpaque),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      textStyle: TextStyle(color: palette.textPrimary),
    ),
    filledButtonTheme: FilledButtonThemeData(style: AppButtonStyles.of()),
    outlinedButtonTheme: OutlinedButtonThemeData(style: AppButtonStyles.of()),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: palette.textPrimary),
    ),
    // Непрозрачная карточка и текст темы. Прозрачный фон + onInverseSurface
    // давал белый текст на светлом экране — ошибку входа было не прочитать.
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: palette.surfaceCardOpaque,
      elevation: 6,
      contentTextStyle: TextStyle(
        color: palette.textPrimary,
        fontSize: 14,
        fontWeight: FontWeight.w600,
        decoration: TextDecoration.none,
      ),
      actionTextColor: palette.textPrimary,
      closeIconColor: palette.textPrimary,
    ),
  );
}
