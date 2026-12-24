import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:multigames_client/core/api_config.dart';
import 'package:multigames_client/core/connectivity_stub.dart'
    if (dart.library.html) 'package:multigames_client/core/connectivity_web.dart'
    if (dart.library.js_interop) 'package:multigames_client/core/connectivity_web.dart';
import 'package:multigames_client/core/offline_reachability.dart';
import 'package:multigames_client/core/server_link.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _keyOfflinePreference = 'offline_mode_preference';
const _keyLastOfflineOfferMs = 'offline_mode_last_offer_ms';

/// Ручной выбор в настройках.
enum OfflinePreference {
  /// Онлайн: при наличии сети — онлайн, при потере — офлайн.
  online,

  /// Принудительный офлайн (даже при интернете).
  offline,
}

/// Почему сейчас нельзя включить онлайн (для тоста в настройках).
enum OnlineUnavailableReason {
  /// Сеть и API доступны.
  none,

  /// Нет сети на устройстве.
  noInternet,

  /// Сеть есть, но API/сервер недоступен.
  serverUnreachable,
}

/// Сводка режима для UI и репозиториев.
class OfflineModeState {
  const OfflineModeState({
    required this.preference,
    required this.deviceOnline,
    required this.serverReachable,
    this.slowNetwork = false,
  });

  final OfflinePreference preference;

  /// Браузер/ОС считают устройство онлайн.
  final bool deviceOnline;

  /// Probe `/api/start` успешен.
  final bool serverReachable;

  /// Сеть есть, но ответы стабильно медленные (VPN / плохой канал).
  final bool slowNetwork;

  /// Можно работать с API.
  bool get hasNetwork => deviceOnline && serverReachable;

  /// Офлайн только по явному выбору пользователя — сеть сама не переключает.
  bool get isOffline => preference == OfflinePreference.offline;

  /// Долго нет сети или она слишком медленная — можно предложить офлайн.
  bool get shouldOfferOffline =>
      preference == OfflinePreference.online &&
      (!hasNetwork || slowNetwork);

  /// Офлайн уже выбран, а сервер снова отвечает — можно предложить онлайн.
  /// Само приложение режим не переключает.
  bool get shouldOfferOnline =>
      preference == OfflinePreference.offline && hasNetwork;

  OnlineUnavailableReason get onlineUnavailableReason {
    if (!deviceOnline) return OnlineUnavailableReason.noInternet;
    if (!serverReachable) return OnlineUnavailableReason.serverUnreachable;
    return OnlineUnavailableReason.none;
  }

  OfflineModeState copyWith({
    OfflinePreference? preference,
    bool? deviceOnline,
    bool? serverReachable,
    bool? slowNetwork,
  }) {
    return OfflineModeState(
      preference: preference ?? this.preference,
      deviceOnline: deviceOnline ?? this.deviceOnline,
      serverReachable: serverReachable ?? this.serverReachable,
      slowNetwork: slowNetwork ?? this.slowNetwork,
    );
  }
}

final offlineModeProvider =
    StateNotifierProvider<OfflineModeNotifier, OfflineModeState>((ref) {
  return OfflineModeNotifier();
});

/// Офлайн-флаг для [ServerLink] ещё до первого кадра. Провайдер читает
/// настройку позже, и без этого первые запросы холодного старта уходили
/// в сеть, хотя пользователь оставил приложение в офлайне.
Future<void> primeOfflinePreference() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getString(_keyOfflinePreference) == 'offline') {
      ServerLink.instance.offline = true;
    }
  } catch (_) {}
}

/// Удобный флаг: сейчас офлайн.
final isOfflineProvider = Provider<bool>((ref) {
  return ref.watch(offlineModeProvider).isOffline;
});

class OfflineModeNotifier extends StateNotifier<OfflineModeState> {
  OfflineModeNotifier({bool autostart = true})
      : super(OfflineModeState(
          preference: OfflinePreference.online,
          deviceOnline: readDeviceOnline(),
          serverReachable: readDeviceOnline(),
        )) {
    _reachability = OfflineReachability(
      deviceOnline: state.deviceOnline,
      serverReachable: state.serverReachable,
    );
    _resumeObserver = _AppResumeObserver(_onAppResumed);
    WidgetsBinding.instance.addObserver(_resumeObserver);
    // В тестах очередь покупок не должна дергать сеть и таймеры проб.
    if (autostart) _init();
  }

