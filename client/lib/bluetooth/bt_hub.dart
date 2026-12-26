import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:multigames_client/bluetooth/bt_channels.dart';
import 'package:multigames_client/bluetooth/bt_chat.dart';
import 'package:multigames_client/bluetooth/bt_game_list.dart';
import 'package:multigames_client/bluetooth/bt_games.dart';
import 'package:multigames_client/bluetooth/bt_group_chat.dart';
import 'package:multigames_client/bluetooth/bt_lobby.dart';
import 'package:multigames_client/bluetooth/bt_mesh.dart';
import 'package:multigames_client/bluetooth/bt_radio.dart';
import 'package:multigames_client/bluetooth/bt_profile_sync.dart';
import 'package:multigames_client/bluetooth/bt_table.dart';
import 'package:multigames_client/games/offline_session_hold.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Что хранит Bluetooth на телефоне: номер установки, выбор пользователя
/// и переписку.
abstract class BtStore {
  Future<String?> readString(String key);
  Future<void> writeString(String key, String value);
}

class BtMemoryStore implements BtStore {
  BtMemoryStore([Map<String, String>? initial]) : values = {...?initial};

  final Map<String, String> values;

  @override
  Future<String?> readString(String key) async => values[key];

  @override
  Future<void> writeString(String key, String value) async =>
      values[key] = value;
}

class BtPrefsStore implements BtStore {
  final Map<String, String> _fallback = {};

  @override
  Future<String?> readString(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(key);
    } catch (_) {
      return _fallback[key];
    }
  }

  @override
  Future<void> writeString(String key, String value) async {
    _fallback[key] = value;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, value);
    } catch (_) {}
  }
}

class _ChatStorage implements BtChatStorage {
  _ChatStorage(this._store);
  final BtStore _store;

  @override
  Future<String?> read() => _store.readString(btKeyChats);

  @override
  Future<void> write(String value) => _store.writeString(btKeyChats, value);
}

const String btKeyDeviceId = 'bt_device_id';
const String btKeyEnabled = 'bt_enabled';
const String btKeyChats = 'bt_chat_threads';

/// Id «себя» в офлайн-партии, когда аккаунта на телефоне нет.
const String btLocalPlayerId = 'local:player';

enum BtHubPhase {
  /// Bluetooth-режим выключен.
  off,

  /// Ждём системные разрешения и адаптер.
  starting,

  /// Ищем соседей и принимаем их.
  on,

  /// Включить не вышло: нет разрешения, Bluetooth выключен или не поддержан.
  blocked,
}

/// Профиль, под которым нас видят соседи.
@immutable
class BtProfile {
  const BtProfile({
    this.authId = '',
    this.name = '',
    this.avatarKind = 'letter',
    this.avatarValue,
    this.frameCode,
    this.frameColor,
  });

  final String authId;
  final String name;
  final String avatarKind;
  final String? avatarValue;
  final String? frameCode;
  final String? frameColor;
}

/// Точка входа в Bluetooth-режим: соседи, переписка, лобби и столы.
class BtHub extends ChangeNotifier {
  BtHub({
    required BtRadio radio,
    required this.supported,
    BtStore? store,
    BtGameAdapter? Function(String game)? games,
    Random? random,
    BtMesh Function(BtRadio radio, BtIdentity identity)? meshBuilder,
    VoidCallback? resetSessions,
    this.tableGrace = const Duration(seconds: 25),
  })  : _radio = radio,
        _resetSessions = resetSessions ?? disposeAllOfflineGameSessions,
        _store = store ?? BtPrefsStore(),
        _games = games ?? btGameAdapter,
        _random = random ?? Random(),
        _meshBuilder = meshBuilder ??
            ((radio, identity) => BtMesh(radio: radio, identity: identity));

  final BtRadio _radio;
  final BtStore _store;
  final BtGameAdapter? Function(String game) _games;
  final Random _random;
  final BtMesh Function(BtRadio radio, BtIdentity identity) _meshBuilder;
  final Duration tableGrace;

  /// Сносит прежние офлайн-партии перед новой — как каталог игр.
  final VoidCallback _resetSessions;

  /// На этой платформе Bluetooth-режим вообще возможен.
  final bool supported;

  BtMesh? _mesh;
  BtChatController? _chat;
  BtGroupChatController? _groupChat;
  BtLobby? _lobby;
  BtProfileSync? _profileSync;
  BtProfile _profile = const BtProfile();
  // Сохраняем последний флаг офлайна: радио больше от него не зависит.
  bool _offline = false;
  bool _wanted = false;
  bool _starting = false;
  bool _disposed = false;
  bool _wasInTable = false;
  Future<void>? _init;

