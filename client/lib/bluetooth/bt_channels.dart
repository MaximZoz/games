/// Сколько каналов держать и кого ими менять.
///
/// Радио тянет шесть живых каналов. Свободные места занимаем сразу,
/// занятые меняем по таблице: чем меньше тёплых разговоров и чем больше
/// людей рядом, тем чаще и тем больше слотов уступает место.
library;

class BtTiming {
  const BtTiming({
    this.step = const Duration(milliseconds: 500),
    this.minDwell = const Duration(seconds: 10),
    this.pauseHigh = const Duration(seconds: 30),
    this.pauseMid = const Duration(seconds: 20),
    this.pauseLow = const Duration(seconds: 15),
    this.warmRecent = const Duration(minutes: 2),
    this.inRangeFor = const Duration(seconds: 24),
  });

  /// Пауза между «снял одного» и «подключил следующего».
  final Duration step;

  /// Только что открытый канал не снимаем: очередь и ответ должны успеть.
  final Duration minDwell;

  /// 5–6 тёплых.
  final Duration pauseHigh;

  /// 3–4 тёплых.
  final Duration pauseMid;

  /// 0–2 тёплых.
  final Duration pauseLow;

  /// Сообщение за это время делает канал тёплым.
  final Duration warmRecent;

  /// Как долго реклама ещё значит «рядом», если новых сигналов нет.
  /// Дольше паузы перезапуска сканера, чтобы короткий провал не мигал статусом.
  final Duration inRangeFor;

  static const fast = BtTiming(
    step: Duration(milliseconds: 20),
    minDwell: Duration(milliseconds: 30),
    pauseHigh: Duration(milliseconds: 80),
    pauseMid: Duration(milliseconds: 50),
    pauseLow: Duration(milliseconds: 40),
    warmRecent: Duration(minutes: 2),
    inRangeFor: Duration(milliseconds: 80),
  );
}

/// Тепло переписки: сообщение за 2 минуты или хотя бы 3 за 10 минут.
bool btIsWarm({
  required DateTime? lastMessageAt,
  required int messagesIn10Min,
  required DateTime now,
  BtTiming timing = const BtTiming(),
}) {
  if (messagesIn10Min >= 3) return true;
  final last = lastMessageAt;
  if (last == null) return false;
  return now.difference(last) <= timing.warmRecent;
}

class BtRotationPlan {
  const BtRotationPlan({required this.replace, required this.pause});

  /// Сколько занятых каналов уступает место за один заход. 0 — не трогаем.
  final int replace;
  final Duration pause;
}

/// Таблица замены. [extras] — сколько ещё людей рядом, кроме шести каналов.
BtRotationPlan btRotationPlan({
  required int warm,
  required int extras,
  BtTiming timing = const BtTiming(),
}) {
  if (extras <= 0) {
    return BtRotationPlan(replace: 0, pause: timing.pauseHigh);
  }
  if (warm >= 5) {
    return BtRotationPlan(replace: 1, pause: timing.pauseHigh);
  }
  if (warm >= 3) {
    if (extras < 6) {
      return BtRotationPlan(replace: 0, pause: timing.pauseMid);
    }
    return BtRotationPlan(replace: 2, pause: timing.pauseMid);
  }
  if (extras < 8) {
    return BtRotationPlan(replace: 0, pause: timing.pauseLow);
  }
  return BtRotationPlan(replace: 4, pause: timing.pauseLow);
}

/// Чем сосед занят для выбора канала. Считает чат.
class BtPeerHeat {
  const BtPeerHeat({
    this.lastMessageAt,
    this.messagesIn10Min = 0,
    this.unsent = false,
  });

  final DateTime? lastMessageAt;
  final int messagesIn10Min;
  final bool unsent;
}

/// Подсказки чата и партии: кого не снимать и кто ждёт отправки.
class BtChannelHints {
  const BtChannelHints({
    this.openDialog,
    this.protected = const {},
    this.gameActive = false,
    this.heat = const {},
    this.lobbyPulse = false,
  });

