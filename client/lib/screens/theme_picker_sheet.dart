import 'package:flutter/material.dart';
import 'package:multigames_client/core/gamepad/gamepad_action.dart';
import 'package:multigames_client/core/gamepad/gamepad_focus_block.dart';
import 'package:multigames_client/core/gamepad/gamepad_scope.dart';
import 'package:multigames_client/core/gamepad/gamepad_scroll_pager.dart';
import 'package:multigames_client/core/gamepad/gamepad_ui.dart';
import 'package:multigames_client/l10n/l10n.dart';
import 'package:multigames_client/ui/app_theme.dart';
import 'package:multigames_client/ui/responsive.dart';
import 'package:multigames_client/ui/widgets/ui_kit.dart';

String appThemeTitle(AppLocalizations l10n, AppThemeId id) {
  switch (id) {
    case AppThemeId.light:
      return l10n.settingsThemeLight;
    case AppThemeId.dusk:
      return l10n.settingsThemeDusk;
    case AppThemeId.night:
      return l10n.settingsThemeNight;
  }
}

String appThemeHint(AppLocalizations l10n, AppThemeId id) {
  switch (id) {
    case AppThemeId.light:
      return l10n.settingsThemeLightHint;
    case AppThemeId.dusk:
      return l10n.settingsThemeDuskHint;
    case AppThemeId.night:
      return l10n.settingsThemeNightHint;
  }
}

/// Выбор оформления. Карточки — из UI-кита, ширина через isNarrow / isWide.
class ThemePickerSheet extends StatelessWidget {
  const ThemePickerSheet({super.key, required this.selected});

  final AppThemeId selected;

  void _close(BuildContext context, [AppThemeId? value]) {
    final nav = Navigator.of(context);
    if (nav.canPop()) nav.pop(value);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final narrow = isNarrow(context);
    final wide = isWide(context);
    final screen = MediaQuery.sizeOf(context);
    final compact = screen.width < 380;
    final padding = compact ? 12.0 : (narrow ? 16.0 : 24.0);
    final height = wide ? screen.height * 0.55 : screen.height * 0.85;

    Widget tile(AppThemeId id) {
      final palette = AppPalettes.byId(id);
      final checked = id == selected;
      return GamepadFocusBlock(
        key: ValueKey('theme-${id.name}'),
        radius: AppRadius.card,
        onActivate: () => _close(context, id),
        child: ContentCard(
          title: appThemeTitle(l10n, id),
          subtitle: appThemeHint(l10n, id),
          onTap: () => _close(context, id),
          trailing: checked
              ? [
                  Icon(Icons.check_rounded, color: palette.accentStart),
                ]
              : null,
          child: _ThemeSwatch(palette: palette),
        ),
      );
    }

    const themes = AppThemeId.values;
    final choices = wide
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < themes.length; i++) ...[
                if (i > 0) const SizedBox(width: 12),
                Expanded(child: tile(themes[i])),
              ],
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < themes.length; i++) ...[
                if (i > 0) const SizedBox(height: 12),
                tile(themes[i]),
              ],
            ],
          );

    return GamepadScope(
      exclusive: true,
      onAction: (action) {
        if (action == GamepadAction.cancel) {
          _close(context);
          return true;
        }
        if (action == GamepadAction.confirm || action.isDirection) {
          return handleGamepadUiAction(context, action);
        }
        if (action.isScroll) {
          return scrollGamepadByPage(
            action == GamepadAction.scrollUp ||
                    action == GamepadAction.scrollLeft
                ? -1
                : 1,
            context: context,
          );
        }
        return true;
      },
      child: GamepadNavGroup(
        name: 'settings-theme-picker',
        exclusive: true,
        child: SafeArea(
          child: SizedBox(
            height: height,
            width: double.infinity,
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: wide ? 920 : 520),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ColoredBox(
                      color: AppColors.surfaceCard,
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(padding, 16, padding, 12),
                        child: Text(
                          l10n.settingsThemeTitle,
                          style:
                              Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                        ),
                      ),
                    ),
                    Divider(height: 1, color: AppColors.accentSoft),
                    Expanded(
                      child: GamepadScrollPager(
                        builder: (context, controller) {
                          return ListView(
                            key: const ValueKey('settings-theme-list'),
                            controller: controller,
                            clipBehavior: Clip.hardEdge,
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: EdgeInsets.fromLTRB(
                              padding,
                              12,
                              padding,
                              padding,
                            ),
                            children: [
                              choices,
                              const SizedBox(height: 16),
                              GamepadFocusBlock(
                                key: const ValueKey('settings-theme-close'),
                                radius: AppRadius.button,
                                onActivate: () => _close(context),
                                child: FramedButton(
                                  label: l10n.commonClose,
                                  expanded: true,
                                  onPressed: () => _close(context),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ThemeSwatch extends StatelessWidget {
  const _ThemeSwatch({required this.palette});

  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        height: 28,
        child: Row(
          children: [
            Expanded(child: ColoredBox(color: palette.surfaceUnified)),
            Expanded(child: ColoredBox(color: palette.surfaceCard)),
            Expanded(child: ColoredBox(color: palette.accentStart)),
          ],
        ),
      ),
    );
  }
}
