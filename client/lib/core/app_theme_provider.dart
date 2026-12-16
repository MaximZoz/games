import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multigames_client/ui/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

const appThemePrefsKey = 'app_theme_id';

/// Выбранное оформление. Хранится на устройстве, как звук и вибрация.
final appThemeIdProvider =
    StateNotifierProvider<AppThemeNotifier, AppThemeId>((ref) {
  return AppThemeNotifier();
});

class AppThemeNotifier extends StateNotifier<AppThemeId> {
  AppThemeNotifier() : super(AppThemeId.light) {
    _publish(AppThemeId.light);
    _load();
  }

  int _rev = 0;

  Future<void> _load() async {
    final rev = _rev;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (rev != _rev) return;
      final id = AppThemeId.fromStorage(prefs.getString(appThemePrefsKey));
      _publish(id);
      if (id != state) state = id;
    } catch (_) {}
  }

  Future<void> set(AppThemeId id) async {
    _rev++;
    _publish(id);
    if (state != id) state = id;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(appThemePrefsKey, id.storageKey);
    } catch (_) {}
  }

  void _publish(AppThemeId id) {
    final palette = AppPalettes.byId(id);
    AppThemeBinding.apply(palette);
    SystemChrome.setSystemUIOverlayStyle(AppOverlays.forPalette(palette));
  }
}
