import 'package:flutter_riverpod/flutter_riverpod.dart';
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

/// Куплена ли тема «Неон» на аккаунте (инвентарь или каталог магазина).
final neonThemeOwnedProvider = Provider<bool>((ref) {
  final inventory = ref.watch(inventoryListProvider).valueOrNull;
  final catalog = ref.watch(shopCatalogProvider).valueOrNull;
  return inventoryOwnsNeon(inventory) || catalogOwnsNeon(catalog);
});
