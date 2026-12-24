import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multigames_client/auth/auth_provider.dart';
import 'package:multigames_client/shop/shop_provider.dart';
import 'package:multigames_client/shop/theme_unlock.dart';
import 'package:multigames_client/ui/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

const appThemePrefsKey = 'app_theme_id';

/// Выбранное оформление. Хранится на устройстве, как звук и вибрация.
/// Платная «Неон» включается только если покупка есть на аккаунте.
final appThemeIdProvider =
    StateNotifierProvider<AppThemeNotifier, AppThemeId>((ref) {
  return AppThemeNotifier(ref);
});

class AppThemeNotifier extends StateNotifier<AppThemeId> {
  AppThemeNotifier(this._ref) : super(AppThemeId.light) {
    _publish(AppThemeId.light);
    _load();
    _ref.listen(authStateProvider, (_, __) => _revalidatePaidTheme());
    _ref.listen(inventoryListProvider, (_, __) => _revalidatePaidTheme());
    _ref.listen(shopCatalogProvider, (_, __) => _revalidatePaidTheme());
  }

  final Ref _ref;
  int _rev = 0;
  bool _cachedNeonOwned = false;
  AppThemeId _wanted = AppThemeId.light;

  Future<void> _load() async {
    final rev = _rev;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (rev != _rev) return;
      _cachedNeonOwned = prefs.getBool(neonThemeOwnedPrefsKey) ?? false;
      final id = AppThemeId.fromStorage(prefs.getString(appThemePrefsKey));
      _wanted = id;
      final allowed = _resolve(id);
      _publish(allowed);
      if (allowed != state) state = allowed;
    } catch (_) {}
  }

  Future<void> set(AppThemeId id) async {
    if (!_allowed(id)) return;
    _rev++;
    _wanted = id;
    _publish(id);
    if (state != id) state = id;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(appThemePrefsKey, id.storageKey);
    } catch (_) {}
  }

  void _revalidatePaidTheme() {
    final owned = _neonOwnedNow();
    if (owned != null) {
      _cachedNeonOwned = owned;
      _persistOwned(owned);
    }
    final allowed = _resolve(_wanted);
    if (allowed == state) return;
    _publish(allowed);
    state = allowed;
  }

  AppThemeId _resolve(AppThemeId id) => _allowed(id) ? id : AppThemeId.light;

  /// `true` / `false`, если покупку уже можно проверить по сессии и инвентарю.
  bool? _neonOwnedNow() {
    return neonOwnedFromSources(
      auth: _ref.read(authStateProvider),
      inventory: _ref.read(inventoryListProvider),
      catalog: _ref.read(shopCatalogProvider),
    );
  }

  bool _allowed(AppThemeId id) {
    if (!id.isPaid) return true;
    final owned = _neonOwnedNow();
    if (owned != null) return owned;
    return _cachedNeonOwned;
  }

  Future<void> _persistOwned(bool owned) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(neonThemeOwnedPrefsKey, owned);
    } catch (_) {}
  }

  void _publish(AppThemeId id) {
    final palette = AppPalettes.byId(id);
    AppThemeBinding.apply(palette);
    SystemChrome.setSystemUIOverlayStyle(AppOverlays.forPalette(palette));
  }
}
