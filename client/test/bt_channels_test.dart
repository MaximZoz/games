import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/bluetooth/bt_channels.dart';

void main() {
  const timing = BtTiming();
  final t0 = DateTime.utc(2026, 1, 1, 12);

  BtLiveSlot slot(
    String id, {
    DateTime? connectedAt,
    DateTime? last,
    int recent = 0,
    bool protected = false,
  }) {
    return BtLiveSlot(
      deviceId: id,
      connectedAt: connectedAt ?? t0.subtract(const Duration(minutes: 5)),
      lastMessageAt: last,
      messagesIn10Min: recent,
      protected: protected,
    );
  }

  BtWaiter known(
    String id, {
    bool unsent = false,
    bool opened = false,
    DateTime? lastLink,
    int rssi = 0,
  }) {
    return BtWaiter(
      handle: 'h-$id',
      deviceId: id,
      unsent: unsent,
      opened: opened,
      lastLinkAt: lastLink,
      rssi: rssi,
    );
  }

  BtWaiter unknown(String handle, {int rssi = 0}) {
    return BtWaiter(handle: handle, rssi: rssi);
  }

  test('таблица замены: тепло и сколько ещё людей рядом', () {
    expect(
      btRotationPlan(warm: 6, extras: 1, timing: timing).replace,
      1,
    );
    expect(
      btRotationPlan(warm: 6, extras: 1, timing: timing).pause,
      timing.pauseHigh,
    );
    expect(btRotationPlan(warm: 4, extras: 5, timing: timing).replace, 0);
    expect(btRotationPlan(warm: 4, extras: 6, timing: timing).replace, 2);
    expect(
      btRotationPlan(warm: 4, extras: 6, timing: timing).pause,
      timing.pauseMid,
    );
    expect(btRotationPlan(warm: 1, extras: 7, timing: timing).replace, 0);
    expect(btRotationPlan(warm: 0, extras: 8, timing: timing).replace, 4);
    expect(btRotationPlan(warm: 2, extras: 0, timing: timing).replace, 0);
  });

  test('тёплый: сообщение за 2 минуты или три за 10 минут', () {
    expect(
      btIsWarm(
        lastMessageAt: t0.subtract(const Duration(seconds: 30)),
        messagesIn10Min: 1,
        now: t0,
        timing: timing,
      ),
      isTrue,
    );
    expect(
      btIsWarm(
        lastMessageAt: t0.subtract(const Duration(minutes: 5)),
        messagesIn10Min: 3,
        now: t0,
        timing: timing,
      ),
      isTrue,
    );
    expect(
      btIsWarm(
        lastMessageAt: t0.subtract(const Duration(minutes: 5)),
        messagesIn10Min: 2,
        now: t0,
        timing: timing,
      ),
      isFalse,
    );
  });

  test('lobbyScan набирает срочно, не ждёт паузу шага', () {
    final choice = btChooseLink(
      now: t0.add(const Duration(milliseconds: 100)),
      maxPeers: 6,
      slots: [slot('a')],
      waiters: [
        BtWaiter(
          handle: 'h-b',
          deviceId: 'b',
          lobbyScan: true,
          lastLinkAt: t0.subtract(const Duration(hours: 1)),
        ),
      ],
      schedule: BtSchedule(lastStep: t0),
      gameActive: false,
      timing: timing,
    );
    expect(choice.dialHandle, 'h-b');
  });

  test('свободный слот занимает неотправленное, не ждёт паузу', () {
    final choice = btChooseLink(
      now: t0,
      maxPeers: 6,
      slots: [slot('a')],
      waiters: [
        known('b', lastLink: t0.subtract(const Duration(hours: 1))),
        known('c', unsent: true),
      ],
      schedule: BtSchedule(holdUntil: t0.add(const Duration(minutes: 5))),
      gameActive: false,
      timing: timing,
    );
    expect(choice.dialHandle, 'h-c');
  });

  test('без неотправленного свободное место берёт того, с кем дольше не было связи',
      () {
    final choice = btChooseLink(
      now: t0,
      maxPeers: 6,
      slots: const [],
      waiters: [
        known('new', lastLink: t0.subtract(const Duration(minutes: 1))),
        known('old', lastLink: t0.subtract(const Duration(hours: 3))),
        unknown('h-x', rssi: 90),
      ],
      schedule: const BtSchedule(),
      gameActive: false,
      timing: timing,
    );
    expect(choice.dialHandle, 'h-old');
  });

  test('незнакомец — один, с самым сильным сигналом, и только если знакомых нет',
      () {
    final choice = btChooseLink(
      now: t0,
      maxPeers: 6,
      slots: const [],
      waiters: [
        unknown('h-weak', rssi: 10),
        unknown('h-strong', rssi: 80),
      ],
      schedule: const BtSchedule(),
      gameActive: false,
      timing: timing,
    );
    expect(choice.dialHandle, 'h-strong');
  });

  test('полный набор из шести тёплых раз в 30 секунд снимает самого давнего', () {
    final slots = [
      for (var i = 0; i < 6; i++)
        slot(
          'p$i',
          last: t0.subtract(Duration(seconds: 10 + i)),
          recent: 4,
        ),
    ];
    final first = btChooseLink(
      now: t0,
      maxPeers: 6,
      slots: slots,
      waiters: [unknown('h-new', rssi: 40)],
      schedule: const BtSchedule(),
      gameActive: false,
      timing: timing,
    );
    expect(first.dropId, 'p5');
    expect(first.dialHandle, isNull);
    expect(first.schedule.pendingHandle, 'h-new');

    final second = btChooseLink(
      now: t0.add(timing.step),
      maxPeers: 6,
      slots: slots.where((s) => s.deviceId != 'p5').toList(),
      waiters: [unknown('h-new', rssi: 40)],
      schedule: first.schedule,
      gameActive: false,
      timing: timing,
    );
    expect(second.dialHandle, 'h-new');
    expect(second.schedule.holdUntil, t0.add(timing.step).add(timing.pauseHigh));
  });

  test('тёплого снимаем сразу, только если холодному места нет и есть неотправленное',
      () {
    final slots = [
      for (var i = 0; i < 6; i++)
        slot('w$i', last: t0.subtract(Duration(minutes: i + 1)), recent: 1),
    ];
    // Сообщение старше 2 минут и меньше трёх за 10 минут — холодные.
    // Делаем всех тёплыми недавним сообщением.
    final warm = [
      for (var i = 0; i < 6; i++)
        slot(
          'w$i',
          last: t0.subtract(Duration(seconds: 20 + i)),
          recent: 1,
        ),
    ];
    final choice = btChooseLink(
      now: t0,
      maxPeers: 6,
      slots: warm,
      waiters: [known('queued', unsent: true)],
      schedule: const BtSchedule(),
      gameActive: false,
      timing: timing,
    );
    expect(choice.dropId, 'w5');
    expect(choice.schedule.pendingHandle, 'h-queued');
    expect(slots.first.deviceId, 'w0');
  });

  test('открытый диалог и свежий канал не снимаются', () {
    final choice = btChooseLink(
      now: t0,
      maxPeers: 6,
      slots: [
        slot('open', protected: true, last: t0.subtract(const Duration(hours: 2))),
        slot('young', connectedAt: t0.subtract(const Duration(seconds: 3))),
        slot('cold', last: t0.subtract(const Duration(hours: 1))),
      ],
      waiters: [known('need', unsent: true)],
      schedule: const BtSchedule(),
      gameActive: false,
      timing: timing,
    );
    // Три слота, лимит шесть: неотправленное садится в свободное место.
    expect(choice.dropId, isNull);
    expect(choice.dialHandle, 'h-need');
  });

  test('полный набор защищённых каналов не снимается ради нового соседа', () {
    final choice = btChooseLink(
      now: t0,
      maxPeers: 6,
      slots: [
        for (var i = 0; i < 6; i++) slot('p$i', protected: true),
      ],
      waiters: [unknown('h-new', rssi: 90)],
      schedule: const BtSchedule(),
      gameActive: false,
      timing: timing,
    );
    expect(choice.dropId, isNull);
    expect(choice.dialHandle, isNull);
  });

  test('при полном наборе открытый диалог не отдают под неотправленное', () {
    final choice = btChooseLink(
      now: t0,
      maxPeers: 1,
      slots: [
        slot('open', protected: true),
      ],
      waiters: [known('need', unsent: true)],
      schedule: const BtSchedule(),
      gameActive: false,
      timing: timing,
    );
    expect(choice.dropId, isNull);
    expect(choice.dialHandle, isNull);
  });

  test('входящее при всех тёплых закрывается, холодный канал отдаётся', () {
    final warm = [
      slot('a', last: t0, recent: 4),
    ];
    expect(
      btDecideIncoming(
        gameActive: false,
        alreadyConnected: false,
        protected: false,
        occupied: 1,
        maxPeers: 1,
        slots: warm,
        now: t0,
        timing: timing,
      ).accept,
      isFalse,
    );
    final cold = btDecideIncoming(
      gameActive: false,
      alreadyConnected: false,
      protected: false,
      occupied: 1,
      maxPeers: 1,
      slots: [slot('cold', last: t0.subtract(const Duration(hours: 1)))],
      now: t0,
      timing: timing,
    );
    expect(cold.accept, isTrue);
    expect(cold.dropId, 'cold');
  });

  test('в партии чужое входящее закрывается, соперник возвращается', () {
    expect(
      btDecideIncoming(
        gameActive: true,
        alreadyConnected: false,
        protected: false,
        occupied: 1,
        maxPeers: 6,
        slots: const [],
        now: t0,
      ).accept,
      isFalse,
    );
    expect(
      btDecideIncoming(
        gameActive: true,
        alreadyConnected: false,
        protected: true,
        occupied: 6,
        maxPeers: 6,
        slots: const [],
        now: t0,
      ).accept,
      isTrue,
    );
  });

  test('пока идёт партия, круг стоит', () {
    final choice = btChooseLink(
      now: t0,
      maxPeers: 6,
      slots: const [],
      waiters: [unknown('h-a', rssi: 10)],
      schedule: const BtSchedule(),
      gameActive: true,
      timing: timing,
    );
    expect(choice.dialHandle, isNull);
    expect(choice.dropId, isNull);
  });
}