  BtTableHost? _host;
  BtTableGuest? _guest;
  StreamSubscription<BtMessage>? _gameSub;

  final StreamController<BtTableNotice> _notices = StreamController.broadcast();

  /// Номер установки прочитан, переписка загружена.
  bool get ready => _chat != null;

  BtMesh get mesh => _mesh!;
  BtChatController get chat => _chat!;
  BtGroupChatController get groupChat => _groupChat!;
  BtLobby get lobby => _lobby!;

  BtProfileSync get profileSync => _profileSync!;

  /// Профиль аккаунта для обмена снимками (в отличие от урезанной BLE-рекламы).
  BtProfile get profile => _profile;

  /// Меняется при каждом входящем profile snap — для инвалидации UI.
  int get profileSnapSeq => _profileSnapSeq;
  int _profileSnapSeq = 0;
  final Set<String> _profileSnapPeers = {};

  /// Снимок профиля этого соседа уже приходил по открытому каналу.
  bool hasProfileSnap(String deviceId) => _profileSnapPeers.contains(deviceId);

  String? get groupChatId => btLiveGroupChatId;

  /// Личные и групповые непрочитанные. Бейдж «Сообщения» и AlertSfx
  /// в офлайне берут это число, как онлайн — весь список чатов.
  int get totalUnread {
    if (!ready) return 0;
    var sum = _chat!.totalUnread;
    for (final group in _groupChat!.chats) {
      sum += group.unread;
    }
    return sum;
  }

  /// Пользователь включил Bluetooth-режим (выбор переживает перезапуск).
  bool get wanted => _wanted;

  BtRadioState get radioState => _mesh?.radioState ?? _radio.state;

  List<BtPeer> get peers => _mesh?.peers ?? const [];

  /// Уход соперника, обрыв связи, возвращение — для подсказок на экране.
  Stream<BtTableNotice> get notices => _notices.stream;

  /// Идёт партия по Bluetooth.
  bool get inTable =>
      (_host != null && !_host!.closed) || (_guest != null && !_guest!.closed);

  BtHubPhase get phase {
    if (!supported || !_wanted || _mesh == null) {
      return BtHubPhase.off;
    }
    if (_starting) return BtHubPhase.starting;
    if (_mesh!.running && _mesh!.radioState == BtRadioState.ready) {
      return BtHubPhase.on;
    }
    return BtHubPhase.blocked;
  }

  /// Наше место за столом: под этим видят нас соседи.
  BtSeat get selfSeat {
    final identity = _mesh!.identity;
    return BtSeat(
      deviceId: identity.deviceId,
      authId: _profile.authId.isEmpty ? btLocalPlayerId : _profile.authId,
      name: identity.name,
      avatarKind: identity.avatarKind,
      avatarValue: identity.avatarValue,
    );
  }

  Future<void> init() => _init ??= _load();

  Future<void> _load() async {
    var deviceId = (await _store.readString(btKeyDeviceId)) ?? '';
    if (deviceId.isEmpty) {
      deviceId = _newDeviceId();
      await _store.writeString(btKeyDeviceId, deviceId);
    }
    _wanted = (await _store.readString(btKeyEnabled)) == '1';
    if (_disposed) return;
    final mesh = _meshBuilder(_radio, _identity(deviceId));
    final chat = BtChatController(mesh: mesh, storage: _ChatStorage(_store));
    await chat.load();
    if (_disposed) {
      chat.dispose();
      mesh.dispose();
      return;
    }
    _mesh = mesh;
    _chat = chat;
    _groupChat = BtGroupChatController(
      mesh: mesh,
      selfId: () => mesh.identity.deviceId,
    );
    _lobby = BtLobby(mesh: mesh, self: () => selfSeat, random: _random);
    _profileSync = BtProfileSync(this)..attach();
    _gameSub = mesh.on(btGameTopic).listen(_onGameMessage);
    mesh.addListener(_onChild);
    chat.addListener(_onChild);
    _groupChat!.addListener(_onChild);
    _lobby!.addListener(_onChild);
    _publishHints();
    notifyListeners();
    await _sync();
  }

  void _onChild() {
    _publishHints();
    final nowInTable = inTable;
    final leftTable = _wasInTable && !nowInTable;
    _wasInTable = nowInTable;
    if (leftTable) {
      _groupChat?.closeLive();
    }
    _syncLobbyGroupChat();
    if (!_disposed) notifyListeners();
  }

  /// Партия закончилась или игрок вышел — групповой чат больше не нужен.
  void endLiveGroupChat() {
    _groupChat?.closeLive();
    if (!_disposed) notifyListeners();
  }

