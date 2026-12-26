import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/l10n/l10n.dart';
import 'package:multigames_client/screens/settings_screen.dart';
import 'package:multigames_client/ui/app_theme.dart';
import 'package:multigames_client/ui/widgets/app_sheet.dart';
import 'package:multigames_ui/widgets/gradient_border.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AppThemeBinding.debugReset();
  });

  tearDown(AppThemeBinding.debugReset);

  testWidgets('оболочка шторки держит рамку кнопки, крестик и закрытие',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            return Scaffold(
              body: TextButton(
                onPressed: () {
                  showAppSheet<void>(
                    context: context,
                    builder: (ctx) => AppSheet(
                      title: 'Лист',
                      closeTooltip: 'Закрыть',
                      closeKey: const ValueKey('sheet-close'),
                      onClose: () => Navigator.of(ctx).pop(),
                      child: const Text('тело'),
                    ),
                  );
                },
                child: const Text('открыть'),
              ),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('открыть'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(AppSheet), findsOneWidget);
    expect(find.byType(GradientBorder), findsWidgets);
    expect(find.byKey(const ValueKey('sheet-close')), findsOneWidget);
    expect(find.text('тело'), findsOneWidget);

    final border = tester.widget<GradientBorder>(
      find
          .descendant(
            of: find.byType(AppSheet),
            matching: find.byType(GradientBorder),
          )
          .first,
    );
    expect(border.borderWidth, AppSheet.borderWidth);
    expect(border.borderRadius, BorderRadius.circular(AppRadius.button));
    expect(border.animate, isTrue);
    expect(border.color, AppColors.surfaceCardOpaque);
    expect(border.color!.a, 1.0);

    await tester.tap(find.byKey(const ValueKey('sheet-close')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(AppSheet), findsNothing);
  });

  testWidgets('нажатие на свободное поле закрывает шторку', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            return Scaffold(
              body: TextButton(
                onPressed: () {
                  showAppSheet<void>(
                    context: context,
                    builder: (ctx) => AppSheet(
                      title: 'Лист',
                      closeTooltip: 'Закрыть',
                      onClose: () => Navigator.of(ctx).pop(),
                      child: const Text('тело'),
                    ),
                  );
                },
                child: const Text('открыть'),
              ),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('открыть'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('тело'), findsOneWidget);

    await tester.tapAt(const Offset(12, 12));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('тело'), findsNothing);
  });

  testWidgets('язык и тема берут одну оболочку и закрываются крестиком',
      (tester) async {
    await _pumpSettings(tester);

    await tester.tap(find.byKey(const ValueKey('settings-language')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(AppSheet), findsOneWidget);
    expect(
        find.byKey(const ValueKey('settings-language-close')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AppSheet),
        matching: find.byType(GradientBorder),
      ),
      findsWidgets,
    );
    await tester.tap(find.byKey(const ValueKey('settings-language-close')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(AppSheet), findsNothing);

    await tester.tap(find.byKey(const ValueKey('settings-theme')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(AppSheet), findsOneWidget);
    expect(find.byKey(const ValueKey('settings-theme-close')), findsOneWidget);
    expect(find.text('Закрыть'), findsNothing);
    await tester.tapAt(const Offset(8, 8));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const ValueKey('theme-light')), findsNothing);
  });

  testWidgets('на широком экране тема и язык закрываются одинаково',
      (tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _pumpSettings(tester);
    await tester.tap(find.byKey(const ValueKey('settings-theme')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(AppSheet), findsOneWidget);
    expect(find.byKey(const ValueKey('settings-theme-close')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('settings-theme-close')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(AppSheet), findsNothing);

    await tester.tap(find.byKey(const ValueKey('settings-language')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(AppSheet), findsOneWidget);
    await tester.tapAt(const Offset(20, 20));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const ValueKey('lang-system')), findsNothing);
  });

  testWidgets('новая шторка снимает предыдущую и не копится стопкой',
      (tester) async {
    late BuildContext hostContext;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            hostContext = context;
            return Scaffold(
              body: TextButton(
                onPressed: () {
                  showAppSheet<void>(
                    context: context,
                    builder: (ctx) => AppSheet(
                      title: 'Первая',
                      closeTooltip: 'Закрыть',
                      onClose: () => Navigator.of(ctx).pop(),
                      child: const Text('тело первой'),
                    ),
                  );
                },
                child: const Text('открыть первую'),
              ),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('открыть первую'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('тело первой'), findsOneWidget);

    showAppSheet<void>(
      context: hostContext,
      builder: (ctx) => AppSheet(
        title: 'Вторая',
        closeTooltip: 'Закрыть',
        onClose: () => Navigator.of(ctx).pop(),
        child: const Text('тело второй'),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(AppSheet), findsOneWidget);
    expect(find.text('тело второй'), findsOneWidget);
    expect(find.text('тело первой'), findsNothing);

    await tester.tapAt(const Offset(12, 12));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(AppSheet), findsNothing);
  });
}

Future<void> _pumpSettings(WidgetTester tester) async {
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        locale: const Locale('ru'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const SettingsScreen(),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}
