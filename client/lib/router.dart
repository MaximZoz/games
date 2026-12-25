import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart'
    show
        Curves,
        CurvedAnimation,
        FadeTransition,
        ModalRoute,
        Offset,
        RouteObserver,
        SlideTransition,
        Positioned,
        Stack,
        StackFit,
        Tween;
import 'package:flutter/widgets.dart' show Widget;
import 'package:multigames_client/ui/app_theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:multigames_client/auth/auth_provider.dart';
import 'package:multigames_client/auth/auth_redirect.dart';
import 'package:multigames_client/bluetooth/bt_providers.dart';
import 'package:multigames_client/screens/achievements_screen.dart';
import 'package:multigames_client/screens/admin_screen.dart';
import 'package:multigames_client/screens/bt_lobby_screen.dart';
import 'package:multigames_client/screens/coins_friend_screen.dart';
import 'package:multigames_client/screens/coins_login_screen.dart';
import 'package:multigames_client/screens/coins_screen.dart';
import 'package:multigames_client/screens/chats_layout_screen.dart';
import 'package:multigames_client/screens/friends_screen.dart';
import 'package:multigames_client/games/framework/game_registry.dart';
import 'package:multigames_client/games/game_navigation.dart';
import 'package:multigames_client/screens/games_screen.dart';
import 'package:multigames_client/ui/widgets/game_fly_overlay.dart';
import 'package:multigames_client/core/native_app_link.dart';
import 'package:multigames_client/core/offline_mode_provider.dart';
import 'package:multigames_client/core/push_nav_paths.dart';
import 'package:multigames_client/games/invite_link_entry.dart';
import 'package:multigames_client/screens/home_screen.dart';
import 'package:multigames_client/screens/inventory_screen.dart';
import 'package:multigames_client/screens/login_screen.dart';
import 'package:multigames_client/screens/oauth_callback_screen.dart';
import 'package:multigames_client/screens/pet_screen.dart';
import 'package:multigames_client/screens/profile_screen.dart';
import 'package:multigames_client/screens/register_screen.dart';
import 'package:multigames_client/screens/season_screen.dart';
import 'package:multigames_client/ui/widgets/seasonal_background.dart';
import 'package:multigames_client/ui/widgets/seasonal_foreground.dart';
import 'package:multigames_client/ui/widgets/seasonal_glass_scope.dart';
import 'package:multigames_client/screens/settings_screen.dart';
import 'package:multigames_client/screens/shop_collections_screen.dart';
import 'package:multigames_client/screens/shop_elixirs_screen.dart';
import 'package:multigames_client/screens/shop_emojis_screen.dart';
import 'package:multigames_client/screens/shop_screen.dart';
import 'package:multigames_client/screens/shop_section_screen.dart';
import 'package:multigames_client/screens/tournaments_screen.dart';
import 'package:multigames_client/screens/forgot_password_screen.dart';
import 'package:multigames_client/screens/game_stats_screen.dart';
import 'package:multigames_client/screens/reset_password_screen.dart';
import 'package:multigames_client/screens/verify_email_screen.dart';
import 'package:multigames_client/core/gamepad/gamepad_shell.dart';
import 'package:multigames_client/widgets/app_shell.dart';

const _publicPaths = <String>{
  '/login',
  '/register',
  '/verify-email',
  '/forgot-password',
  '/reset-password',
  '/oauth/callback',
};
const _authRequiredPaths = <String>{
  '/',
  '/friends',
  '/chats',
  '/tournaments',
  '/games',
  '/inventory',
  '/achievements',
  '/shop',
  '/stats',
  '/settings',
  '/coins',
  '/admin',
};

class _AuthRefreshListenable extends ChangeNotifier {
  _AuthRefreshListenable(Stream<dynamic> stream) {
    _subscription = stream.listen((_) {
      notifyListeners();
    });
  }

  late final StreamSubscription<dynamic> _subscription;