  late final OfflineReachability _reachability;
  late final _AppResumeObserver _resumeObserver;
  StreamSubscription<bool>? _deviceSub;
  Timer? _probeTimer;
  Timer? _deviceOfflineHold;
  int _probeGen = 0;
  bool _disposed = false;

  Future<void> _init() async {
    await _loadPreference();
    _deviceSub = deviceOnlineStream().listen(_onDeviceOnlineChanged);
    unawaited(_probeReachable());
  }

  void _onDeviceOnlineChanged(bool online) {
    if (_disposed) return;
    _deviceOfflineHold?.cancel();
    _deviceOfflineHold = null;
    if (online) {
      _reachability.onDeviceOnline();
      _publishReachability();
      unawaited(_probeReachable());
      return;
    }
    _reachability.onDeviceOfflineReported();
    _deviceOfflineHold = Timer(OfflineReachability.deviceOfflineHold, () {
      if (_disposed) return;
      _reachability.confirmDeviceOffline();
      _publishReachability();
      _scheduleNextProbe();
    });
  }

  void _onAppResumed() {
    if (_disposed) return;
    if (readDeviceOnline()) {
      _deviceOfflineHold?.cancel();
      _deviceOfflineHold = null;
      _reachability.onDeviceOnline();
      _publishReachability();
    }
    unawaited(_probeReachable());
  }

  void _publishReachability() {
    if (_disposed) return;
    if (state.deviceOnline == _reachability.deviceOnline &&
        state.serverReachable == _reachability.serverReachable &&
        state.slowNetwork == _reachability.slowNetwork) {
      return;
    }
    state = state.copyWith(
      deviceOnline: _reachability.deviceOnline,
      serverReachable: _reachability.serverReachable,
      slowNetwork: _reachability.slowNetwork,
    );
    _syncOnlineOfferHold();
  }

  static const offerCooldown = Duration(hours: 6);

  /// Короткое появление связи не открывает предложение сразу.
  static const onlineOfferHold = Duration(seconds: 8);

  Timer? _onlineOfferHold;
  bool _onlineOfferArmed = false;
  bool _onlineOfferConsumed = false;

  /// Связь держится достаточно долго, чтобы предложить онлайн.
  bool get onlineOfferReady =>
      state.shouldOfferOnline && _onlineOfferArmed && !_onlineOfferConsumed;

  /// Слот на всплывашку: не чаще [offerCooldown] и только при плохой сети.
  Future<bool> consumeOfflineOffer() async {
    if (!state.shouldOfferOffline) return false;
    final prefs = await SharedPreferences.getInstance();
    final last = prefs.getInt(_keyLastOfflineOfferMs) ?? 0;
    final now = DateTime.now().millisecondsSinceEpoch;
    if (last > 0 && now - last < offerCooldown.inMilliseconds) {
      return false;
    }
    await prefs.setInt(_keyLastOfflineOfferMs, now);
    return true;
  }

  /// Один показ предложения онлайна на текущий возврат связи.
  bool consumeOnlineOffer() {
    if (!onlineOfferReady) return false;
    _onlineOfferConsumed = true;
    return true;
  }

  void _syncOnlineOfferHold() {
    if (_disposed) return;
    if (!state.shouldOfferOnline) {
      _onlineOfferHold?.cancel();
      _onlineOfferHold = null;
      _onlineOfferArmed = false;
      _onlineOfferConsumed = false;
      return;
    }
    if (_onlineOfferArmed || _onlineOfferConsumed) return;
    if (_onlineOfferHold != null) return;
    _onlineOfferHold = Timer(onlineOfferHold, () {
      _onlineOfferHold = null;
      if (_disposed || !state.shouldOfferOnline) return;
      _onlineOfferArmed = true;
      // Тот же state, новый флаг: слушатели видят, что пора предложить онлайн.
      state = state.copyWith();
    });
  }

  void _scheduleNextProbe() {
    _probeTimer?.cancel();
    if (_disposed) return;
    _probeTimer = Timer(_reachability.nextProbeInterval, () {
      unawaited(_probeReachable());
    });
  }

