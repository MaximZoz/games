import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:multigames_client/core/locale_provider.dart';
import 'package:multigames_client/games/game_navigation.dart';
import 'package:multigames_client/games/games_provider.dart';
import 'package:multigames_client/games/games_repository.dart';
import 'package:multigames_client/ui/widgets/app_snack_bar.dart';

/// Сообщение, когда нельзя войти в другую игру/лобби.
String get finishCurrentGameMessage =>
    LocaleService.l10n.gamesFinishCurrentFirst;

/// Канонический ключ ошибки сервера (поле JSON `error`).
const finishCurrentGameErrorKey = 'finish your current game first';

/// Локальный пин живой партии: не сбрасывается при invalidate activeGameProvider.
/// Нужен, когда из чата жмут инвайт, а GetActive ещё/уже пуст.
class BlockingGamePin {
  const BlockingGamePin({
    required this.gameId,
    this.gameType = 'tictactoe',
  });

  final String gameId;
  final String gameType;
}

final blockingGamePinProvider = StateProvider<BlockingGamePin?>((ref) => null);

/// Bluetooth-стол закрепляем так же, как онлайн: звук хода и фон видят active.
void pinBluetoothActiveGame(
  WidgetRef ref, {
  required String gameId,
  required String gameType,
}) {
  pinBlockingGame(ref, gameId, gameType: gameType);
  final prev = ref.read(activeGameProvider).valueOrNull;
  if (prev?.gameId == gameId) return;
  ref.read(activeGameProvider.notifier).setLocal(
        ActiveGameItem(
          type: 'game',
          gameId: gameId,
          lobbyId: prev?.lobbyId,
          gameType: gameType,
        ),
      );
}

void pinBlockingGame(
  WidgetRef ref,
  String? gameId, {
  String gameType = 'tictactoe',
}) {
  final id = gameId?.trim() ?? '';
  ref.read(blockingGamePinProvider.notifier).state = id.isEmpty
      ? null
      : BlockingGamePin(
          gameId: id,
          gameType: normalizeGameType(gameType),
        );
}

void clearBlockingGamePin(WidgetRef ref, {String? ifGameId}) {
  final cur = ref.read(blockingGamePinProvider);
  if (cur == null) return;
  final only = ifGameId?.trim() ?? '';
  if (only.isNotEmpty && cur.gameId != only) return;
  ref.read(blockingGamePinProvider.notifier).state = null;
}

bool hasActiveMatch(ActiveGameItem? active) {
  if (active == null || active.type != 'game') return false;
  final id = active.gameId?.trim() ?? '';
  return id.isNotEmpty;
}

/// Партия ещё блокирует новую игру (observation не блокирует).
bool hasBlockingActiveMatch(ActiveGameItem? active) {
  return hasActiveMatch(active);
}

bool hasActiveLobby(ActiveGameItem? active) {
  if (active == null || active.type != 'lobby') return false;
  final id = active.lobbyId?.trim() ?? '';
  return id.isNotEmpty;
}

/// Есть блокирующая сессия (партия или своё лобби), мешающая входу в [targetLobbyId].
///
/// Живая партия блокирует чужие лобби. Своё ожидание реванша / лобби не
/// блокирует вход в конкретный инвайт: сервер закроет старое лобби.
/// Партия, уже стартовавшая в [targetLobbyId], тоже не блокирует.
bool isBusyWithOtherSession(
  ActiveGameItem? active, {
  String? targetLobbyId,
  String? targetGameId,
}) {
  final targetLobby = targetLobbyId?.trim() ?? '';
  if (hasBlockingActiveMatch(active)) {
    final gid = active!.gameId!.trim();
    if (targetGameId != null && targetGameId.trim() == gid) return false;
    final activeLobby = active.lobbyId?.trim() ?? '';
    if (targetLobby.isNotEmpty && activeLobby == targetLobby) return false;
    return true;
  }
  if (hasActiveLobby(active)) {
    // Конкретный инвайт/реванш — сервер закроет своё ожидание.
    if (targetLobby.isNotEmpty) return false;
    return true;
  }
  return false;
}

/// 1×1 реванш остаётся на экране партии; 3+ игроков уходят в лобби.
bool rematchStayOnGameScreen({required int playerCount}) => playerCount <= 2;

/// Разбор WS-события реванша: стартовала новая партия или соперник отказался.
class RematchRealtimeUpdate {
  const RematchRealtimeUpdate({this.startedGameId, this.declined = false});

  final String? startedGameId;
  final bool declined;
}

RematchRealtimeUpdate? rematchRealtimeUpdate({
  required Map<String, dynamic> event,
  required String? rematchLobbyId,
}) {
  final want = rematchLobbyId?.trim() ?? '';
  if (want.isEmpty) return null;
  final lobbyId = event['lobby_id']?.toString().trim() ?? '';
  if (lobbyId != want) return null;
  final type = event['type']?.toString() ?? '';
  if (type == 'lobby_updated' || type == 'game_started') {
    final gameId = event['game_id']?.toString().trim() ?? '';
    if (gameId.isNotEmpty) {
      return RematchRealtimeUpdate(startedGameId: gameId);
    }
  }
  if (type == 'invite_declined' && event['closed'] != false) {
    return const RematchRealtimeUpdate(declined: true);
  }
  return null;
}

/// Своё лобби реванша, которое нужно закрыть перед входом в чужое.
String? rematchLobbyToLeave(String? ownLobbyId, String incomingLobbyId) {
  final own = ownLobbyId?.trim() ?? '';
  final incoming = incomingLobbyId.trim();
  if (own.isEmpty || incoming.isEmpty || own == incoming) return null;
  return own;
}