  void _syncLobbyGroupChat() {
    final lobby = _lobby;
    final group = _groupChat;
    if (lobby == null || group == null || inTable) return;
    if (!lobby.active || lobby.maxPlayers <= 2 || lobby.members.length < 2) {
      final live = btLiveGroupChatId;
      if (live != null && live.contains('lobby:')) {
        group.closeLive();
      }
      return;
    }
    final id = 'lobby:${lobby.game}';
    if (group.chat(id) == null) {
      group.openLive(gameId: id, seats: lobby.members);
    } else {
      group.updateMembers(id, lobby.members);
    }
  }

  /// Профиль соседа пришёл по Bluetooth — обновить чат и список соседей.
  ///
  /// [complete] — вся передача снимка закончена: витрина, фото и аватар
  /// уже на месте. До этого карточка держит значок загрузки.
  void applyPeerProfileSnap(
    String deviceId,
    Map<String, dynamic> body, {
    bool complete = false,
  }) {
    final chat = _chat;
    final mesh = _mesh;
    if (chat != null) chat.applyProfileSnap(deviceId, body);
    mesh?.applyProfileSnap(deviceId, body);
    if (complete) _profileSnapPeers.add(deviceId);
    _profileSnapSeq++;
    if (!_disposed) notifyListeners();
  }

  void _publishHints() {
    final mesh = _mesh;
    final chat = _chat;
    if (mesh == null || chat == null || _disposed) return;
    final open = chat.openDeviceId;
    final heat = chat.heatMap();
    final lobby = _lobby;
    final inChatFocus = open != null && open.isNotEmpty;
    final hasUnsent =
        inChatFocus && (heat[open]?.unsent ?? false);
    final seekingLobbies = lobby != null &&
        (mesh.status.containsKey('lobby') ||
            !lobby.active ||
            (lobby.active && lobby.members.length <= 1));
    // Открытый диалог защищён в protected; lobbyPulse глушим только при
    // неотправленных в этой комнате, иначе статус лобби не доезжает в hello.
    final lobbyPulse = !inTable && !hasUnsent && seekingLobbies;
    mesh.setChannelHints(BtChannelHints(
      openDialog: open,
      protected: {
        ..._gamePeerIds(),
        ..._lobbyPeerIds(),
        ..._unsentPeerIds(heat),
        if (open != null && open.isNotEmpty) open,
      },
      gameActive: inTable,
      heat: heat,
      lobbyPulse: lobbyPulse,
    ));
  }

  Set<String> _gamePeerIds() {
    final ids = <String>{};
    final host = _host;
    if (host != null && !host.closed) {
      ids.addAll(host.remoteDeviceIds);
    }
    final guest = _guest;
    if (guest != null && !guest.closed && guest.hostDeviceId.isNotEmpty) {
      ids.add(guest.hostDeviceId);
    }
    return ids;
  }

  Set<String> _lobbyPeerIds() {
    final lobby = _lobby;
    if (lobby == null || !lobby.active) return const {};
    return {
      for (final member in lobby.members)
        if (member.deviceId != mesh.identity.deviceId) member.deviceId,
    };
  }

  Set<String> _unsentPeerIds(Map<String, BtPeerHeat> heat) {
    return {
      for (final entry in heat.entries)
        if (entry.value.unsent) entry.key,
    };
  }

  String _newDeviceId() {
    const alphabet = 'abcdefghijklmnopqrstuvwxyz0123456789';
    return List.generate(
      16,
      (_) => alphabet[_random.nextInt(alphabet.length)],
    ).join();
  }

  BtIdentity _identity(String deviceId) {
    // Фото профиля лежит на сервере и по Bluetooth не едет: вместо него буква.
    final portable = _profile.avatarKind != 'file';
    final name = _profile.name.trim();
    final frameCode = _profile.frameCode?.trim();
    final frameColor = _profile.frameColor?.trim();
    return BtIdentity(
      deviceId: deviceId,
      name: name.isEmpty ? 'Player ${deviceId.substring(0, 4)}' : name,
      avatarKind: portable ? _profile.avatarKind : 'letter',
      avatarValue: portable ? _profile.avatarValue : null,
      frameCode: (frameCode == null || frameCode.isEmpty) ? null : frameCode,
      frameColor:
          (frameColor == null || frameColor.isEmpty) ? null : frameColor,
      accountId:
          btIsAccountId(_profile.authId) ? _profile.authId.trim() : null,
    );
  }

  void setProfile(BtProfile profile) {
    _profile = profile;
    final mesh = _mesh;
    if (mesh != null) mesh.setIdentity(_identity(mesh.identity.deviceId));
  }

