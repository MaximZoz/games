import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/auth/auth_provider.dart';
import 'package:multigames_client/auth/auth_repository.dart';
import 'package:multigames_client/core/offline_disk_cache.dart';
import 'package:multigames_client/shop/shop_provider.dart';
import 'package:multigames_client/shop/shop_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Auth extends AuthStateNotifier {
  _Auth(super.ref) {
    state = AsyncValue.data(
      AuthUser(id: 'u-1', email: 'a@b.c', displayName: 'A'),
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('consumeInventoryEmojiLocally уменьшает quantity в кэше', () async {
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

    final container = ProviderContainer(
      overrides: [authStateProvider.overrideWith(_Auth.new)],
    );
    addTearDown(container.dispose);

    await consumeInventoryEmojiLocally(container, emoji);
    final left = await OfflineDiskCache.loadInventory('u-1');
    expect(left, isNotNull);
    expect(left!.single.quantity, 1);
  });
}