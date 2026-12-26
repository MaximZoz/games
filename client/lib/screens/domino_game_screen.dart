import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:multigames_client/auth/auth_provider.dart';
import 'package:multigames_client/chats/chats_provider.dart';
import 'package:multigames_client/games/active_game_guard.dart';
import 'package:multigames_client/games/domino/domino_engine.dart';
import 'package:multigames_client/games/domino/domino_mode.dart';
import 'package:multigames_client/games/domino/domino_offline_session.dart';
import 'package:multigames_client/games/domino/domino_provider.dart';
import 'package:multigames_client/games/domino/domino_repository.dart';
import 'package:multigames_client/games/domino/domino_rules.dart';
import 'package:multigames_client/games/domino/domino_table.dart';
import 'package:multigames_client/core/gamepad/gamepad_action.dart';
import 'package:multigames_client/core/gamepad/gamepad_scope.dart';
import 'package:multigames_client/games/framework/game_gamepad.dart';
import 'package:multigames_client/games/framework/offline_game_finish_bar.dart';
import 'package:multigames_client/games/framework/game_outcome_copy.dart';
import 'package:multigames_client/games/framework/game_screen_scaffold.dart';
import 'package:multigames_client/games/framework/game_session_exit.dart';
import 'package:multigames_client/games/game_balance_settle.dart';
import 'package:multigames_client/games/game_eliminate.dart';
import 'package:multigames_client/games/game_stake.dart';
import 'package:multigames_client/games/games_provider.dart';
import 'package:multigames_client/games/games_repository.dart'
    show ActiveGameItem, GamesException;
import 'package:multigames_client/l10n/l10n.dart';
import 'package:multigames_client/ui/app_theme.dart';
import 'package:multigames_client/ui/responsive.dart';
import 'package:multigames_client/ui/widgets/game_card_widgets.dart';
import 'package:multigames_client/ui/widgets/game_screen_widgets.dart';
import 'package:multigames_client/ui/widgets/swipe_back.dart';
import 'package:multigames_client/ui/widgets/ui_kit.dart';
import 'package:multigames_client/utils/user_error.dart';
import 'package:multigames_game_kit/multigames_game_kit.dart';

class DominoGameScreen extends ConsumerStatefulWidget {
  const DominoGameScreen({super.key, required this.gameId});

  final String gameId;

  @override
  ConsumerState<DominoGameScreen> createState() => _DominoGameScreenState();
}

class _DominoGameScreenState extends ConsumerState<DominoGameScreen> {
  final GlobalKey _rewardKey = GlobalKey();
  bool _busy = false;
  bool _balanceGainPlayed = false;
  bool _isRematching = false;
  bool _isAcceptingRematch = false;
  bool _isFindingGame = false;
  bool _rematchDeclined = false;
  bool _iDeclinedRematch = false;
  String? _rematchLobbyId;
  Timer? _rematchPollTimer;
  int _expiredDeadline = -1;
  final GlobalKey<DominoTableState> _tableKey = GlobalKey<DominoTableState>();

