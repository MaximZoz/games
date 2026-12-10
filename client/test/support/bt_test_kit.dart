import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:multigames_client/bluetooth/bt_channels.dart';
import 'package:multigames_client/bluetooth/bt_games.dart';
import 'package:multigames_client/bluetooth/bt_memory_radio.dart';
import 'package:multigames_client/bluetooth/bt_mesh.dart';
import 'package:multigames_client/bluetooth/bt_radio.dart';
import 'package:multigames_client/bluetooth/bt_table.dart';

/// Ждёт условие, пока тикает настоящий цикл событий.
Future<void> btWaitFor(
  bool Function() condition, {
  Duration timeout = const Duration(seconds: 5),
  String? reason,
}) async {
  final deadline = DateTime.now().add(timeout);
  while (!condition()) {
    if (DateTime.now().isAfter(deadline)) {
      throw TimeoutException(reason ?? 'condition was not met', timeout);
    }
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
}

Future<void> btSettle([int milliseconds = 60]) =>
    Future<void>.delayed(Duration(milliseconds: milliseconds));

/// Слой соседей с короткими паузами — тесты не ждут настоящих секунд.
BtMesh btFastMesh(BtRadio radio, BtIdentity identity) => BtMesh(
      radio: radio,
      identity: identity,
      helloTimeout: const Duration(milliseconds: 300),
      retireDelay: const Duration(milliseconds: 30),
      retryBase: const Duration(milliseconds: 20),
      yieldFor: const Duration(milliseconds: 400),
      timing: BtTiming.fast,
    );

/// Устройство в подставном эфире: радио и слой соседей.
class BtTestDevice {
  BtTestDevice(BtMemoryAir air, this.id, {String? name})
      : radio = air.join('addr-$id') {
    mesh = btFastMesh(
      radio,
      BtIdentity(deviceId: id, name: name ?? 'User $id'),
    );
  }

  final String id;
  final BtMemoryRadio radio;
  late final BtMesh mesh;

  Future<void> dispose() async {
    mesh.dispose();
    await radio.dispose();
  }
}

/// Одна партия по Bluetooth на нескольких устройствах в подставном эфире.
/// Место 0 — хост, остальные — гости; у каждого свой стол и свой аккаунт.
class BtTestTables<T extends BtTable> {
  BtTestTables._(this.air, this.devices, this.seats);

  final BtMemoryAir air;
  final List<BtTestDevice> devices;
  final List<BtSeat> seats;
  final List<T> tables = [];
  final List<BtTableNotice> notices = [];
  late final BtTableHost host;
  final List<BtTableGuest> guests = [];

  static const String gameId = 'offline:test:bt1';

  static Future<BtTestTables<T>> open<T extends BtTable>(
    BtGameAdapter adapter, {
    int players = 2,
    Map<String, String> settings = const {},
    Duration grace = const Duration(milliseconds: 300),
  }) async {
    final air = BtMemoryAir();
    final devices = [
      for (var i = 0; i < players; i++)
        BtTestDevice(air, 'dev$i', name: 'Player $i'),
    ];
    for (final device in devices) {
      await device.mesh.start();
    }
    await btWaitFor(
      () => devices.every((d) => d.mesh.peers.length == players - 1),
      reason: 'devices did not meet',
    );
    final seats = [
      for (var i = 0; i < players; i++)
        BtSeat(deviceId: 'dev$i', authId: 'user-$i', name: 'Player $i'),
    ];
    final result = BtTestTables<T>._(air, devices, seats);
    final hostTable = adapter.create(BtTableSetup(
      gameId: gameId,
      seats: seats,
      mySeat: 0,
      settings: settings,
    )) as T;
    result.tables.add(hostTable);
    result.host = BtTableHost(
      mesh: devices.first.mesh,
      table: hostTable,
      seats: seats,
      grace: grace,
      onNotice: result.notices.add,
    )..start();
    for (var seat = 1; seat < players; seat++) {
      final guest = BtTableGuest(
        mesh: devices[seat].mesh,
        hostDeviceId: 'dev0',
        gameId: gameId,
        hostName: 'Player 0',
        grace: grace,
        ackTimeout: const Duration(seconds: 2),
        onNotice: result.notices.add,
      )..start();
      result.guests.add(guest);
      final first = await guest.firstView(timeout: const Duration(seconds: 3));
      final table = adapter.create(BtTableSetup(
        gameId: gameId,
        seats: seats,
        mySeat: seat,
        settings: settings,
        guest: guest,
        firstView: first,
      )) as T;
      guest.attach(table);
      result.tables.add(table);
    }
    return result;
  }

  T get hostTable => tables.first;

  Future<void> dispose() async {
    for (final table in tables.reversed) {
      (table as ChangeNotifier).dispose();
    }
    await btSettle(20);
    for (final device in devices) {
      await device.dispose();
    }
  }
}

/// Стол без эфира: гости связаны с хостом напрямую. Для тестов экранов —
/// там время подставное, и ждать настоящий эфир нельзя.
class BtDirectTables<T extends BtTable> {
  BtDirectTables(
    BtGameAdapter adapter, {
    required String gameId,
    int players = 2,
    Map<String, String> settings = const {},
  }) : seats = [
          for (var i = 0; i < players; i++)
            BtSeat(deviceId: 'dev$i', authId: 'user-$i', name: 'Player $i'),
        ] {
    final host = adapter.create(BtTableSetup(
      gameId: gameId,
      seats: seats,
      mySeat: 0,
      settings: settings,
    )) as T;
    tables.add(host);
    for (var seat = 1; seat < players; seat++) {
      final port = _BtDirectPort(host, seat);
      // Реестр партий один на процесс: у гостя свой id, чтобы обе стороны
      // жили в одном тесте.
      final table = adapter.create(BtTableSetup(
        gameId: '$gameId-guest$seat',
        seats: seats,
        mySeat: seat,
        settings: settings,
        guest: port,
        firstView: _viewFor(host, seat),
      )) as T;
      tables.add(table);
      void push() => table.btShow(_viewFor(host, seat));
      host.addListener(push);
      _detach.add(() => host.removeListener(push));
    }
  }

  final List<BtSeat> seats;
  final List<T> tables = [];
  final List<VoidCallback> _detach = [];

  T get host => tables.first;

  T guest([int seat = 1]) => tables[seat];

  Map<String, dynamic> _viewFor(T host, int seat) {
    final view = btMapIds(host.btView(seat), {
      seats[0].authId: seats[0].publicId,
      seats[seat].publicId: seats[seat].authId,
    });
    return view as Map<String, dynamic>;
  }

  void dispose() {
    for (final detach in _detach) {
      detach();
    }
    for (final table in tables.reversed) {
      (table as ChangeNotifier).dispose();
    }
  }
}

class _BtDirectPort implements BtGuestPort {
  _BtDirectPort(this.host, this.seat);

  final BtTable host;
  final int seat;

  @override
  Future<void> act(Map<String, dynamic> action) => host.btAct(seat, action);
}
