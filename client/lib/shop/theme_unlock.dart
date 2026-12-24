import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:multigames_client/auth/auth_provider.dart';
import 'package:multigames_client/auth/auth_repository.dart';
import 'package:multigames_client/shop/shop_provider.dart';
import 'package:multigames_client/shop/shop_repository.dart';

/// Код платной темы в магазине. Это не рамка `frame_neon`.
const neonThemeItemCode = 'theme_neon';

/// Цена темы «Неон» в бронзе. Рамки для ориентира: 50, 5000 и 500000.
const neonThemePriceBronze = 25000;

const neonThemeOwnedPrefsKey = 'theme_neon_owned';

bool inventoryOwnsNeon(Iterable<InventoryItem>? items) {
  if (items == null) return false;
  for (final item in items) {
    if (item.code == neonThemeItemCode && item.quantity > 0) return true;
  }
  return false;
}

bool catalogOwnsNeon(Iterable<ShopItem>? items) {
  if (items == null) return false;
  for (final item in items) {
    if (item.code == neonThemeItemCode && item.owned) return true;
  }
  return false;
}

ShopItem? neonThemeShopItem(Iterable<ShopItem>? items) {
  if (items == null) return null;
  for (final item in items) {
    if (item.code == neonThemeItemCode) return item;
  }
  return null;
}

bool _asyncUnresolved<T>(AsyncValue<T> value) =>
    value.isLoading || value.isRefreshing || !value.hasValue;

/// `true` / `false`, только когда покупку уже можно проверить.
/// Пока сессия грузится, инвентарь отдаёт пустой список — это не «не куплено».
bool? neonOwnedFromSources({
  required AsyncValue<AuthUser?> auth,
  required AsyncValue<List<InventoryItem>> inventory,
  required AsyncValue<List<ShopItem>> catalog,
}) {
  if (inventoryOwnsNeon(inventory.valueOrNull) ||
      catalogOwnsNeon(catalog.valueOrNull)) {
    return true;
  }
  if (auth.isLoading) return null;
  if (auth.valueOrNull == null) {
    if (auth.hasError) return null;
    return false;
  }
  if (_asyncUnresolved(inventory) || _asyncUnresolved(catalog)) {
    return null;
  }
  return false;
}

/// Куплена ли тема «Неон» на аккаунте (инвентарь или каталог магазина).
final neonThemeOwnedProvider = Provider<bool>((ref) {
  final known = neonOwnedFromSources(
    auth: ref.watch(authStateProvider),
    inventory: ref.watch(inventoryListProvider),
    catalog: ref.watch(shopCatalogProvider),
  );
  return known ?? false;
});