  void bump() => notifyListeners();

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

/// Короткий fade вместо NoTransition: Impeller не успевает снять предыдущий
/// слой, и на Android мелькает старый виджет. Opaque fade закрывает его.
CustomTransitionPage<void> _noTransitionPage(
    GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: AppOpaqueSurface(
      transparent: true,
      child: SeasonalGlassScope(
        notifier: SeasonalGlassScopeData(),
        child: Stack(
          fit: StackFit.expand,
          children: [
            const Positioned.fill(child: SeasonalBackgroundLayer()),
            child,
            const Positioned.fill(child: SeasonalForegroundLayer()),
          ],
        ),
      ),
    ),
    opaque: true,
    barrierColor: AppColors.surfaceUnified,
    transitionDuration: const Duration(milliseconds: 200),
    reverseTransitionDuration: const Duration(milliseconds: 150),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.018),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

/// Обсервер для уведомления экранов о смене маршрута (например, при возврате назад).
final chatsRouteObserver = RouteObserver<ModalRoute<void>>();

/// Один раз за жизнь приложения: после обновления/перезагрузки открывать «Игры».
class _StartupGamesGate {
  bool done = false;
}

final _startupGamesGateProvider = Provider<_StartupGamesGate>((ref) {
  return _StartupGamesGate();
});

/// Deep-link / auth — не сбрасываем на /games при cold start.
bool _preserveStartupPath(String path) {
  if (path == '/login' ||
      path == '/register' ||
      path == '/verify-email' ||
      path == '/forgot-password' ||
      path == '/reset-password') {
    return true;
  }
  if (path == '/oauth/callback') return true;
  // Любая зарегистрированная игра (лобби / партия / оффлайн).
  if (gameRegistry.isGameOrLobbyPath(path)) return true;
  // Комната чата /invite из пуша или ссылки.
  if (path.startsWith('/chats/') && path.length > '/chats/'.length) {
    return true;
  }
  if (path.startsWith('/coins/')) return true;
  if (path.startsWith('/shop/')) return true;
  return false;
}

/// Маршруты лобби/партии/оффлайна из [gameRegistry] — новая игра = новый дескриптор.
List<GoRoute> _gameRoutesFromRegistry() {
  final routes = <GoRoute>[];
  for (final game in gameRegistry.all) {
    routes.add(
      GoRoute(
        path: '/games/${game.id}/lobby/:lobbyId',
        pageBuilder: (_, state) => _noTransitionPage(
          state,
          game.buildLobbyScreen(
            lobbyId: state.pathParameters['lobbyId'] ?? '',
            initialMode: state.uri.queryParameters['mode'],
            fromMessageId: state.uri.queryParameters['from_message'],
          ),
        ),
      ),
    );
    routes.add(
      GoRoute(
        path: '/games/${game.id}/game/:gameId',
        pageBuilder: (_, state) => _noTransitionPage(
          state,
          game.buildGameScreen(
            gameId: state.pathParameters['gameId'] ?? '',
          ),
        ),
      ),
    );
    if (game.supportsOffline) {
      routes.add(
        GoRoute(
          path: '/games/${game.id}/bluetooth',
          pageBuilder: (_, state) => _noTransitionPage(
            state,
            BtLobbyScreen(
              game: game.id,
              settings: state.uri.queryParameters,
            ),
          ),
        ),
      );
      routes.add(
        GoRoute(
          path: '/games/${game.id}/offline',
          pageBuilder: (_, state) {
            final screen = game.buildOfflineScreen(
              query: state.uri.queryParameters,
            );
            return _noTransitionPage(
              state,
              screen ?? const GamesScreen(),
            );
          },
        ),
      );
    }
  }
  return routes;
}

/// Лобби по Bluetooth: `/games/<игра>/bluetooth`.
@visibleForTesting
bool isBtLobbyPath(String path) =>
    path.startsWith('/games/') && path.endsWith('/bluetooth');

/// Id офлайн-партии: все локальные сессии начинаются с `offline:`.
bool _isOfflineSessionId(String id) {
  var raw = id;
  try {
    raw = Uri.decodeComponent(id);
  } catch (_) {}
  return raw.startsWith('offline:');
}

/// Куда увести с экрана, который без сервера не работает. `null` — экран
/// доступен в офлайн режиме.
@visibleForTesting
String? offlineRedirectFor(String path, {bool bluetooth = false}) {
  // Друзья, лобби и ставки живут только на API.
  if (path == '/friends') return '/games';
  if (path == '/chats' || path.startsWith('/chats/')) {
    // Без Bluetooth писать некому — «Сообщений» в офлайне нет.
    if (!bluetooth) return '/games';
    // С Bluetooth остаются соседи рядом; серверный диалог без сети
    // не открыть — показываем список.
    final room = path.startsWith('/chats/$btChatPathPrefix');
    return path == '/chats' || room ? null : '/chats';
  }
  // Лобби по Bluetooth есть только там, где есть сам Bluetooth.
  if (isBtLobbyPath(path)) return bluetooth ? null : '/games';
  // Лобби и сетевые партии без сервера не живут. Офлайн-партии
  // идут по `/games/<игра>/offline` либо с id вида `offline:...`.
  if (isRegisteredLobbyPath(path)) return '/games';
  final pathGameId = gameIdFromGamePath(path);
  if (pathGameId != null && !_isOfflineSessionId(pathGameId)) {
    return '/games';
  }
  if (path == '/shop/stakes' || path.endsWith('/shop/stakes')) {
    return '/shop';
  }
  if (path == '/shop/themes' || path.endsWith('/shop/themes')) {
    return '/shop';
  }
  // Статистика и админка целиком на API.
  if (path == '/stats') return '/';
  if (path == '/admin') return '/games';
  return null;
}

/// Офлайн режим глазами редиректа. Читаем сам [offlineModeProvider]:
/// редирект запускается из его слушателя, а производный
/// [isOfflineProvider] в этот момент ещё отдаёт прошлое значение.
@visibleForTesting
bool routerSeesOffline(Ref ref) => ref.read(offlineModeProvider).isOffline;

final goRouterProvider = Provider<GoRouter>((ref) {
  final authNotifier = ref.watch(authStateProvider.notifier);
  final refreshListenable = _AuthRefreshListenable(authNotifier.stream);
  final startupGate = ref.read(_startupGamesGateProvider);
  ref.listen<OfflineModeState>(offlineModeProvider, (_, __) {
    refreshListenable.bump();
  });
  ref.onDispose(refreshListenable.dispose);
  return GoRouter(
    initialLocation: '/games',
    refreshListenable: refreshListenable,
    observers: [chatsRouteObserver, GameFlyOverlayObserver()],
    redirect: (context, state) async {
      // Custom scheme иногда приходит без ведущего /games — иначе холодный
      // старт по ссылке приглашения открывает каталог, а не лобби.
      final rewritten = externalAppLinkRedirect(state.uri);
      if (rewritten != null) return rewritten;

      final path = state.uri.path;
      final isPublic = _publicPaths.contains(path);
      final needsAuth = _authRequiredPaths.contains(path) ||
          path.startsWith('/chats/') ||
          path.startsWith('/coins/') ||
          path.startsWith('/shop/') ||
          path.startsWith('/games');
      final isAdminRoute = path == '/admin';

      final authState = ref.read(authStateProvider);
      if (authState.isLoading) return null;

      var user = authState.valueOrNull;
      if (needsAuth) {
        final repo = ref.read(authRepositoryProvider);
        // Пускает на экран локальная сессия. Сеть здесь не ждём: обновление
        // токена без связи с сервером держало переход между вкладками.
        // Токен обновляют сами запросы экрана, мёртвую сессию снимает
        // refresh с ответом 401.
        user ??= await repo.peekStoredUser();
        if (user == null) {
          final token = await repo.getAccessToken();
          if (token != null && token.isNotEmpty) {
            user = await repo.peekStoredUser();
          }
        }
      }

      if (isPublic && user != null) {
        return safeAuthRedirect(state.uri.queryParameters['redirect']) ??
            '/games';
      }
      if (needsAuth && user == null) {
        final afterLogin = (_preserveStartupPath(path) || path == '/games')
            ? locationFromUri(state.uri)
            : '/games';
        return appendRedirectQuery('/login', afterLogin);
      }
      if (isAdminRoute && user != null && !user.isAdmin) return '/games';

      if (user != null && routerSeesOffline(ref)) {
        final offlineTarget = offlineRedirectFor(
          path,
          bluetooth: ref.read(btSupportedProvider),
        );
        if (offlineTarget != null) return offlineTarget;
      } else if (isBtLobbyPath(path) && !ref.read(btSupportedProvider)) {
        // На вебе и компьютере Bluetooth-лобби нет.
        return '/games';
      }

      // Ссылка приглашения не принимает игру: вкладка «Лобби» и карточка.
      // Хозяин своей игры (уже в составе) остаётся в комнате ожидания.
      if (user != null) {
        final guestLobby = await redirectGuestInviteIfNeeded(ref, state.uri);
        if (guestLobby != null) return guestLobby;
      }

      // Перезагрузка / обновление PWA: всегда вкладка «Игры» (не чаты/друзья/…).
      // Тап по пушу уже выбрал чат или лобби — не возвращать на «Игры».
      if (user != null && !startupGate.done) {
        startupGate.done = true;
        if (!pushOpenedRouteRecently() &&
            !_preserveStartupPath(path) &&
            path != '/games') {
          return '/games';
        }
      }
      return null;
    },
    routes: [
      StatefulShellRoute(
        builder: (context, state, navigationShell) => AppShell(
          navigationShell: navigationShell,
        ),
        navigatorContainerBuilder: gamepadShellBranchContainer,
        branches: [
          StatefulShellBranch(
            routes: [
              // Достижения/монеты — дочерние у `/`, чтобы тап «Главная»
              // (go('/') / initialLocation) всегда показывал карточки.
              GoRoute(
                path: '/',
                pageBuilder: (_, state) =>
                    _noTransitionPage(state, const HomeScreen()),
                routes: [
                  GoRoute(
                    path: 'achievements',
                    pageBuilder: (_, state) =>
                        _noTransitionPage(state, const AchievementsScreen()),
                  ),
                  GoRoute(
                    path: 'season',
                    pageBuilder: (_, state) =>
                        _noTransitionPage(state, const SeasonScreen()),
                  ),
                  GoRoute(
                    path: 'shop',
                    pageBuilder: (_, state) =>
                        _noTransitionPage(state, const ShopScreen()),
                    routes: [
                      GoRoute(
                        path: 'emojis',
                        pageBuilder: (_, state) =>
                            _noTransitionPage(state, const ShopEmojisScreen()),
                        routes: [
                          GoRoute(
                            path: ':group',
                            pageBuilder: (_, state) {
                              final group =
                                  state.pathParameters['group'] ?? 'emotions';
                              return _noTransitionPage(
                                state,
                                ShopEmojiGroupScreen(group: group),
                              );
                            },
                          ),
                        ],
                      ),
                      GoRoute(
                        path: 'elixirs',
                        pageBuilder: (_, state) => _noTransitionPage(
                          state,
                          const ShopElixirsScreen(),
                        ),
                        routes: [
                          GoRoute(
                            path: ':effect',
                            pageBuilder: (_, state) {
                              final effect = state.pathParameters['effect'] ??
                                  'rejuvenate';
                              return _noTransitionPage(
                                state,
                                ShopElixirGroupScreen(effect: effect),
                              );
                            },
                          ),
                        ],
                      ),
                      GoRoute(
                        path: 'collections',
                        pageBuilder: (_, state) => _noTransitionPage(
                          state,
                          const ShopCollectionsScreen(),
                        ),
                        routes: [
                          GoRoute(
                            path: ':set',
                            pageBuilder: (_, state) {
                              final set =
                                  state.pathParameters['set'] ?? 'legends';
                              return _noTransitionPage(
                                state,
                                ShopCollectionGroupScreen(set: set),
                              );
                            },
                          ),
                        ],
                      ),
                      GoRoute(
                        path: 'stakes',
                        pageBuilder: (_, state) => _noTransitionPage(
                          state,
                          const ShopSectionScreen(
                            kind: 'stake_unlock',
                          ),
                        ),
                      ),
                      GoRoute(
                        path: 'themes',
                        pageBuilder: (_, state) => _noTransitionPage(
                          state,
                          const ShopSectionScreen(
                            kind: 'theme',
                          ),
                        ),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'inventory',
                    pageBuilder: (_, state) =>
                        _noTransitionPage(state, const InventoryScreen()),
                  ),
                  GoRoute(
                    path: 'stats',
                    pageBuilder: (_, state) {
                      final uid = state.uri.queryParameters['user_id'];
                      final name = state.uri.queryParameters['name'];
                      return _noTransitionPage(
                        state,
                        GameStatsScreen(
                          userId: (uid == null || uid.isEmpty) ? null : uid,
                          displayName: name,
                        ),
                      );
                    },
                  ),
                  GoRoute(
                    path: 'coins',
                    pageBuilder: (_, state) =>
                        _noTransitionPage(state, const CoinsScreen()),
                    routes: [
                      GoRoute(
                        path: 'login',
                        pageBuilder: (_, state) =>
                            _noTransitionPage(state, const CoinsLoginScreen()),
                      ),
                      GoRoute(
                        path: 'friend',
                        pageBuilder: (_, state) =>
                            _noTransitionPage(state, const CoinsFriendScreen()),
                      ),
                      GoRoute(
                        path: 'tasks',
                        pageBuilder: (_, state) => _noTransitionPage(
                          state,
                          const AchievementsScreen(asTasks: true),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                pageBuilder: (_, state) =>
                    _noTransitionPage(state, const ProfileScreen()),
                routes: [
                  // Совместимость со старыми ссылками → главная статистика.
                  GoRoute(
                    path: 'stats',
                    redirect: (context, state) {
                      final q = state.uri.query;
                      return q.isEmpty ? '/stats' : '/stats?$q';
                    },
                  ),
                ],
              ),
              GoRoute(
                path: '/pet',
                pageBuilder: (_, state) =>
                    _noTransitionPage(state, const PetScreen()),
                routes: [
                  GoRoute(
                    path: ':userId',
                    pageBuilder: (_, state) => _noTransitionPage(
                      state,
                      PetScreen(userId: state.pathParameters['userId']),
                    ),
                  ),
                ],
              ),
              GoRoute(
                path: '/login',
                pageBuilder: (_, state) =>
                    _noTransitionPage(state, const LoginScreen()),
              ),
              GoRoute(
                path: '/register',
                pageBuilder: (_, state) =>
                    _noTransitionPage(state, const RegisterScreen()),
              ),
              GoRoute(
                path: '/verify-email',
                pageBuilder: (_, state) {
                  final email =
                      state.uri.queryParameters['email']?.trim() ?? '';
                  return _noTransitionPage(
                    state,
                    VerifyEmailScreen(email: email),
                  );
                },
              ),
              GoRoute(
                path: '/forgot-password',
                pageBuilder: (_, state) {
                  final email =
                      state.uri.queryParameters['email']?.trim() ?? '';
                  return _noTransitionPage(
                    state,
                    ForgotPasswordScreen(initialEmail: email),
                  );
                },
              ),
              GoRoute(
                path: '/reset-password',
                pageBuilder: (_, state) {
                  final email =
                      state.uri.queryParameters['email']?.trim() ?? '';
                  return _noTransitionPage(
                    state,
                    ResetPasswordScreen(email: email),
                  );
                },
              ),
              GoRoute(
                path: '/oauth/callback',
                pageBuilder: (_, state) =>
                    _noTransitionPage(state, const OAuthCallbackScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/friends',
                pageBuilder: (_, state) =>
                    _noTransitionPage(state, const FriendsScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/chats',
                pageBuilder: (_, state) => _noTransitionPage(
                  state,
                  const ChatsLayoutScreen(),
                ),
              ),
              GoRoute(
                path: '/chats/:chatId',
                pageBuilder: (_, state) => _noTransitionPage(
                  state,
                  ChatsLayoutScreen(
                    chatId: state.pathParameters['chatId'],
                    peerName: state.uri.queryParameters['name'],
                    fromFriends: state.uri.queryParameters['from'] == 'friends',
                    fromGames: state.uri.queryParameters['from'] == 'games',
                    gameReturnPath: state.uri.queryParameters['game'],
                  ),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/games',
                pageBuilder: (_, state) =>
                    _noTransitionPage(state, const GamesScreen()),
              ),
              ..._gameRoutesFromRegistry(),
              GoRoute(
                path: '/tournaments',
                pageBuilder: (_, state) =>
                    _noTransitionPage(state, const TournamentsScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                pageBuilder: (_, state) =>
                    _noTransitionPage(state, const SettingsScreen()),
              ),
              GoRoute(
                path: '/admin',
                pageBuilder: (_, state) =>
                    _noTransitionPage(state, const AdminScreen()),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
