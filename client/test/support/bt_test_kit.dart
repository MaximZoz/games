import 'dart:async';

import 'package:multigames_client/bluetooth/bt_memory_radio.dart';
import 'package:multigames_client/bluetooth/bt_mesh.dart';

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

/// Устройство в подставном эфире: радио и слой соседей.
class BtTestDevice {
  BtTestDevice(BtMemoryAir air, this.id, {String? name})
      : radio = air.join('addr-$id') {
    mesh = BtMesh(
      radio: radio,
      identity: BtIdentity(deviceId: id, name: name ?? 'User $id'),
      helloTimeout: const Duration(milliseconds: 300),
      retireDelay: const Duration(milliseconds: 30),
      retryBase: const Duration(milliseconds: 20),
      yieldFor: const Duration(milliseconds: 400),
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