  final String? openDialog;
  final Set<String> protected;
  final bool gameActive;
  final Map<String, BtPeerHeat> heat;

  /// Ищем или объявляем Bluetooth-лобби: соседей в радиусе набираем срочно.
  final bool lobbyPulse;
}

class BtLiveSlot {
  const BtLiveSlot({
    required this.deviceId,
    required this.connectedAt,
    this.protected = false,
    this.lastMessageAt,
    this.messagesIn10Min = 0,
  });

  final String deviceId;
  final DateTime connectedAt;
  final bool protected;
  final DateTime? lastMessageAt;
  final int messagesIn10Min;
}

class BtWaiter {
  const BtWaiter({
    required this.handle,
    this.deviceId,
    this.rssi = 0,
    this.unsent = false,
    this.opened = false,
    this.lobbyScan = false,
    this.lastLinkAt,
  });

  final String handle;
  final String? deviceId;
  final int rssi;
  final bool unsent;
  final bool opened;
  final bool lobbyScan;
  final DateTime? lastLinkAt;

  bool get known => deviceId != null && deviceId!.isNotEmpty;
  bool get urgent => lobbyScan || (known && (unsent || opened));
}

class BtSchedule {
  const BtSchedule({
    this.lastStep,
    this.holdUntil,
    this.pendingHandle,
    this.visitDials = 0,
    this.visitUnknowns = 0,
    this.visitQuota = 0,
    this.rotating = false,
    this.holdFor = Duration.zero,
  });

  final DateTime? lastStep;
  final DateTime? holdUntil;
  final String? pendingHandle;
  final int visitDials;
  final int visitUnknowns;
  final int visitQuota;
  final bool rotating;
  final Duration holdFor;

  BtSchedule copy({
    DateTime? lastStep,
    DateTime? holdUntil,
    String? pendingHandle,
    bool clearPending = false,
    bool clearHold = false,
    int? visitDials,
    int? visitUnknowns,
    int? visitQuota,
    bool? rotating,
    Duration? holdFor,
  }) {
    return BtSchedule(
      lastStep: lastStep ?? this.lastStep,
      holdUntil: clearHold ? null : (holdUntil ?? this.holdUntil),
      pendingHandle: clearPending ? null : (pendingHandle ?? this.pendingHandle),
      visitDials: visitDials ?? this.visitDials,
      visitUnknowns: visitUnknowns ?? this.visitUnknowns,
      visitQuota: visitQuota ?? this.visitQuota,
      rotating: rotating ?? this.rotating,
      holdFor: holdFor ?? this.holdFor,
    );
  }
}

class BtChoice {
  const BtChoice({this.dropId, this.dialHandle, required this.schedule});

  final String? dropId;
  final String? dialHandle;
  final BtSchedule schedule;
}

