import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Левая иконка тулбара — монеты.
const String toolbarTokenCoins = 'coins';

/// Гость: левый слот пустой.
const String toolbarTokenEmpty = 'empty';

/// Поиск на экране друзей.
const String toolbarRouteFriends = '/friends';

/// Новое сообщение или Bluetooth на списке чатов.
const String toolbarRouteChats = '/chats';

/// Шапка комнаты в альбоме телефона.
const String toolbarRouteChatRoom = 'chat-room';

/// Кнопки экрана в верхней панели вместе с маршрутом, которому они принадлежат.
class ToolbarChrome extends StatelessWidget {
  const ToolbarChrome({
    super.key,
    required this.routeKey,
    required this.child,
  });

  final String routeKey;
  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

/// Контекстные кнопки для верхней панели на мобильной ориентации.
final mobileToolbarLeadingProvider = StateProvider<Widget?>((ref) => null);

/// Снимает кнопки только своего маршрута, чтобы соседний экран не мигал.
void clearToolbarChrome(StateController<Widget?> notifier, String routeKey) {
  if (!notifier.mounted) return;
  final current = notifier.state;
  if (current is! ToolbarChrome || current.routeKey != routeKey) return;
  notifier.state = null;
}

/// Текущий путь — обновляется shell, экраны смотрят и ставят toolbar только при совпадении.
final currentRoutePathProvider = StateProvider<String>((ref) => '');

/// Инкремент при тапе по вкладке «Профиль» — выйти из режима редактирования.
final profileExitEditTickProvider = StateProvider<int>((ref) => 0);

/// Инкремент при тапе по вкладке «Друзья» — сброс поиска и переход на таб «Друзья».
final friendsNavTapTickProvider = StateProvider<int>((ref) => 0);

/// Схлопнуть bottom nav (heightFactor=0, виджет остаётся в дереве),
/// чтобы на iOS Safari он не висел блоком над клавиатурой при поиске.
/// Нельзя убирать nav из дерева — иначе сбрасывается фокус TextField.
final collapseMobileBottomNavProvider = StateProvider<bool>((ref) => false);

/// Редактор профиля: поле открыто — схлопнуть хром в альбоме до прихода inset.
final profileEditFieldOpenProvider = StateProvider<bool>((ref) => false);
