import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/ui/mobile_toolbar_provider.dart';
import 'package:multigames_client/ui/widgets/shell_toolbar_slot.dart';

void main() {
  testWidgets('иконка тулбара сменяется в одном слоте и не остаётся вместе с монетами',
      (tester) async {
    const coins = ValueKey('toolbar-coins');
    const action = ValueKey('toolbar-action');

    Future<void> pump(String token, {Widget? published}) {
      return tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ShellToolbarSlot(
              token: token,
              published: published,
              fallback: const Icon(Icons.circle, key: coins),
            ),
          ),
        ),
      );
    }

    await pump(toolbarTokenCoins);
    expect(find.byKey(coins), findsOneWidget);
    expect(find.byKey(action), findsNothing);

    await pump(
      toolbarRouteChats,
      published: const ToolbarChrome(
        routeKey: toolbarRouteChats,
        child: Icon(Icons.add_comment, key: action),
      ),
    );
    expect(find.byKey(coins), findsOneWidget);
    expect(find.byKey(action), findsOneWidget);
    final fade = find.ancestor(
      of: find.byKey(action),
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is Stack && widget.alignment == Alignment.centerLeft,
      ),
    );
    expect(fade, findsOneWidget);
    expect(
      find.descendant(of: fade, matching: find.byKey(coins)),
      findsOneWidget,
    );

    await tester.pump(const Duration(milliseconds: 240));
    await tester.pump();
    expect(find.byKey(coins), findsNothing);
    expect(find.byKey(action), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Stack && widget.alignment == Alignment.centerLeft,
      ),
      findsNothing,
    );
    await tester.pumpAndSettle();
  });

  testWidgets('возврат на чаты берёт прошлую кнопку, а не монеты',
      (tester) async {
    const coins = ValueKey('toolbar-coins');
    const action = ValueKey('toolbar-action');
    final slotKey = GlobalKey();

    Widget app({
      required String token,
      Widget? published,
    }) {
      return MaterialApp(
        home: Scaffold(
          body: ShellToolbarSlot(
            key: slotKey,
            token: token,
            published: published,
            fallback: const Icon(Icons.circle, key: coins),
          ),
        ),
      );
    }

    await tester.pumpWidget(app(
      token: toolbarRouteChats,
      published: const ToolbarChrome(
        routeKey: toolbarRouteChats,
        child: Icon(Icons.add_comment, key: action),
      ),
    ));
    await tester.pumpWidget(app(token: toolbarTokenCoins));
    await tester.pump(const Duration(milliseconds: 240));
    await tester.pump();
    expect(find.byKey(coins), findsOneWidget);

    await tester.pumpWidget(app(token: toolbarRouteChats));
    expect(find.byKey(action), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 240));
    await tester.pump();
    expect(find.byKey(action), findsOneWidget);
    expect(find.byKey(coins), findsNothing);
    await tester.pumpAndSettle();
  });

  testWidgets('кнопки чужого маршрута не подставляются в слот', (tester) async {
    const friends = ValueKey('toolbar-friends');
    const action = ValueKey('toolbar-action');
    final slotKey = GlobalKey();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ShellToolbarSlot(
            key: slotKey,
            token: toolbarRouteChats,
            published: const ToolbarChrome(
              routeKey: toolbarRouteChats,
              child: Icon(Icons.add_comment, key: action),
            ),
            fallback: const SizedBox.shrink(),
          ),
        ),
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ShellToolbarSlot(
            key: slotKey,
            token: toolbarRouteChats,
            published: const ToolbarChrome(
              routeKey: toolbarRouteFriends,
              child: Icon(Icons.search, key: friends),
            ),
            fallback: const SizedBox.shrink(),
          ),
        ),
      ),
    );
    expect(find.byKey(friends), findsNothing);
    expect(find.byKey(action), findsOneWidget);
    await tester.pumpAndSettle();
  });
}