/// Один шаг: либо снять канал, либо набрать следующего, либо подождать.
BtChoice btChooseLink({
  required DateTime now,
  required int maxPeers,
  required List<BtLiveSlot> slots,
  required List<BtWaiter> waiters,
  required BtSchedule schedule,
  required bool gameActive,
  BtTiming timing = const BtTiming(),
}) {
  if (gameActive || maxPeers <= 0) {
    return BtChoice(schedule: schedule);
  }
  final urgent = _pickUrgent(waiters);
  final gap = schedule.lastStep != null &&
      now.difference(schedule.lastStep!) < timing.step;
  if (gap && urgent == null) return BtChoice(schedule: schedule);

  final occupied = slots.length;
  final pending = schedule.pendingHandle;
  if (pending != null) {
    if (occupied >= maxPeers) return BtChoice(schedule: schedule);
    final waiter = _byHandle(waiters, pending);
    if (waiter == null) {
      schedule = schedule.copy(clearPending: true);
    } else {
      return BtChoice(
        dialHandle: pending,
        schedule: _afterDial(schedule, now, waiter, timing, slots),
      );
    }
  }

  if (urgent != null) {
    if (occupied < maxPeers) {
      return BtChoice(
        dialHandle: urgent.handle,
        schedule: schedule.copy(
          lastStep: now,
          clearPending: true,
          rotating: false,
          visitDials: 0,
          visitUnknowns: 0,
          visitQuota: 0,
        ),
      );
    }
    final victim = btPickVictim(
      slots: slots,
      now: now,
      timing: timing,
      allowWarm: true,
      except: urgent.deviceId,
    );
    if (victim == null) return BtChoice(schedule: schedule);
    return BtChoice(
      dropId: victim,
      schedule: schedule.copy(lastStep: now, pendingHandle: urgent.handle),
    );
  }

  if (occupied < maxPeers) {
    final fill = _pickFill(waiters, allowUnknown: true);
    if (fill == null) return BtChoice(schedule: schedule);
    return BtChoice(
      dialHandle: fill.handle,
      schedule: schedule.copy(lastStep: now, clearPending: true),
    );
  }

  if (schedule.holdUntil != null && now.isBefore(schedule.holdUntil!)) {
    return BtChoice(schedule: schedule);
  }

  final warm = _warmCount(slots, now, timing);
  final plan = btRotationPlan(
    warm: warm,
    extras: waiters.length,
    timing: timing,
  );
  if (plan.replace <= 0) return BtChoice(schedule: schedule);

  var visit = schedule;
  if (!visit.rotating) {
    visit = visit.copy(
      rotating: true,
      visitQuota: plan.replace,
      visitDials: 0,
      visitUnknowns: 0,
      holdFor: plan.pause,
      clearHold: true,
    );
  }
  final next = _pickFill(
    waiters,
    allowUnknown: visit.visitUnknowns < 1,
  );
  if (next == null) {
    return BtChoice(
      schedule: visit.copy(
        rotating: false,
        visitDials: 0,
        visitUnknowns: 0,
        visitQuota: 0,
        holdUntil: now.add(plan.pause),
        clearPending: true,
      ),
    );
  }
  final victim = btPickVictim(
    slots: slots,
    now: now,
    timing: timing,
    allowWarm: warm >= 5,
    except: next.deviceId,
  );
  if (victim == null) {
    return BtChoice(
      schedule: visit.copy(
        rotating: false,
        visitDials: 0,
        visitUnknowns: 0,
        visitQuota: 0,
        holdUntil: now.add(plan.pause),
        clearPending: true,
      ),
    );
  }
  return BtChoice(
    dropId: victim,
    schedule: visit.copy(lastStep: now, pendingHandle: next.handle),
  );
}

class BtIncoming {
  const BtIncoming({required this.accept, this.dropId});

  final bool accept;
  final String? dropId;
}

/// Чужое входящее при полном наборе: снимаем холодный канал.
/// Все тёплые, открытый диалог и партия — входящее закрываем.
/// Соперника в партии принимаем снова, даже если набор полон.
BtIncoming btDecideIncoming({
  required bool gameActive,
  required bool alreadyConnected,
  required bool protected,
  required int occupied,
  required int maxPeers,
  required List<BtLiveSlot> slots,
  required DateTime now,
  BtTiming timing = const BtTiming(),
}) {
  if (alreadyConnected) return const BtIncoming(accept: true);
  if (gameActive) {
    return BtIncoming(accept: protected);
  }
  if (occupied < maxPeers) return const BtIncoming(accept: true);
  final victim = btPickVictim(
    slots: slots,
    now: now,
    timing: timing,
    allowWarm: false,
  );
  if (victim == null) return const BtIncoming(accept: false);
  return BtIncoming(accept: true, dropId: victim);
}

String? btPickVictim({
  required List<BtLiveSlot> slots,
  required DateTime now,
  required BtTiming timing,
  required bool allowWarm,
  String? except,
}) {
  BtLiveSlot? cold;
  BtLiveSlot? warm;
  for (final slot in slots) {
    if (slot.deviceId == except) continue;
    if (slot.protected) continue;
    if (now.difference(slot.connectedAt) < timing.minDwell) continue;
    final hot = btIsWarm(
      lastMessageAt: slot.lastMessageAt,
      messagesIn10Min: slot.messagesIn10Min,
      now: now,
      timing: timing,
    );
    if (!hot) {
      cold = _olderTalk(cold, slot);
    } else if (allowWarm) {
      warm = _olderTalk(warm, slot);
    }
  }
  return (cold ?? warm)?.deviceId;
}

