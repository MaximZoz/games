import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/games/game_navigation.dart';
import 'package:multigames_client/games/games_hub_tabs.dart';
import 'package:multigames_client/games/games_repository.dart';
import 'package:multigames_client/games/offline_session_hold.dart';
import 'package:multigames_client/widgets/app_shell.dart';

void main() {
  group('gameIdFromPath / activeGameUsable', () {
    test('parses game id from path', () {
      expect(
        gameIdFromPathForTest(
          '/games/tictactoe/game/abc-123',
        ),
        'abc-123',
      );
      expect(
        gameIdFromPathForTest('/games/durak/game/d-99'),
        'd-99',
      );
      expect(gameIdFromPathForTest('/games'), isNull);
      expect(gameIdFromPathForTest('/games/tictactoe/lobby/x'), isNull);
    });

    test('active game with id is usable', () {
      expect(
        activeGameUsableForTest(
          ActiveGameItem(type: 'game', gameId: 'g1'),
        ),
        isTrue,
      );
      expect(activeGameUsableForTest(null), isFalse);
      expect(
        activeGameUsableForTest(ActiveGameItem(type: 'game')),
        isFalse,
      );
    });
  });

  group('gamesLobbyTabIndexForAnimation', () {
    test('игры до середины свайпа, лобби после', () {
      expect(gamesLobbyTabIndexForAnimation(0), 0);
      expect(gamesLobbyTabIndexForAnimation(0.49), 0);
      expect(gamesLobbyTabIndexForAnimation(0.5), 1);
      expect(gamesLobbyTabIndexForAnimation(1), 1);
    });

    test('анимация вкладки короче дефолтных 300 мс', () {
      expect(gamesLobbyTabAnimation.inMilliseconds, lessThan(300));
      expect(gamesLobbyTabAnimation.inMilliseconds, greaterThan(0));
    });
  });

  group('gamesHubTileColumns / width', () {
    test('на телефоне одна колонка на всю ширину', () {
      expect(gamesHubTileColumns(maxWidth: 540, wide: false), 1);
      expect(gamesHubTileWidth(maxWidth: 540, cols: 1), 540);
      expect(gamesHubStackActions(320), isTrue);
      expect(gamesHubStackActions(400), isFalse);
    });

    test('на широком экране несколько колонок', () {
      expect(gamesHubTileColumns(maxWidth: 1100, wide: true), greaterThan(1));
      expect(gamesHubTileWidth(maxWidth: 1100, cols: 3), lessThan(400.1));
    });

    test('три строки названия — две колонки вместо трёх', () {
      const style = TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        height: 1.15,
        letterSpacing: -0.3,
      );
      expect(gamesHubTileColumns(maxWidth: 860, wide: true), 3);
      expect(
        gamesHubTileColumns(
          maxWidth: 860,
          wide: true,
          titles: const ['Крестики-нолики'],
          isDesktop: true,
          titleStyle: style,
        ),
        2,
      );
      expect(
        gameTitleLineCount(
          title: 'Крестики-нолики',
          style: style,
          maxWidth: gamesHubTitleMaxWidth(
            tileWidth: gamesHubTileWidth(maxWidth: 860, cols: 3),
            isDesktop: true,
            isMedium: false,
          ),
        ),
        greaterThanOrEqualTo(3),
      );
    });

    test('короткие названия остаются в трёх колонках', () {
      expect(
        gamesHubTileColumns(
          maxWidth: 1100,
          wide: true,
          titles: const ['Дурак', 'Уно', 'Покер'],
          isDesktop: true,
          titleStyle: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            height: 1.15,
            letterSpacing: -0.3,
          ),
        ),
        3,
      );
    });
  });

  group('resolveGamesTabPath', () {
    test('с профиля возвращает офлайн-партию', () {
      expect(
        resolveGamesTabPath(
          currentPath: '/profile',
          lastSessionPath: '/games/durak/offline',
        ),
        '/games/durak/offline',
      );
      expect(
        resolveGamesTabPath(
          currentPath: '/chats',
          lastSessionPath: '/games/battleship/offline',
        ),
        '/games/battleship/offline',
      );
      expect(
        resolveGamesTabPath(
          currentPath: '/chats',
          lastSessionPath: '/games/checkers/bluetooth?mode=russian',
        ),
        '/games/checkers/bluetooth?mode=russian',
      );
    });

    test('уже на офлайн-столе — не уходим в каталог', () {
      expect(
        resolveGamesTabPath(
          currentPath: '/games/durak/offline',
          lastSessionPath: '/games/durak/offline',
        ),
        isNull,
      );
    });

    test('живая онлайн-партия важнее последней офлайн', () {
      expect(
        resolveGamesTabPath(
          currentPath: '/profile',
          active: ActiveGameItem(
            type: 'game',
            gameId: 'online-1',
            gameType: 'uno',
          ),
          lastSessionPath: '/games/durak/offline',
        ),
        '/games/uno/game/online-1',
      );
    });

    test('без партии — каталог', () {
      expect(
        resolveGamesTabPath(currentPath: '/profile'),
        '/games',
      );
    });

    test('активное matchmake-лобби открывает Лобби, не свою игру', () {
      expect(
        resolveGamesTabPath(
          currentPath: '/profile',
          active: ActiveGameItem(
            type: 'lobby',
            lobbyId: 'lob-1',
            gameType: 'durak',
            mode: 'matchmake',
          ),
        ),
        '/games/durak/lobby/lob-1?mode=matchmake',
      );
    });

    test('lobbyScreenPath ставит mode в query', () {
      expect(
        lobbyScreenPath('abc', gameType: 'uno', mode: 'matchmake'),
        '/games/uno/lobby/abc?mode=matchmake',
      );
      expect(
        lobbyScreenPath('abc', gameType: 'uno', mode: 'invite'),
        '/games/uno/lobby/abc?mode=invite',
      );
      expect(lobbyScreenPath('abc', gameType: 'uno'), '/games/uno/lobby/abc');
    });

    test('шашки с сообщений возвращают на стол шашек', () {
      expect(
        resolveGamesTabPath(
          currentPath: '/chats',
          active: ActiveGameItem(
            type: 'game',
            gameId: 'chk-1',
            gameType: 'checkers',
          ),
        ),
        '/games/checkers/game/chk-1',
      );
    });

    test('дефолт tictactoe на тот же id уступает инжекту экрана', () {
      expect(
        resolveGamesTabPath(
          currentPath: '/chats',
          active: ActiveGameItem(
            type: 'game',
            gameId: 'chk-1',
            gameType: 'tictactoe',
          ),
          pinnedLiveGameId: 'chk-1',
          pinnedLiveGameType: 'checkers',
          lastSessionPath: '/games/checkers/game/chk-1',
        ),
        '/games/checkers/game/chk-1',
      );
      expect(
        mergeActiveReturn(
          incoming: ActiveGameItem(
            type: 'game',
            gameId: 'chk-1',
            gameType: 'tictactoe',
            isMyTurn: true,
          ),
          previous: ActiveGameItem(
            type: 'game',
            gameId: 'chk-1',
            gameType: 'checkers',
          ),
        )?.gameType,
        'checkers',
      );
    });

    test('чужой пин не подменяет настоящие крестики', () {
      expect(
        resolveGamesTabPath(
          currentPath: '/chats',
          active: ActiveGameItem(
            type: 'game',
            gameId: 'ttt-1',
            gameType: 'tictactoe',
          ),
          pinnedLiveGameId: 'chk-1',
          pinnedLiveGameType: 'checkers',
          lastSessionPath: '/games/checkers/game/chk-1',
        ),
        '/games/tictactoe/game/ttt-1',
      );
    });

    test('лобби новой игры не сбрасывается в каталог', () {
      expect(
        resolveGamesTabPath(
          currentPath: '/games/checkers/lobby/lob-1?mode=invite',
        ),
        isNull,
      );
      expect(
        resolveGamesTabPath(
          currentPath: '/chats',
          active: ActiveGameItem(
            type: 'lobby',
            lobbyId: 'lob-9',
            gameType: 'tictactoe',
            mode: 'invite',
          ),
          lastSessionPath: '/games/chess/lobby/lob-9?mode=invite',
        ),
        '/games/chess/lobby/lob-9?mode=invite',
      );
    });

    test('активное invite-лобби открывает Свою игру', () {
      expect(
        resolveGamesTabPath(
          currentPath: '/profile',
          active: ActiveGameItem(
            type: 'lobby',
            lobbyId: 'lob-2',
            gameType: 'nardy',
            mode: 'invite',
          ),
        ),
        '/games/nardy/lobby/lob-2?mode=invite',
      );
    });
  });

  group('nextRememberedGamesSessionPath', () {
    test('помнит стол и не сносит его вспышкой каталога', () {
      expect(
        nextRememberedGamesSessionPath('/games/durak/offline', null),
        '/games/durak/offline',
      );
      expect(
        nextRememberedGamesSessionPath('/profile', '/games/durak/offline'),
        '/games/durak/offline',
      );
      expect(
        nextRememberedGamesSessionPath('/games', '/games/durak/offline'),
        '/games/durak/offline',
      );
      expect(
        nextRememberedGamesSessionPath(
          '/games/checkers/bluetooth?mode=russian',
          null,
        ),
        '/games/checkers/bluetooth?mode=russian',
      );
      expect(
        nextRememberedGamesSessionPath(
          '/chats',
          '/games/checkers/bluetooth?mode=russian',
        ),
        '/games/checkers/bluetooth?mode=russian',
      );
    });
  });
}
