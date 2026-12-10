import 'package:flutter/foundation.dart';
import 'package:multigames_client/core/offline_disk_cache.dart';
import 'package:multigames_client/shop/shop_repository.dart';

/// Один экземпляр предмета списан — остальной инвентарь без изменений.
@visibleForTesting
List<InventoryItem> inventoryAfterConsumingOne(
  List<InventoryItem> cached,
  String itemCode,
) {
  final next = <InventoryItem>[];
  for (final it in cached) {
    if (it.code != itemCode) {
      next.add(it);
      continue;
    }
    final qty = it.quantity - 1;
    if (qty > 0) {
      next.add(InventoryItem(
        code: it.code,
        kind: it.kind,
        title: it.title,
        description: it.description,
        payload: it.payload,
        acquiredAt: it.acquiredAt,
        quantity: qty,
        conditionShift: it.conditionShift,
        vintageAt: it.vintageAt,
      ));
    }
  }
  return next;
}

Future<void> saveInventoryAfterConsumingItem(
  String userId,
  List<InventoryItem> cached,
  String itemCode,
) async {
  await OfflineDiskCache.saveInventory(
    userId,
    inventoryAfterConsumingOne(cached, itemCode),
  );
}