BtSchedule _afterDial(
  BtSchedule schedule,
  DateTime now,
  BtWaiter waiter,
  BtTiming timing,
  List<BtLiveSlot> slots,
) {
  if (!schedule.rotating) {
    return schedule.copy(lastStep: now, clearPending: true);
  }
  final dials = schedule.visitDials + 1;
  final unknowns = schedule.visitUnknowns + (waiter.known ? 0 : 1);
  if (dials >= schedule.visitQuota) {
    final pause = schedule.holdFor == Duration.zero
        ? btRotationPlan(
            warm: _warmCount(slots, now, timing),
            extras: 1,
            timing: timing,
          ).pause
        : schedule.holdFor;
    return schedule.copy(
      lastStep: now,
      clearPending: true,
      rotating: false,
      visitDials: 0,
      visitUnknowns: 0,
      visitQuota: 0,
      holdUntil: now.add(pause),
    );
  }
  return schedule.copy(
    lastStep: now,
    clearPending: true,
    visitDials: dials,
    visitUnknowns: unknowns,
  );
}

int _warmCount(List<BtLiveSlot> slots, DateTime now, BtTiming timing) {
  var warm = 0;
  for (final slot in slots) {
    if (btIsWarm(
      lastMessageAt: slot.lastMessageAt,
      messagesIn10Min: slot.messagesIn10Min,
      now: now,
      timing: timing,
    )) {
      warm++;
    }
  }
  return warm;
}

BtWaiter? _byHandle(List<BtWaiter> waiters, String handle) {
  for (final waiter in waiters) {
    if (waiter.handle == handle) return waiter;
  }
  return null;
}

BtWaiter? _pickUrgent(List<BtWaiter> waiters) {
  BtWaiter? best;
  for (final waiter in waiters) {
    if (!waiter.urgent) continue;
    best = _preferUrgent(best, waiter);
  }
  return best;
}

BtWaiter _preferUrgent(BtWaiter? current, BtWaiter next) {
  if (current == null) return next;
  if (next.unsent != current.unsent) return next.unsent ? next : current;
  return _longerDark(current, next);
}

BtWaiter? _pickFill(List<BtWaiter> waiters, {required bool allowUnknown}) {
  BtWaiter? known;
  BtWaiter? unknown;
  for (final waiter in waiters) {
    if (waiter.urgent) continue;
    if (waiter.known) {
      known = known == null ? waiter : _longerDark(known, waiter);
    } else if (allowUnknown) {
      unknown = unknown == null ? waiter : _stronger(unknown, waiter);
    }
  }
  return known ?? unknown;
}

BtWaiter _longerDark(BtWaiter a, BtWaiter b) {
  final at = a.lastLinkAt ?? DateTime.fromMillisecondsSinceEpoch(0);
  final bt = b.lastLinkAt ?? DateTime.fromMillisecondsSinceEpoch(0);
  if (bt.isBefore(at)) return b;
  if (at.isBefore(bt)) return a;
  return a.handle.compareTo(b.handle) <= 0 ? a : b;
}

BtWaiter _stronger(BtWaiter a, BtWaiter b) {
  if (b.rssi != a.rssi) return b.rssi > a.rssi ? b : a;
  return a.handle.compareTo(b.handle) <= 0 ? a : b;
}

BtLiveSlot _olderTalk(BtLiveSlot? current, BtLiveSlot next) {
  if (current == null) return next;
  final at = current.lastMessageAt ?? DateTime.fromMillisecondsSinceEpoch(0);
  final bt = next.lastMessageAt ?? DateTime.fromMillisecondsSinceEpoch(0);
  if (bt.isBefore(at)) return next;
  if (at.isBefore(bt)) return current;
  return current.deviceId.compareTo(next.deviceId) <= 0 ? current : next;
}