void goToActiveSession(BuildContext context, ActiveGameItem active) {
  if (!context.mounted) return;
  final gt = normalizeGameType(active.gameType);
  if (hasActiveMatch(active)) {
    context.go(gamePathFor(active.gameId!.trim(), gameType: gt));
    return;
  }
  if (hasActiveLobby(active)) {
    context.go(lobbyScreenPath(
      active.lobbyId!.trim(),
      gameType: gt,
      mode: active.mode,
    ));
  }
}

/// gameId из пути `/games/<type>/game/:id` (tictactoe / durak).
String? gameIdFromLocation(String? location) => gameIdFromGamePath(location);

/// Активная сессия для гарда: пин + кэш + путь партии + `?game=` из чата.
/// Observation не считается блокирующей.
ActiveGameItem? resolveActiveForGuard(WidgetRef ref, BuildContext context) {
  final async = ref.read(activeGameProvider);
  final fromProvider = async.asData?.value ?? async.valueOrNull;
  if (hasBlockingActiveMatch(fromProvider) || hasActiveLobby(fromProvider)) {
    return fromProvider;
  }
  final pinned = ref.read(blockingGamePinProvider);
  if (pinned != null && pinned.gameId.isNotEmpty) {
    return ActiveGameItem(
      type: 'game',
      gameId: pinned.gameId,
      gameType: normalizeGameType(pinned.gameType),
    );
  }
  Uri uri;
  try {
    uri = GoRouterState.of(context).uri;
  } catch (_) {
    return fromProvider;
  }
  // Экран партии ИЛИ чат, открытый из партии (`?game=/games/.../game/...`).
  final pathGameId = gameIdFromLocation(uri.toString()) ??
      gameIdFromLocation(uri.queryParameters['game']);
  if (pathGameId != null) {
    // Наблюдение на этой доске — не блокирует новую игру.
    final observing = ref.read(observationGameProvider);
    if (observing?.gameId == pathGameId) {
      return fromProvider;
    }
    final same =
        fromProvider?.type == 'game' && fromProvider?.gameId == pathGameId;
    final pathType = gameTypeFromGamePath(uri.toString()) ??
        gameTypeFromGamePath(uri.queryParameters['game']) ??
        (same ? fromProvider!.gameType : 'tictactoe');
    return ActiveGameItem(
      type: 'game',
      gameId: pathGameId,
      lobbyId: fromProvider?.lobbyId,
      isMyTurn: same ? (fromProvider?.isMyTurn ?? false) : false,
      gameType: normalizeGameType(pathType),
    );
  }
  return fromProvider;
}

bool isFinishCurrentGameError(Object error) {
  if (error is! GamesException || error.statusCode != 409) return false;
  if (error.errorKey == finishCurrentGameErrorKey) return true;
  final msg = error.message.toLowerCase();
  return msg.contains('finish your current game') ||
      msg.contains('завершите текущую') ||
      msg.contains('already has an active game') ||
      msg.contains('уже есть активн');
}

/// Если заняты другой партией/лобби — показать всплывашку и вернуть true.
/// При [redirectToActive] уводит обратно в текущую партию/лобби.
bool blockJoinIfBusy(
  BuildContext context,
  WidgetRef ref, {
  String? targetLobbyId,
  String? targetGameId,
  bool redirectToActive = false,
}) {
  final active = resolveActiveForGuard(ref, context);
  if (!isBusyWithOtherSession(
    active,
    targetLobbyId: targetLobbyId,
    targetGameId: targetGameId,
  )) {
    return false;
  }
  if (context.mounted) {
    showAppSnackBar(
      context,
      message: finishCurrentGameMessage,
      kind: AppSnackKind.error,
    );
    if (redirectToActive && active != null) {
      goToActiveSession(context, active);
    }
  }
  return true;
}

/// Асинхронный вариант: сверить с GetActive (протухший пин после конца партии).
///
/// После refresh источник истины — сервер. Нельзя блокировать/редиректить
/// по URL экрана оконченной партии (`/game/:oldId` или `?game=`): иначе
/// accept инвайта в новое лобби уводит обратно в старую игру.
Future<bool> blockJoinIfBusyAsync(
  BuildContext context,
  WidgetRef ref, {
  String? targetLobbyId,
  String? targetGameId,
  bool redirectToActive = false,
}) async {
  try {
    await ref.read(activeGameProvider.notifier).refresh();
  } catch (_) {}
  if (!context.mounted) return true;
  // Сервер без active/lobby — пин от оконченной партии больше не блокирует.
  final fresh = ref.read(activeGameProvider).valueOrNull;
  if (!hasBlockingActiveMatch(fresh) && !hasActiveLobby(fresh)) {
    clearBlockingGamePin(ref);
    return false;
  }
  // Только серверная сессия (и пин, если сервер ещё держит active).
  final active = hasBlockingActiveMatch(fresh) || hasActiveLobby(fresh)
      ? fresh
      : resolveActiveForGuard(ref, context);
  if (!isBusyWithOtherSession(
    active,
    targetLobbyId: targetLobbyId,
    targetGameId: targetGameId,
  )) {
    return false;
  }
  if (context.mounted) {
    showAppSnackBar(
      context,
      message: finishCurrentGameMessage,
      kind: AppSnackKind.error,
    );
    if (redirectToActive && active != null) {
      goToActiveSession(context, active);
    }
  }
  return true;
}
