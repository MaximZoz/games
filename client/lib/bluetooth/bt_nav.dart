import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:multigames_client/bluetooth/bt_game_list.dart';
import 'package:multigames_client/bluetooth/bt_providers.dart';

/// Адрес лобби по Bluetooth для игры с такими настройками.
String btLobbyPath(String game, Map<String, String> settings) => Uri(
      path: '/games/$game/bluetooth',
      queryParameters: settings.isEmpty ? null : settings,
    ).toString();

/// Действие кнопки «По Bluetooth» на карточке игры. null — кнопки нет:
/// приложение не в офлайне, платформа без Bluetooth или игра так не умеет.
///
/// [settings] — те же параметры, с которыми карточка открывает партию
/// с ботом.
VoidCallback? btPlayAction(
  BuildContext context,
  WidgetRef ref,
  String game,
  Map<String, String> Function() settings,
) {
  if (!ref.watch(btAvailableProvider) || btGameAdapter(game) == null) {
    return null;
  }
  return () => context.go(btLobbyPath(game, settings()));
}
