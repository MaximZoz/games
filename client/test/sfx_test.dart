import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/core/haptics.dart';
import 'package:multigames_client/core/settings_provider.dart';
import 'package:multigames_client/core/sfx.dart';
import 'package:multigames_client/core/sfx_io.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('у каждого SfxId есть wav', () {
    expect(SfxController.assetPaths.keys.toSet(), SfxId.values.toSet());
  });

  test('одинаковый sfx не дублируется чаще debounce', () {
    final c = SfxController();
    final t0 = DateTime.utc(2026, 1, 1);
    expect(c.shouldPlay(SfxId.uiTap, t0), isTrue);
    expect(
      c.shouldPlay(SfxId.uiTap, t0.add(const Duration(milliseconds: 20))),
      isFalse,
    );
    expect(
      c.shouldPlay(SfxId.cardPlay, t0.add(const Duration(milliseconds: 20))),
      isTrue,
    );
    expect(
      c.shouldPlay(SfxId.uiTap, t0.add(const Duration(milliseconds: 80))),
      isTrue,
    );
  });

  test('раздача из колоды звучит как полёт в сброс', () {
    expect(SfxController.resolveId(SfxId.cardDraw), SfxId.cardPlay);
    expect(SfxController.resolveId(SfxId.cardPlay), SfxId.cardPlay);
    expect(SfxController.resolveId(SfxId.uiTap), SfxId.uiTap);
  });

  test('cardDraw и cardPlay делят debounce: второй звук через 30 мс молчит', () {
    final c = SfxController();
    final t0 = DateTime.utc(2026, 1, 1);
    expect(
      c.shouldPlay(SfxController.resolveId(SfxId.cardDraw), t0),
      isTrue,
    );
    expect(
      c.shouldPlay(
        SfxController.resolveId(SfxId.cardPlay),
        t0.add(const Duration(milliseconds: 30)),
      ),
      isFalse,
    );
  });

  test('Android AssetSource без префикса assets/', () {
    expect(
      SfxController.assetSourcePath('assets/sfx/hit.wav'),
      'sfx/hit.wav',
    );
    expect(SfxController.assetSourcePath('sfx/hit.wav'), 'sfx/hit.wav');
  });

  test('Sfx.play в widget-тестах не бросает', () {
    Sfx.setEnabled(true);
    Sfx.play(SfxId.uiTap);
    Sfx.play(SfxId.cardPlay);
  });

  test('soundEnabledProvider по умолчанию включён и сохраняется', () async {
    SharedPreferences.setMockInitialValues({});
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(container.read(soundEnabledProvider), isTrue);
    await container.read(soundEnabledProvider.notifier).set(false);
    expect(container.read(soundEnabledProvider), isFalse);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('sound_enabled'), isFalse);
  });

  test('yourTurn не дублируется чаще 900 мс', () {
    final c = SfxController();
    final t0 = DateTime.utc(2026, 1, 1);
    expect(c.shouldPlay(SfxId.yourTurn, t0), isTrue);
    expect(
      c.shouldPlay(SfxId.yourTurn, t0.add(const Duration(milliseconds: 200))),
      isFalse,
    );
    expect(
      c.shouldPlay(SfxId.yourTurn, t0.add(const Duration(milliseconds: 900))),
      isTrue,
    );
  });

  test('сообщения — список и комната, не blocked', () {
    expect(isMessagesPath('/chats'), isTrue);
    expect(isMessagesPath('/chats/abc'), isTrue);
    expect(isMessagesPath('/chats/abc?from=games'), isTrue);
    expect(isMessagesPath('/chats/blocked'), isFalse);
    expect(isMessagesPath('/games/uno/game/g1'), isFalse);
    expect(isMessagesPath('/'), isFalse);
  });

  test('уход со стола на другую вкладку', () {
    expect(
      GameAwaySfx.leftBoard(
        previousPath: '/games/chess/game/g1',
        nextPath: '/friends',
        gameId: 'g1',
      ),
      isTrue,
    );
    expect(
      GameAwaySfx.leftBoard(
        previousPath: '/games/chess/game/g1',
        nextPath: '/',
        gameId: 'g1',
      ),
      isTrue,
    );
    expect(
      GameAwaySfx.leftBoard(
        previousPath: '/games/chess/game/g1',
        nextPath: '/games/chess/game/g1',
        gameId: 'g1',
      ),
      isFalse,
    );
    expect(
      GameAwaySfx.leftBoardToMessages(
        previousPath: '/games/chess/game/g1',
        nextPath: '/friends',
        gameId: 'g1',
      ),
      isFalse,
    );
  });

  test('уход со стола в сообщения — notify, на столе — нет', () {
    expect(
      GameAwaySfx.leftBoardToMessages(
        previousPath: '/games/uno/game/g1',
        nextPath: '/chats/abc',
        gameId: 'g1',
      ),
      isTrue,
    );
    expect(
      GameAwaySfx.leftBoardToMessages(
        previousPath: '/games/uno/game/g1',
        nextPath: '/chats',
        gameId: 'g1',
      ),
      isTrue,
    );
    expect(
      GameAwaySfx.leftBoardToMessages(
        previousPath: '/games/uno/game/g1',
        nextPath: '/',
        gameId: 'g1',
      ),
      isFalse,
    );
    expect(
      GameAwaySfx.leftBoardToMessages(
        previousPath: null,
        nextPath: '/chats',
        gameId: 'g1',
      ),
      isFalse,
    );
    GameAwaySfx.reset();
    expect(
      GameAwaySfx.shouldPlayNotify(
        path: '/chats',
        gameId: 'g1',
        becameMyTurn: false,
        leftBoardWhileMyTurn: true,
        now: DateTime.utc(2026, 9, 3, 12),
      ),
      isTrue,
    );
    expect(
      GameAwaySfx.shouldPlayNotify(
        path: '/games/uno/game/g1',
        gameId: 'g1',
        becameMyTurn: false,
        leftBoardWhileMyTurn: true,
      ),
      isFalse,
    );
    GameAwaySfx.reset();
  });

  test('бейдж «ваш ход» молчит на экране партии', () {
    expect(isGamePlayPath('/games/poker/game/abc'), isTrue);
    expect(isGamePlayPath('/games/poker/offline'), isTrue);
    expect(isGamePlayPath('/games'), isFalse);
    expect(isGamePlayPath('/chats'), isFalse);
    expect(
      MyTurnBadgeSfx.shouldPlay(
        previousCount: 0,
        nextCount: 1,
        path: '/games/poker/game/abc',
      ),
      isFalse,
    );
    expect(
      MyTurnBadgeSfx.shouldPlay(
        previousCount: 0,
        nextCount: 1,
        path: '/games/poker/offline',
      ),
      isFalse,
    );
    expect(
      MyTurnBadgeSfx.shouldPlay(
        previousCount: 0,
        nextCount: 1,
        path: '/chats',
      ),
      isTrue,
    );
    expect(
      MyTurnBadgeSfx.shouldPlay(
        previousCount: null,
        nextCount: 1,
        path: '/chats',
      ),
      isFalse,
    );
  });

  test('с другого экрана ваш ход — уведомление, не повтор', () {
    GameAwaySfx.reset();
    expect(
      GameAwaySfx.noteMyTurn(isMyTurn: true, gameId: 'g1'),
      isTrue,
    );
    expect(
      GameAwaySfx.shouldPlayNotify(
        path: '/chats',
        gameId: 'g1',
        becameMyTurn: true,
        now: DateTime.utc(2026, 8, 30, 18),
      ),
      isTrue,
    );
    expect(
      GameAwaySfx.shouldPlayNotify(
        path: '/chats',
        gameId: 'g1',
        becameMyTurn: true,
        now: DateTime.utc(2026, 8, 30, 18, 0, 0, 200),
      ),
      isFalse,
    );
    GameAwaySfx.reset();
    GameAwaySfx.noteMyTurn(isMyTurn: true, gameId: 'g1');
    expect(
      GameAwaySfx.shouldPlayNotify(
        path: '/games/poker/game/g1',
        gameId: 'g1',
        becameMyTurn: true,
      ),
      isFalse,
    );
    GameAwaySfx.reset();
    expect(GameAwaySfx.noteMyTurn(isMyTurn: false, gameId: 'g1'), isFalse);
    expect(GameAwaySfx.noteMyTurn(isMyTurn: true, gameId: 'g1'), isTrue);
    GameAwaySfx.reset();
  });

  test('тик часов только на своём видимом ходе и по интервалу', () {
    TurnClockSfx.reset();
    final played = <SfxId>[];
    TurnClockSfx.debugOnPlay = played.add;
    final t0 = DateTime.utc(2026, 8, 30, 12);

    TurnClockSfx.sync(
      isMyTurn: true,
      remainingSeconds: 12,
      remainingMs: 12000,
      turnTimeSec: 20,
      clockVisible: true,
      now: t0,
    );
    expect(played, [SfxId.yourTurn]);

    TurnClockSfx.sync(
      isMyTurn: true,
      remainingSeconds: 12,
      remainingMs: 11800,
      turnTimeSec: 20,
      clockVisible: true,
      now: t0.add(const Duration(milliseconds: 400)),
    );
    expect(played, [SfxId.yourTurn]);

    TurnClockSfx.sync(
      isMyTurn: true,
      remainingSeconds: 11,
      remainingMs: 11000,
      turnTimeSec: 20,
      clockVisible: true,
      now: t0.add(const Duration(seconds: 1)),
    );
    expect(played, [SfxId.yourTurn, SfxId.tick]);

    TurnClockSfx.sync(
      isMyTurn: true,
      remainingSeconds: 10,
      remainingMs: 10000,
      turnTimeSec: 20,
      clockVisible: false,
      now: t0.add(const Duration(seconds: 2)),
    );
    expect(played, [SfxId.yourTurn, SfxId.tick]);

    TurnClockSfx.sync(
      isMyTurn: false,
      remainingSeconds: 9,
      clockVisible: true,
      now: t0.add(const Duration(seconds: 3)),
    );
    TurnClockSfx.sync(
      isMyTurn: true,
      remainingSeconds: 15,
      remainingMs: 15000,
      turnTimeSec: 20,
      clockVisible: true,
      now: t0.add(const Duration(seconds: 4)),
    );
    expect(played, [SfxId.yourTurn, SfxId.tick, SfxId.yourTurn]);
    TurnClockSfx.reset();
  });

  test('интервал тика ускоряется на 80% и 50%, последние 5 с — 500 мс', () {
    const total = 60000;
    expect(turnTickIntervalMs(remainingMs: 54000, totalMs: total), 1000);
    expect(turnTickIntervalMs(remainingMs: 48000, totalMs: total), 800);
    expect(turnTickIntervalMs(remainingMs: 30000, totalMs: total), 500);
    expect(turnTickIntervalMs(remainingMs: 12000, totalMs: total), 500);
    expect(turnTickIntervalMs(remainingMs: 5000, totalMs: 20000), 500);
    expect(turnTickIntervalMs(remainingMs: 2500, totalMs: 20000), 500);
    expect(turnTickIntervalMs(remainingMs: 0, totalMs: total), 0);
    expect(crossedTurnFiveSeconds(previousRemainingMs: 5100, nextRemainingMs: 4900), isTrue);
    expect(crossedTurnFiveSeconds(previousRemainingMs: 4000, nextRemainingMs: 3000), isFalse);
  });

  test('последние 5 секунд — сигнал, затем тики продолжаются', () {
    TurnClockSfx.reset();
    final played = <SfxId>[];
    TurnClockSfx.debugOnPlay = played.add;
    final t0 = DateTime.utc(2026, 8, 30, 13);
    TurnClockSfx.sync(
      isMyTurn: true,
      remainingSeconds: 8,
      remainingMs: 8000,
      turnTimeSec: 20,
      clockVisible: true,
      now: t0,
    );
    expect(played, [SfxId.yourTurn]);
    TurnClockSfx.sync(
      isMyTurn: true,
      remainingSeconds: 5,
      remainingMs: 5000,
      turnTimeSec: 20,
      clockVisible: true,
      now: t0.add(const Duration(seconds: 3)),
    );
    expect(played, [SfxId.yourTurn, SfxId.yourTurn]);
    TurnClockSfx.sync(
      isMyTurn: true,
      remainingSeconds: 4,
      remainingMs: 4500,
      turnTimeSec: 20,
      clockVisible: true,
      now: t0.add(const Duration(milliseconds: 3500)),
    );
    expect(played, [SfxId.yourTurn, SfxId.yourTurn, SfxId.tick]);
    TurnClockSfx.sync(
      isMyTurn: true,
      remainingSeconds: 4,
      remainingMs: 4200,
      turnTimeSec: 20,
      clockVisible: true,
      now: t0.add(const Duration(milliseconds: 3700)),
    );
    expect(played, [SfxId.yourTurn, SfxId.yourTurn, SfxId.tick]);
    TurnClockSfx.sync(
      isMyTurn: true,
      remainingSeconds: 3,
      remainingMs: 4000,
      turnTimeSec: 20,
      clockVisible: true,
      now: t0.add(const Duration(milliseconds: 4000)),
    );
    expect(played, [SfxId.yourTurn, SfxId.yourTurn, SfxId.tick, SfxId.tick]);
    TurnClockSfx.reset();
  });

  test('скрытые часы не объявляют ход — это уведомление с другого экрана', () {
    TurnClockSfx.reset();
    final played = <SfxId>[];
    TurnClockSfx.debugOnPlay = played.add;
    TurnClockSfx.sync(
      isMyTurn: true,
      remainingSeconds: 12,
      remainingMs: 12000,
      turnTimeSec: 20,
      clockVisible: false,
      now: DateTime.utc(2026, 8, 30, 13, 30),
    );
    expect(played, isEmpty);
    TurnClockSfx.reset();
  });

  test('бейдж уведомления только при росте счёта', () {
    expect(AlertSfx.shouldPlayCountBump(null, 3), isFalse);
    expect(AlertSfx.shouldPlayCountBump(0, 1), isTrue);
    expect(AlertSfx.shouldPlayCountBump(2, 2), isFalse);
    expect(AlertSfx.shouldPlayCountBump(3, 1), isFalse);
  });

  test('вход в открытое сообщение не играет второй notify', () {
    expect(AlertSfx.isReadingChat('/chats/abc'), isTrue);
    expect(AlertSfx.isReadingChat('/chats/abc?x=1'), isTrue);
    expect(AlertSfx.isReadingChat('/chats'), isFalse);
    expect(AlertSfx.isReadingChat('/chats/blocked'), isFalse);
    expect(
      AlertSfx.shouldPlayChatUnread(
        previous: 0,
        next: 1,
        path: '/chats/abc',
      ),
      isFalse,
    );
    expect(
      AlertSfx.shouldPlayChatUnread(
        previous: 0,
        next: 1,
        path: '/games',
      ),
      isTrue,
    );
  });

  test('soundEnabledProvider читает сохранённое выключение', () async {
    SharedPreferences.setMockInitialValues({'sound_enabled': false});
    final notifier = SoundEnabledNotifier();
    await Future<void>.delayed(const Duration(milliseconds: 30));
    expect(notifier.state, isFalse);
  });

  test('Android SFX — game/sonification, не media', () {
    final ctx = ioSfxAudioContext();
    expect(ctx.android.usageType, AndroidUsageType.game);
    expect(ctx.android.contentType, AndroidContentType.sonification);
    expect(
      ctx.android.audioFocus,
      AndroidAudioFocus.gainTransientMayDuck,
    );
  });

  test('категории: игры / уведомления / ход', () {
    expect(sfxCategoryOf(SfxId.notify), SfxCategory.notifications);
    expect(sfxCategoryOf(SfxId.yourTurn), SfxCategory.turn);
    expect(sfxCategoryOf(SfxId.tick), SfxCategory.turn);
    expect(sfxCategoryOf(SfxId.cardPlay), SfxCategory.games);
    expect(sfxCategoryOf(SfxId.cardDraw), SfxCategory.games);
    expect(sfxCategoryOf(SfxId.hit), SfxCategory.games);
    expect(sfxCategoryOf(SfxId.win), SfxCategory.games);
  });

  test('allows уважает мастер и категории звука', () {
    final c = SfxController();
    expect(c.allows(SfxId.notify), isTrue);
    expect(c.allows(SfxId.cardPlay), isTrue);
    expect(c.allows(SfxId.yourTurn), isTrue);
    c.setCategories(notifications: false);
    expect(c.allows(SfxId.notify), isFalse);
    expect(c.allows(SfxId.cardPlay), isTrue);
    expect(c.allows(SfxId.yourTurn), isTrue);
    c.setCategories(games: false, notifications: true, turn: false);
    expect(c.allows(SfxId.cardPlay), isFalse);
    expect(c.allows(SfxId.notify), isTrue);
    expect(c.allows(SfxId.yourTurn), isFalse);
    expect(c.allows(SfxId.tick), isFalse);
    c.setEnabled(false);
    expect(c.allows(SfxId.notify), isFalse);
  });

  test('пороги 80/50/20 пересекаются при снижении остатка', () {
    expect(crossedTurnTimerMarks(0.9, 0.81), isEmpty);
    expect(crossedTurnTimerMarks(0.81, 0.8), [TurnTimerMark.p80]);
    expect(crossedTurnTimerMarks(0.8, 0.79), isEmpty);
    expect(crossedTurnTimerMarks(0.51, 0.5), [TurnTimerMark.p50]);
    expect(crossedTurnTimerMarks(0.21, 0.2), [TurnTimerMark.p20]);
    expect(
      crossedTurnTimerMarks(0.9, 0.15),
      [TurnTimerMark.p80, TurnTimerMark.p50, TurnTimerMark.p20],
    );
  });

  test('вибрация последней пяти секунд — раз в секунду, без нуля', () {
    expect(
      shouldBuzzTurnSecond(remainingSeconds: 6, lastBuzzedSecond: null),
      isFalse,
    );
    expect(
      shouldBuzzTurnSecond(remainingSeconds: 5, lastBuzzedSecond: null),
      isTrue,
    );
    expect(
      shouldBuzzTurnSecond(remainingSeconds: 5, lastBuzzedSecond: 5),
      isFalse,
    );
    expect(
      shouldBuzzTurnSecond(remainingSeconds: 4, lastBuzzedSecond: 5),
      isTrue,
    );
    expect(
      shouldBuzzTurnSecond(remainingSeconds: 0, lastBuzzedSecond: 1),
      isFalse,
    );
  });

  test('часы: ход, пороги 80/50/20 и секунды в конце', () {
    TurnClockSfx.reset();
    final played = <SfxId>[];
    final buzz = <HapticKind>[];
    TurnClockSfx.debugOnPlay = played.add;
    TurnClockSfx.debugOnHaptic = buzz.add;
    final t0 = DateTime.utc(2026, 8, 30, 14);

    TurnClockSfx.sync(
      isMyTurn: true,
      remainingSeconds: 20,
      remainingMs: 20000,
      turnTimeSec: 20,
      clockVisible: true,
      now: t0,
    );
    expect(played, [SfxId.yourTurn]);
    expect(buzz, [HapticKind.yourTurn]);

    TurnClockSfx.sync(
      isMyTurn: true,
      remainingSeconds: 16,
      remainingMs: 16000,
      turnTimeSec: 20,
      clockVisible: true,
      now: t0.add(const Duration(seconds: 4)),
    );
    expect(buzz, [HapticKind.yourTurn, HapticKind.timerMark]);

    TurnClockSfx.sync(
      isMyTurn: true,
      remainingSeconds: 10,
      remainingMs: 10000,
      turnTimeSec: 20,
      clockVisible: true,
      now: t0.add(const Duration(seconds: 10)),
    );
    expect(buzz, [
      HapticKind.yourTurn,
      HapticKind.timerMark,
      HapticKind.timerMark,
    ]);

    TurnClockSfx.sync(
      isMyTurn: true,
      remainingSeconds: 4,
      remainingMs: 4000,
      turnTimeSec: 20,
      clockVisible: true,
      now: t0.add(const Duration(seconds: 16)),
    );
    expect(buzz, [
      HapticKind.yourTurn,
      HapticKind.timerMark,
      HapticKind.timerMark,
      HapticKind.timerMark,
      HapticKind.timerMark,
      HapticKind.timerSecond,
    ]);

    TurnClockSfx.sync(
      isMyTurn: true,
      remainingSeconds: 3,
      remainingMs: 3000,
      turnTimeSec: 20,
      clockVisible: true,
      now: t0.add(const Duration(seconds: 17)),
    );
    expect(buzz.last, HapticKind.timerSecond);
    expect(buzz.where((k) => k == HapticKind.timerSecond).length, 2);
    TurnClockSfx.reset();
  });

  test('последние 5 секунд — вибрация на 5, 4, 3, 2, 1', () {
    TurnClockSfx.reset();
    final buzz = <HapticKind>[];
    TurnClockSfx.debugOnHaptic = buzz.add;
    final t0 = DateTime.utc(2026, 8, 30, 16);
    TurnClockSfx.sync(
      isMyTurn: true,
      remainingSeconds: 6,
      remainingMs: 6000,
      turnTimeSec: 60,
      clockVisible: true,
      now: t0,
    );
    expect(buzz, [HapticKind.yourTurn]);
    for (var i = 0; i < 5; i++) {
      final left = 5 - i;
      TurnClockSfx.sync(
        isMyTurn: true,
        remainingSeconds: left,
        remainingMs: left * 1000,
        turnTimeSec: 60,
        clockVisible: true,
        now: t0.add(Duration(seconds: 1 + i)),
      );
    }
    expect(
      buzz.where((k) => k == HapticKind.timerSecond).length,
      5,
    );
    TurnClockSfx.sync(
      isMyTurn: true,
      remainingSeconds: 0,
      remainingMs: 0,
      turnTimeSec: 60,
      clockVisible: true,
      now: t0.add(const Duration(seconds: 6)),
    );
    expect(
      buzz.where((k) => k == HapticKind.timerSecond).length,
      5,
    );
    TurnClockSfx.reset();
  });

  test('старт хода с 4 с не дублирует секундную вибрацию', () {
    TurnClockSfx.reset();
    final buzz = <HapticKind>[];
    TurnClockSfx.debugOnHaptic = buzz.add;
    TurnClockSfx.sync(
      isMyTurn: true,
      remainingSeconds: 4,
      remainingMs: 4000,
      turnTimeSec: 20,
      clockVisible: true,
      now: DateTime.utc(2026, 8, 30, 15),
    );
    expect(buzz, [HapticKind.yourTurn]);
    TurnClockSfx.reset();
  });

  test('паттерн мотора: notify и ход двойные, таймер короткий', () {
    expect(hapticPatternMs(HapticKind.notify), [0, 50, 40, 50]);
    expect(hapticPatternMs(HapticKind.yourTurn), [0, 90, 60, 120]);
    expect(hapticPatternMs(HapticKind.timerMark), [0, 70]);
    expect(hapticPatternMs(HapticKind.timerSecond), [0, 30]);
  });

  test('импульс «ваш ход» ощутимее одиночных 55 мс', () {
    int totalMs(HapticKind kind) {
      final pattern = hapticPatternMs(kind);
      var sum = 0;
      for (var i = 1; i < pattern.length; i += 2) {
        sum += pattern[i];
      }
      return sum;
    }

    expect(totalMs(HapticKind.yourTurn), greaterThan(55));
    expect(totalMs(HapticKind.yourTurn),
        greaterThanOrEqualTo(totalMs(HapticKind.notify)));
  });

  test('мотор не отработал — уходим в HapticFeedback', () async {
    addTearDown(Haptics.reset);
    final fallbacks = <HapticKind>[];
    HapticsController.debugOnFallback = fallbacks.add;

    HapticsController.debugAndroidVibrate = (_) async => true;
    await HapticsController().impactForTest(HapticKind.yourTurn);
    expect(fallbacks, isEmpty);

    HapticsController.debugAndroidVibrate = (_) async => false;
    await HapticsController().impactForTest(HapticKind.yourTurn);
    expect(fallbacks, [HapticKind.yourTurn]);
  });

  test('включение вибрации сбрасывает debounce', () {
    final c = HapticsController();
    final t0 = DateTime.utc(2026, 1, 1);
    expect(c.shouldPlay(HapticKind.notify, t0), isTrue);
    c.setEnabled(true);
    expect(
      c.shouldPlay(
        HapticKind.notify,
        t0.add(const Duration(milliseconds: 20)),
      ),
      isTrue,
    );
  });

  test('хаптик yourTurn не чаще 900 мс', () {
    final c = HapticsController();
    final t0 = DateTime.utc(2026, 1, 1);
    expect(c.shouldPlay(HapticKind.yourTurn, t0), isTrue);
    expect(
      c.shouldPlay(
        HapticKind.yourTurn,
        t0.add(const Duration(milliseconds: 200)),
      ),
      isFalse,
    );
    expect(
      c.shouldPlay(
        HapticKind.notify,
        t0.add(const Duration(milliseconds: 200)),
      ),
      isTrue,
    );
    expect(
      c.shouldPlay(
        HapticKind.yourTurn,
        t0.add(const Duration(milliseconds: 900)),
      ),
      isTrue,
    );
  });

  test('категории звука и вибрация сохраняются', () async {
    SharedPreferences.setMockInitialValues({});
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(container.read(soundGamesEnabledProvider), isTrue);
    expect(container.read(soundNotificationsEnabledProvider), isTrue);
    expect(container.read(soundTurnEnabledProvider), isTrue);
    expect(container.read(hapticsEnabledProvider), isTrue);
    await container.read(soundGamesEnabledProvider.notifier).set(false);
    await container.read(hapticsEnabledProvider.notifier).set(false);
    expect(container.read(soundGamesEnabledProvider), isFalse);
    expect(container.read(hapticsEnabledProvider), isFalse);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('sound_games_enabled'), isFalse);
    expect(prefs.getBool('haptics_enabled'), isFalse);
  });
}
