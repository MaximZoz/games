import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/core/offline_disk_cache.dart';
import 'package:multigames_client/shop/offline_inventory.dart';
import 'package:multigames_client/shop/shop_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('inventoryAfterConsumingOne уменьшает quantity', () {
    final emoji = InventoryItem(
      code: 'e1',
      kind: 'emoji',
      title: 'x',
      description: '',
      payload: const {'animated_name': 'wave'},
      quantity: 2,
    );
    final next = inventoryAfterConsumingOne([emoji], 'e1');
    expect(next.single.quantity, 1);
  });

  test('saveInventoryAfterConsumingItem пишет кэш', () async {
    SharedPreferences.setMockInitialValues({'app_locale': 'ru'});
    final emoji = InventoryItem(
      code: 'e1',
      kind: 'emoji',
      title: 'x',
      description: '',
      payload: const {'animated_name': 'wave'},
      quantity: 2,
    );
    await OfflineDiskCache.saveInventory('u-1', [emoji]);
    await saveInventoryAfterConsumingItem('u-1', [emoji], 'e1');
    final left = await OfflineDiskCache.loadInventory('u-1');
    expect(left!.single.quantity, 1);
  });
}