  Future<void> _loadPreference() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyOfflinePreference);
    final preference = raw == 'offline'
        ? OfflinePreference.offline
        : OfflinePreference.online;
    if (_disposed) return;
    final deviceOnline = readDeviceOnline();
    if (deviceOnline) {
      _reachability.onDeviceOnline();
    }
    ServerLink.instance.offline = preference == OfflinePreference.offline;
    state = state.copyWith(
      preference: preference,
      deviceOnline: _reachability.deviceOnline,
    );
    _syncOnlineOfferHold();
  }

  Future<void> setPreference(OfflinePreference preference) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _keyOfflinePreference,
      preference == OfflinePreference.offline ? 'offline' : 'online',
    );
    if (_disposed) return;
    // До смены state: слушатели сразу идут в API и уже видят новый режим.
    ServerLink.instance.offline = preference == OfflinePreference.offline;
    state = state.copyWith(preference: preference);
    _syncOnlineOfferHold();
    if (preference == OfflinePreference.online) {
      unawaited(_probeReachable());
    }
  }

  /// Попытка выйти в онлайн. `null` — ок; иначе причина для тоста.
  Future<OnlineUnavailableReason?> tryGoOnline() async {
    await _probeReachable(immediateFailure: true);
    if (_disposed) return OnlineUnavailableReason.serverUnreachable;
    final reason = state.onlineUnavailableReason;
    if (reason != OnlineUnavailableReason.none) {
      return reason;
    }
    await setPreference(OfflinePreference.online);
    return null;
  }

  /// Лёгкая проверка доступности API.
  Future<void> _probeReachable({bool immediateFailure = false}) async {
    final gen = ++_probeGen;
    final osOnline = readDeviceOnline();
    // Нативный stub всегда online; на web — navigator.onLine.
    if (!osOnline && !immediateFailure) {
      // Короткий offline-ивент: HTTP всё равно упадёт, ждём hold.
      _scheduleNextProbe();
      return;
    }
    if (!osOnline && !_reachability.deviceOnline) {
      _reachability.onProbeFailure(immediate: immediateFailure);
      if (gen != _probeGen || _disposed) return;
      _publishReachability();
      _scheduleNextProbe();
      return;
    }
    try {
      final started = DateTime.now();
      final res = await http
          .get(Uri.parse('$apiBaseUrl/api/start'))
          .timeout(OfflineReachability.probeTimeout);
      if (gen != _probeGen || _disposed) return;
      final ok = res.statusCode >= 200 && res.statusCode < 500;
      if (ok) {
        _reachability.onProbeSuccess(
          elapsed: DateTime.now().difference(started),
        );
      } else {
        _reachability.onProbeFailure(immediate: immediateFailure);
      }
      _publishReachability();
    } catch (_) {
      if (gen != _probeGen || _disposed) return;
      _reachability.onProbeFailure(immediate: immediateFailure);
      _publishReachability();
    }
    if (gen != _probeGen || _disposed) return;
    _scheduleNextProbe();
  }

  /// Принудительно перепроверить сеть (после всплывашки / возврата в приложение).
  Future<void> refreshConnectivity() => _probeReachable();

  /// Сразу проверить сервер. Один провал уже считается потерей связи:
  /// так запрос к API подтверждает сбой перед диалогом «нет связи».
  ///
  /// Результат берём из своего запроса, а не из [state]: фоновая проверка
  /// может стартовать параллельно и оставить в state старое значение.
  Future<bool> checkServerNow() async {
    final gen = ++_probeGen;
    _probeTimer?.cancel();
    var ok = false;
    var elapsed = Duration.zero;
    if (readDeviceOnline()) {
      try {
        final started = DateTime.now();
        final res = await http
            .get(Uri.parse('$apiBaseUrl/api/start'))
            .timeout(OfflineReachability.probeTimeout);
        elapsed = DateTime.now().difference(started);
        ok = res.statusCode >= 200 && res.statusCode < 500;
      } catch (_) {
        ok = false;
      }
    }
    if (_disposed) return false;
    if (ok) {
      _reachability.onProbeSuccess(elapsed: elapsed);
    } else {
      _reachability.onProbeFailure(immediate: true);
    }
    _publishReachability();
    if (gen == _probeGen) _scheduleNextProbe();
    return ok;
  }

  @override
  void dispose() {
    _disposed = true;
    ServerLink.instance.offline = false;
    WidgetsBinding.instance.removeObserver(_resumeObserver);
    _deviceSub?.cancel();
    _probeTimer?.cancel();
    _deviceOfflineHold?.cancel();
    _onlineOfferHold?.cancel();
    super.dispose();
  }
}

class _AppResumeObserver with WidgetsBindingObserver {
  _AppResumeObserver(this.onResumed);

  final VoidCallback onResumed;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) onResumed();
  }
}