  /// Офлайн приложения: радио от этого больше не зависит, выбор нужен лобби.
  void setOffline(bool offline) {
    if (_offline == offline) return;
    _offline = offline;
    notifyListeners();
  }

  /// Включает режим. Зовём по нажатию: система может спросить разрешения.
  Future<BtHubPhase> enable() async {
    await init();
    if (!_wanted) {
      _wanted = true;
      unawaited(_store.writeString(btKeyEnabled, '1'));
    }
    await _sync(force: true);
    return phase;
  }

  Future<void> disable() async {
    await init();
    if (_wanted) {
      _wanted = false;
      unawaited(_store.writeString(btKeyEnabled, '0'));
    }
    await _sync();
  }

  Future<void> openSettings() => _radio.openSettings();

  Future<void> _sync({bool force = false}) async {
    final mesh = _mesh;
    if (mesh == null || _disposed) return;
    final shouldRun = supported && _wanted;
    if (!shouldRun) {
      if (mesh.running) {
        _lobby?.leave();
        _closeTables();
        await mesh.stop();
      }
      if (!_disposed) notifyListeners();
      return;
    }
    if (_starting || (mesh.running && !force)) return;
    _starting = true;
    notifyListeners();
    try {
      await mesh.start();
    } catch (error) {
      debugPrint('bt hub: start failed: $error');
    } finally {
      _starting = false;
      if (!_disposed) notifyListeners();
    }
  }

  /// Хост мог начать партию в тот миг, когда мы вышли из лобби. Стола у нас
  /// нет — говорим об этом, чтобы он не ждал наш ход.
  void _onGameMessage(BtMessage message) {
    if (message.body['k'] != 'view') return;
    final gameId = message.body['gid'];
    final guest = _guest;
    if (guest != null && !guest.closed && guest.gameId == gameId) return;
    unawaited(_mesh
        ?.send(message.from, btGameTopic, {'k': 'bye', 'gid': gameId})
        .catchError((_) {}));
  }

  /// Создаёт партию по итогам лобби. Возвращает адрес экрана партии или
  /// null, если стол собрать не удалось (хост пропал, игра не поддержана).
  Future<String?> openTable(BtLobbyStart start) async {
    final adapter = _games(start.game);
    final mesh = _mesh;
    if (adapter == null || mesh == null) return null;
    final settings = <String, String>{
      for (final entry in start.settings.entries)
        entry.key: '${entry.value}',
    };
    _closeTables();
    _resetSessions();
    if (start.seats.length > 2) {
      _groupChat?.openLive(gameId: start.gameId, seats: start.seats);
    }
    if (start.isHost) {
      final table = adapter.create(BtTableSetup(
        gameId: start.gameId,
        seats: start.seats,
        mySeat: 0,
        settings: settings,
      ));
      _host = BtTableHost(
        mesh: mesh,
        table: table,
        seats: start.seats,
        grace: tableGrace,
        onNotice: _notify,
      )..start();
    } else {
      final guest = BtTableGuest(
        mesh: mesh,
        hostDeviceId: start.host.deviceId,
        gameId: start.gameId,
        hostName: start.host.name,
        grace: tableGrace,
        onNotice: _notify,
      )..start();
      _guest = guest;
      final Map<String, dynamic> first;
      try {
        first = await guest.firstView();
      } on TimeoutException {
        guest.leave();
        _groupChat?.closeLive();
        return null;
      }
      if (_disposed || guest.closed || _guest != guest) {
        _groupChat?.closeLive();
        return null;
      }
      final table = adapter.create(BtTableSetup(
        gameId: start.gameId,
        seats: start.seats,
        mySeat: start.mySeat,
        settings: settings,
        guest: guest,
        firstView: first,
      ));
      guest.attach(table);
    }
    _publishHints();
    notifyListeners();
    return adapter.route(settings, players: start.seats.length);
  }

  void _notify(BtTableNotice notice) {
    if (_disposed) return;
    _notices.add(notice);
    notifyListeners();
  }

  void _closeTables() {
    _host?.close();
    _host = null;
    _guest?.leave();
    _guest = null;
    _groupChat?.closeLive();
    _publishHints();
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _closeTables();
    unawaited(_gameSub?.cancel());
    _lobby?.removeListener(notifyListeners);
    _lobby?.removeListener(_onChild);
    _profileSync?.detach();
    _lobby?.dispose();
    _chat?.removeListener(_onChild);
    _chat?.dispose();
    _groupChat?.removeListener(_onChild);
    _groupChat?.dispose();
    final mesh = _mesh;
    if (mesh != null) {
      mesh.removeListener(_onChild);
      mesh.dispose();
    }
    unawaited(_notices.close());
    super.dispose();
  }
}
