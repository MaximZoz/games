import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/core/graphics_quality.dart';
import 'package:multigames_client/core/settings_provider.dart';
import 'package:multigames_client/ui/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    debugAutoSimplifiedGraphics = true;
    AppGraphicsBinding.debugReset();
  });

  tearDown(() {
    debugAutoSimplifiedGraphics = true;
    AppGraphicsBinding.debugReset();
  });

  test('автоупрощение при малой памяти, веб сезон не блокирует', () {
    expect(autoSimplifiedGraphics(isWeb: true, ramMegabytes: 8192), isFalse);
    expect(autoSimplifiedGraphics(isWeb: false, ramMegabytes: 2048), isTrue);
    expect(autoSimplifiedGraphics(isWeb: false, ramMegabytes: 8192), isFalse);
  });

  test('ручной пункт упрощённой графики по умолчанию выключен', () async {
    final notifier = PrefBoolNotifier(
      'simplified_graphics_enabled',
      defaultValue: false,
    );
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(notifier.state, isFalse);
  });

  test('сезонное стекло выключается вместе с упрощённой графикой', () {
    syncAppGraphicsBinding(seasonalEnabled: true, simplified: false);
    expect(AppGraphicsBinding.seasonalGlass, isTrue);
    syncAppGraphicsBinding(seasonalEnabled: true, simplified: true);
    expect(AppGraphicsBinding.seasonalGlass, isFalse);
    expect(AppGraphicsBinding.simplified, isTrue);
    syncAppGraphicsBinding(seasonalEnabled: false, simplified: false);
    expect(AppGraphicsBinding.seasonalGlass, isFalse);
  });

  test('упрощённая графика по умолчанию выключена и сезон доступен', () async {
    final notifier = SimplifiedGraphicsPreferenceNotifier();
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(notifier.state, isFalse);
  });
}
