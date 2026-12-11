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

  testWidgets('назад из комнаты на чаты в Row не роняет вёрстку',
      (tester) async {
    final slotKey = GlobalKey();

    Widget shell({required bool room}) {
      final slot = ShellToolbarSlot(
        key: slotKey,
        token: room ? toolbarRouteChatRoom : toolbarRouteChats,
        published: ToolbarChrome(
          routeKey: room ? toolbarRouteChatRoom : toolbarRouteChats,
          child: room
              ? const Row(
                  children: [
                    Icon(Icons.arrow_back),
                    Expanded(
                      child: Text(
                        'Собеседник',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                )
              : const Icon(Icons.add_comment, key: ValueKey('chats-action')),
        ),
        fallback: const SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(key: ValueKey('coins-chip'), width: 220, height: 28),
        ),
      );
      return MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 360,
            height: 48,
            child: Row(
              children: [
                if (room)
                  Expanded(child: slot)
                else
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: slot,
                  ),
                const SizedBox(width: 6),
                const Flexible(
                  flex: 4,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Text('Имя'),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    await tester.pumpWidget(shell(room: true));
    expect(tester.takeException(), isNull);
    expect(find.text('Собеседник'), findsOneWidget);

    await tester.pumpWidget(shell(room: false));
    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey('chats-action')), findsOneWidget);
    expect(find.text('Имя'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('с монет на чаты горизонтальный скролл не получает бесконечную ширину',
      (tester) async {
    final slotKey = GlobalKey();

    Widget shell({required bool coins}) {
      final slot = ShellToolbarSlot(
        key: slotKey,
        token: coins ? toolbarTokenCoins : toolbarRouteChats,
        published: coins
            ? null
            : const ToolbarChrome(
                routeKey: toolbarRouteChats,
                child: Icon(Icons.add_comment, key: ValueKey('chats-action')),
              ),
        fallback: const SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(key: ValueKey('coins-chip'), width: 220, height: 28),
        ),
      );
      return MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 360,
            height: 48,
            child: Row(
              children: [
                if (coins)
                  Flexible(
                    flex: 5,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: slot,
                    ),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: slot,
                  ),
                const SizedBox(width: 6),
                const Flexible(
                  flex: 4,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Text('Имя'),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    await tester.pumpWidget(shell(coins: true));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(shell(coins: false));
    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey('chats-action')), findsOneWidget);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