  bool get _isOffline =>
      OfflineDominoRegistry.instance.isOffline(widget.gameId);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (!_isOffline) return;
      if (OfflineDominoRegistry.instance.get(widget.gameId)?.isBtTable ??
          false) {
        pinBluetoothActiveGame(
          ref,
          gameId: widget.gameId,
          gameType: 'domino',
        );
      }
    });
  }

  @override
  void dispose() {
    _rematchPollTimer?.cancel();
    super.dispose();
  }

  Future<void> _move(String type, {int? tile, String? end}) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await ref.read(dominoRepositoryProvider).move(
            widget.gameId,
            type: type,
            tile: tile,
            end: end,
          );
      if (!_isOffline) {
        await ref.read(dominoGameProvider(widget.gameId).notifier).reconcile();
      }
    } on GamesException catch (error) {
      if (mounted) {
        showAppSnackBar(
          context,
          message: formatUserError(error),
          kind: AppSnackKind.error,
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _onClose() async {
    final game = ref.read(dominoGameProvider(widget.gameId)).valueOrNull;
    final gone = game?.iForfeited == true;
    await handleGameScreenClose(
      context: context,
      isActive: game != null && !game.isOver && !gone,
      canLeaveFreely: gone,
      onLeaveFinished: () async {
        if (gone && game != null && !game.isOver && !_isOffline) {
          enterGameObservation(ref, widget.gameId, gameType: 'domino');
        } else if (game != null && game.isOver && !_isOffline) {
          await playHeadToHeadFinish(
            ref: ref,
            context: context,
            gameId: widget.gameId,
            stakeBronze: game.stakeBronze,
            iWon: game.iWon,
            isDraw: game.isDraw,
            playerCount: game.players.length,
          );
        }
        if (mounted) _goToGames();
      },
      onForfeitAndLeave: () async {
        var forfeited = false;
        try {
          await ref.read(dominoRepositoryProvider).forfeit(widget.gameId);
          forfeited = true;
        } catch (_) {}
        if (forfeited && game != null && !_isOffline && mounted) {
          await playHeadToHeadFinish(
            ref: ref,
            context: context,
            gameId: widget.gameId,
            stakeBronze: game.stakeBronze,
            iWon: false,
            isDraw: false,
            playerCount: game.players.length,
          );
        }
        if (mounted) _goToGames();
      },
    );
  }

  void _goToGames() {
    final rematchLobbyId = _rematchLobbyId;
    _rematchLobbyId = null;
    _rematchPollTimer?.cancel();
    // Иначе «Игры» видят сыгранную партию в active и открывают её снова.
    forgetGameSession(ref, gameId: widget.gameId, offline: _isOffline);
    if (!mounted) return;
    context.go('/games');
    if (_isOffline) return;
    if (rematchLobbyId != null) {
      unawaited(
        ref
            .read(dominoRepositoryProvider)
            .leaveLobby(rematchLobbyId)
            .catchError((_) {}),
      );
    }
    unawaited(ref.read(activeGameProvider.notifier).refresh());
  }

  /// Время хода вышло (моё или соперника) — забрать с сервера автоход.
  void _onTurnExpired() {
    if (_isOffline) return;
    final deadline =
        ref.read(dominoGameProvider(widget.gameId)).valueOrNull?.turnDeadline ??
            0;
    if (deadline == _expiredDeadline) return;
    _expiredDeadline = deadline;
    unawaited(ref.read(dominoGameProvider(widget.gameId).notifier).reconcile());
  }

  Future<void> _confirmSurrender() async {
    final game = ref.read(dominoGameProvider(widget.gameId)).valueOrNull;
    if (game == null || game.isOver || game.iForfeited) return;
    final ok = await confirmSurrenderDialog(context);
    if (!ok || !mounted) return;
    await _move(dominoActionForfeit);
  }

  void _maybeSettle(DominoGameView game) {
    if (_isOffline || _balanceGainPlayed || !game.isOver) return;
    if (isGameBalanceSettled(ref, widget.gameId)) {
      _balanceGainPlayed = true;
      return;
    }
    _balanceGainPlayed = true;
    if (game.stakeBronze <= 0 || game.isDraw) {
      markGameBalanceSettled(ref, widget.gameId);
      unawaited(ref.read(authStateProvider.notifier).refresh());
      return;
    }
    final net = _netProfit(game);
    final credit = game.iWon ? net + game.stakeBronze : 0;
    final lost = stakeLostOnFinish(
      stakeBronze: game.stakeBronze,
      isDraw: game.isDraw,
      iWon: game.iWon,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(() async {
        if (isGameBalanceSettled(ref, widget.gameId)) return;
        markGameBalanceSettled(ref, widget.gameId);
        if (lost > 0 && credit <= 0) {
          await playGameSettledLoss(
            ref: ref,
            context: context,
            lostBronze: lost,
          );
          return;
        }
        await playGameSettledReward(
          ref: ref,
          context: context,
          creditBronze: credit,
          displayRewardBronze: net,
          sourceKey: net > 0 ? _rewardKey : null,
        );
      }());
    });
  }

  int _netProfit(DominoGameView game) {
    if (!game.iWon || game.stakeBronze <= 0) return 0;
    return game.stakeBronze * (game.players.length - 1);
  }

  String _playerName(DominoPlayerView player) {
    final name = (player.displayName ?? '').trim();
    if (name.isNotEmpty) return name;
    if (player.isBot) return context.l10n.gameBot;
    return context.l10n.commonPlayer;
  }

  String _status(DominoGameView game) {
    final l10n = context.l10n;
    if (game.isOver) {
      if (game.isPenalty &&
          !game.iWon &&
          !game.iAmGoat &&
          game.goatSeat >= 0 &&
          game.goatSeat < game.players.length) {
        return l10n.dominoGoatNamed(_playerName(game.players[game.goatSeat]));
      }
      return sharedGameOutcomeText(
        l10n,
        isDraw: game.isDraw,
        iWon: game.iWon,
      );
    }
    if (game.isRoundEnd && game.roundKind == dominoRoundFish) {
      return l10n.dominoFish;
    }
    if (game.isMyTurn || game.canDraw || game.canPass) return l10n.gamesMyTurn;
    return l10n.gamesOpponentTurn;
  }

  List<String> _peerIds(DominoGameView game) => [
        for (final player in game.players)
          if (player.id != game.me?.id && !player.isBot) player.id,
      ];

  Future<void> _rematch() async {
    setState(() => _isRematching = true);
    try {
      final created =
          await ref.read(dominoRepositoryProvider).rematch(widget.gameId);
      if (!mounted) return;
      final gameId = created.gameId?.trim() ?? '';
      if (gameId.isNotEmpty) {
        clearBlockingGamePin(ref);
        ref.read(activeGameProvider.notifier).setLocal(
              ActiveGameItem(
                type: 'game',
                gameId: gameId,
                lobbyId: created.lobbyId,
                gameType: 'domino',
              ),
            );
        pinBlockingGame(ref, gameId, gameType: 'domino');
        context.go('/games/domino/game/$gameId');
        return;
      }
      if (_isOffline || created.lobbyId.isEmpty) {
        setState(() => _isRematching = false);
        return;
      }
      clearBlockingGamePin(ref);
      ref.read(activeGameProvider.notifier).setLocal(
            ActiveGameItem(
              type: 'lobby',
              lobbyId: created.lobbyId,
              gameType: 'domino',
            ),
          );
      final game = ref.read(dominoGameProvider(widget.gameId)).valueOrNull;
      setState(() {
        _rematchLobbyId = created.lobbyId;
        _rematchDeclined = false;
        _iDeclinedRematch = false;
        _isRematching = false;
      });
      if (!rematchStayOnGameScreen(playerCount: game?.players.length ?? 2)) {
        context.go('/games/domino/lobby/${created.lobbyId}?mode=invite');
        return;
      }
      _startRematchPoll();
    } catch (_) {
      if (mounted) {
        setState(() => _isRematching = false);
        context.go('/games');
      }
    }
  }

  void _startRematchPoll() {
    _rematchPollTimer?.cancel();
    final lobbyId = _rematchLobbyId;
    if (lobbyId == null) return;
    _rematchPollTimer = Timer.periodic(const Duration(seconds: 4), (_) async {
      try {
        final lobby =
            await ref.read(dominoRepositoryProvider).getLobby(lobbyId);
        final gameId = lobby.gameId?.trim() ?? '';
        if (gameId.isNotEmpty && mounted) _openRematch(gameId, lobbyId);
      } on GamesException catch (error) {
        if (error.statusCode == 404 && mounted) {
          _rematchPollTimer?.cancel();
          setState(() => _rematchLobbyId = null);
        }
      } catch (_) {}
    });
  }

  void _openRematch(String gameId, String lobbyId) {
    _rematchPollTimer?.cancel();
    ref.read(activeGameProvider.notifier).setLocal(
          ActiveGameItem(
            type: 'game',
            gameId: gameId,
            lobbyId: lobbyId,
            gameType: 'domino',
          ),
        );
    pinBlockingGame(ref, gameId, gameType: 'domino');
    if (mounted) context.go('/games/domino/game/$gameId');
  }

  Future<void> _acceptRematch(String lobbyId) async {
    if (_isAcceptingRematch) return;
    setState(() => _isAcceptingRematch = true);
    ref.read(gameInvitesProvider.notifier).resolveJoined(lobbyId);
    try {
      final own = rematchLobbyToLeave(_rematchLobbyId, lobbyId);
      if (own != null) {
        _rematchPollTimer?.cancel();
        setState(() => _rematchLobbyId = null);
        try {
          await ref.read(dominoRepositoryProvider).leaveLobby(own);
        } catch (_) {}
      }
      final result =
          await ref.read(dominoRepositoryProvider).joinLobby(lobbyId);
      if (!mounted) return;
      clearBlockingGamePin(ref);
      final gameId = result.gameId?.trim() ?? '';
      if (result.joined && gameId.isNotEmpty) {
        _openRematch(gameId, lobbyId);
        return;
      }
      if (result.joined) {
        context.go('/games/domino/lobby/$lobbyId?mode=invite');
      }
    } catch (_) {
      if (mounted) context.go('/games');
    } finally {
      if (mounted) setState(() => _isAcceptingRematch = false);
    }
  }

  Future<void> _declineRematch(String lobbyId) async {
    ref.read(gameInvitesProvider.notifier).dismiss(lobbyId);
    try {
      await ref.read(dominoRepositoryProvider).declineLobby(lobbyId);
    } catch (_) {}
    if (mounted) setState(() => _iDeclinedRematch = true);
  }

  Future<void> _cancelRematchWait() async {
    final lobbyId = _rematchLobbyId;
    _rematchPollTimer?.cancel();
    setState(() => _rematchLobbyId = null);
    if (lobbyId == null) return;
    try {
      await ref.read(dominoRepositoryProvider).leaveLobby(lobbyId);
    } catch (_) {}
  }

  Future<void> _findGame() async {
    setState(() => _isFindingGame = true);
    try {
      final waiting = _rematchLobbyId;
      if (waiting != null) {
        _rematchPollTimer?.cancel();
        setState(() => _rematchLobbyId = null);
        unawaited(
          ref
              .read(dominoRepositoryProvider)
              .leaveLobby(waiting)
              .catchError((_) {}),
        );
      }
      final game = ref.read(dominoGameProvider(widget.gameId)).valueOrNull;
      final created = await ref.read(dominoRepositoryProvider).createLobby(
            mode: 'matchmake',
            maxPlayers: game?.players.length ?? 2,
            turnTimeSec: game?.turnTimeSec ?? 60,
            stakeBronze: game?.stakeBronze ?? 2,
            gameMode: game?.mode ?? dominoModeKozel,
          );
      if (!mounted) return;
      clearBlockingGamePin(ref);
      final gameId = created.gameId?.trim() ?? '';
      if (gameId.isNotEmpty) {
        _openRematch(gameId, created.lobbyId);
        return;
      }
      context.go('/games/domino/lobby/${created.lobbyId}?mode=matchmake');
    } catch (_) {
      if (mounted) context.go('/games');
    } finally {
      if (mounted) setState(() => _isFindingGame = false);
    }
  }

  void _showRules(DominoGameView? game) {
    showGameRulesDialog(
      context: context,
      content: rulesTextLines(dominoRuleLines(
        players: game?.players.length ?? 2,
        turnTimeSec: game?.turnTimeSec ?? 0,
        stakeBronze: _isOffline ? 0 : (game?.stakeBronze ?? 0),
        offlineBot: _isOffline &&
            !(OfflineDominoRegistry.instance.get(widget.gameId)?.isBtTable ??
                false),
        mode: game?.mode ?? dominoModeKozel,
        l10n: context.l10n,
      )),
      closeLabel: context.l10n.commonClose,
    );
  }

  @override
  Widget build(BuildContext context) {
    final asyncGame = ref.watch(dominoGameProvider(widget.gameId));
    ref.listen(dominoGameProvider(widget.gameId), (_, next) {
      final game = next.valueOrNull;
      if (game != null) _maybeSettle(game);
    });
    final game = asyncGame.valueOrNull;
    final groupChatId = (game?.chatId ?? '').trim();
    final showGroupChat = game != null &&
        groupChatId.isNotEmpty &&
        !game.isOver &&
        (!_isOffline || groupChatId.startsWith('bt-group-'));
    final groupUnread = !showGroupChat
        ? 0
        : ref.watch(chatsListProvider.select((async) {
            final list = async.valueOrNull;
            if (list == null) return 0;
            for (final chat in list) {
              if (chat.chatID == groupChatId) return chat.unreadCount;
            }
            return 0;
          }));
    final narrow = isNarrow(context);
    final reward = game == null ? 0 : _netProfit(game);
    final showReward = game != null &&
        stakeShowFinishReward(
          stakeBronze: _isOffline ? 0 : game.stakeBronze,
          isOver: game.isOver,
          isDraw: game.isDraw,
          rewardChip: game.iWon
              ? reward
              : stakeFinishRewardChip(
                  stakeBronze: game.stakeBronze,
                  isDraw: game.isDraw,
                  iWon: false,
                ),
        );
    final chip = game == null
        ? 0
        : game.iWon
            ? reward
            : stakeFinishRewardChip(
                stakeBronze: _isOffline ? 0 : game.stakeBronze,
                isDraw: game.isDraw,
                iWon: false,
              );
    // Как в дураке и Уно: непрозрачные 48px у левого края съедали тап
    // по крайней левой кости. Узкая прозрачная полоса, низ с рукой вырезан.
    final swipeBottomExclude = MediaQuery.sizeOf(context).height * 0.42;
    return GamepadScope(
      onAction: (action) {
        if (gamepadShouldersPassToShell(action)) return false;
        final table = _tableKey.currentState;
        if (table != null && table.handleGamepad(action)) return true;
        if (action == GamepadAction.cancel) {
          unawaited(_onClose());
          return true;
        }
        return false;
      },
      child: SwipeBackScope.gameBoard(
        onBack: _onClose,
        bottomInset: swipeBottomExclude,
        child: GameScreenScaffold(
          chrome: GameChrome(
            onClose: () => unawaited(_onClose()),
            closeTooltip: context.l10n.commonClose,
            onShowRules: () => _showRules(game),
            leadingExtra: game != null && showGroupChat
                ? GameIconWithBadge(
                    icon: Icons.chat_bubble_outline_rounded,
                    tooltip: context.l10n.chatGroupTooltip,
                    badge: groupUnread,
                    opponentTurn: !game.isMyTurn && !game.isOver,
                    onPressed: () {
                      final id = groupChatId;
                      if (id.isEmpty) return;
                      context.push('/chats/$id');
                    },
                  )
                : null,
            title: game == null
                ? null
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (game.isOver)
                        Text(context.l10n.gamesDomino)
                      else
                        GameStatusWithReward(
                          statusText: _status(game),
                          showReward: showReward,
                          rewardBronze: chip,
                          rewardKey: _rewardKey,
                          fontSize: narrow ? 15 : 17,
                        ),
                      Text(
                        '${dominoModeLabel(game.mode, context.l10n)} · ${context.l10n.unoRoundProgress(game.round, game.targetScore)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
            turn: game == null || !game.isPlaying
                ? const GameTurnClock.idle()
                : GameTurnClock(
                    isMyTurn: game.isMyTurn,
                    deadline: game.turnDeadline,
                    turnTimeSec: game.turnTimeSec,
                    onExpired: _onTurnExpired,
                  ),
            onSurrender: game != null && !game.isOver && !game.iForfeited
                ? () => unawaited(_confirmSurrender())
                : null,
          ),
          body: asyncGame.when(
            skipLoadingOnReload: true,
            data: (value) => _body(
              value,
              showReward: showReward,
              rewardBronze: chip,
              narrow: narrow,
            ),
            loading: () => Center(
              child: CircularProgressIndicator(color: AppColors.accentStart),
            ),
            error: (error, _) => Center(
              child: Text(
                formatUserError(error),
                style: const TextStyle(color: GamePalette.danger),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _body(
    DominoGameView game, {
    required bool showReward,
    required int rewardBronze,
    required bool narrow,
  }) {
    return Stack(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
              isNarrow(context) ? 8 : 16, 0, isNarrow(context) ? 8 : 16, 8),
          child: Column(
            children: [
              if (game.isOver)
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
                  child: GameStatusWithReward(
                    statusText: _status(game),
                    showReward: showReward,
                    rewardBronze: rewardBronze,
                    rewardKey: _rewardKey,
                    fontSize: narrow ? 15 : 17,
                    maxLines: 2,
                    outcome: true,
                    outcomeKind: gameOutcomeKind(
                      isDraw: game.isDraw,
                      iWon: game.iWon,
                    ),
                  ),
                ),
              Expanded(
                key: const ValueKey('domino-table'),
                child: DominoTable(
                  key: _tableKey,
                  view: game,
                  busy: _busy,
                  onPlay: (move) => unawaited(
                    _move(dominoActionPlay, tile: move.tile, end: move.end),
                  ),
                  onPlayPair: () => unawaited(_move(dominoActionPlayPair)),
                  onDraw: () => unawaited(_move(dominoActionDraw)),
                  onPass: () => unawaited(_move(dominoActionPass)),
                  onTurnExpired: _onTurnExpired,
                ),
              ),
              _actions(game),
            ],
          ),
        ),
        if (game.iWon) const Positioned.fill(child: GameConfettiOverlay()),
      ],
    );
  }

  Widget _actions(DominoGameView game) {
    if (game.isOver) {
      if (_isOffline) {
        return Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Builder(
            builder: (context) {
              final session = OfflineDominoRegistry.instance.get(widget.gameId);
              if (session == null) return const SizedBox.shrink();
              return OfflineGameFinishBar(
                session: session,
                gameType: 'domino',
                onBotNewGame: () => session.restart(),
                onOtherOpponent: () {
                  if (session.isBtTable) {
                    context.go('/games');
                    return;
                  }
                  session.restart();
                },
              );
            },
          ),
        );
      }
      return Padding(
        padding: const EdgeInsets.only(top: 8),
        child: GameRematchSection(
          rematchLobbyId: _rematchLobbyId,
          rematchDeclined: _rematchDeclined,
          iDeclinedRematch: _iDeclinedRematch,
          isRematching: _isRematching,
          isAcceptingRematch: _isAcceptingRematch,
          isFindingGame: _isFindingGame,
          peerIds: _peerIds(game),
          invites: ref.watch(gameInvitesProvider),
          onRematch: _rematch,
          onAccept: _acceptRematch,
          onDecline: _declineRematch,
          onCancelWait: _cancelRematchWait,
          onFindGame: _findGame,
          compact: true,
          table: RematchTable(
            gameType: 'domino',
            stakeBronze: game.stakeBronze,
            gameMode: game.mode,
          ),
        ),
      );
    }
    // «Взять» и «Пас» живут на столе: высота стола не скачет между ходами.
    return const SizedBox(height: 8);
  }
}
