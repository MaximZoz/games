import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/bluetooth/bt_codec.dart';
import 'package:multigames_client/bluetooth/bt_memory_radio.dart';
import 'package:multigames_client/bluetooth/bt_mesh.dart';
import 'package:multigames_client/bluetooth/bt_radio.dart';

import 'support/bt_test_kit.dart';

void main() {
  late BtMemoryAir air;
  final devices = <BtTestDevice>[];

  BtTestDevice device(String id, {String? name}) {
    final d = BtTestDevice(air, id, name: name);
    devices.add(d);
    return d;
  }

  setUp(() => air = BtMemoryAir());

  tearDown(() async {
    for (final d in devices) {
      await d.dispose();
    }
    devices.clear();
  });

  test('два устройства находят друг друга и видят имена', () async {
    final a = device('a', name: 'Аня');
    final b = device('b', name: 'Боря');
    expect(await a.mesh.start(), BtRadioState.ready);
    await b.mesh.start();

    await btWaitFor(
        () => a.mesh.peers.length == 1 && b.mesh.peers.length == 1);
    expect(a.mesh.peers.single.deviceId, 'b');
    expect(a.mesh.peers.single.name, 'Боря');
    expect(b.mesh.peers.single.name, 'Аня');
  });

  test('встречные соединения сводятся к одному каналу', () async {
    final a = device('a');
    final b = device('b');
    await a.mesh.start();
    await b.mesh.start();
    await btWaitFor(
        () => a.mesh.peers.length == 1 && b.mesh.peers.length == 1);
    // Лишний канал закрывается после паузы, новые не появляются.
    await btSettle(200);
    expect(air.openLinkPairs, 1);
    expect(a.mesh.peers.length, 1);
    expect(b.mesh.peers.length, 1);
  });

  test('общее физическое соединение: пара не зацикливается на разрывах',
      () async {
    air = BtMemoryAir(sharedPhysicalLink: true);
    final a = device('a');
    final b = device('b');
    var lostA = 0;
    a.mesh.peerLost.listen((_) => lostA++);
    await a.mesh.start();
    await b.mesh.start();
    await btWaitFor(
        () => a.mesh.peers.length == 1 && b.mesh.peers.length == 1);
    // Лишний канал закрылся и унёс с собой основной. Дальше соединяется
    // только устройство с меньшим id, и пара остаётся на одном канале.
    await btSettle(900);
    expect(a.mesh.isConnected('b'), isTrue);
    expect(b.mesh.isConnected('a'), isTrue);
    expect(air.openLinkPairs, 1);
    final lostBefore = lostA;
    await btSettle(600);
    expect(lostA, lostBefore, reason: 'канал больше не рвётся');
    expect(lostA, lessThanOrEqualTo(1));
  });

  test('сообщение по теме доходит и не теряется при выборе канала',
      () async {
    final a = device('a');
    final b = device('b');
    final got = <String>[];
    b.mesh.on('chat').listen((m) => got.add('${m.from}:${m.body['text']}'));
    await a.mesh.start();
    await b.mesh.start();
    await btWaitFor(() => a.mesh.isConnected('b') && b.mesh.isConnected('a'));

    // Шлём сразу, пока лишний канал ещё не закрыт.
    for (var i = 0; i < 20; i++) {
      await a.mesh.send('b', 'chat', {'text': 'm$i'});
    }
    await btWaitFor(() => got.length == 20);
    expect(got, [for (var i = 0; i < 20; i++) 'a:m$i']);
  });

  test('чат обгоняет фоновую передачу профиля', () async {
    air = BtMemoryAir(chunkDelay: const Duration(milliseconds: 2));
    final a = device('a');
    final b = device('b');
    final order = <String>[];
    b.mesh.on('profile').listen((_) => order.add('profile'));
    b.mesh.on('chat').listen((_) => order.add('chat'));
    await a.mesh.start();
    await b.mesh.start();
    await btWaitFor(() => a.mesh.isConnected('b') && b.mesh.isConnected('a'));

    final first = a.mesh.send(
      'b',
      'profile',
      {'k': 'pb', 'blob': 'x' * 1200},
      priority: BtSendPriority.low,
    );
    final second = a.mesh.send(
      'b',
      'profile',
      {'k': 'pb', 'blob': 'y' * 1200},
      priority: BtSendPriority.low,
    );
    final chat = a.mesh.send('b', 'chat', {'text': 'привет'});
    await chat;
    await btWaitFor(() => order.contains('chat'));
    expect(
      order.where((item) => item == 'profile').length,
      lessThan(2),
      reason: 'сообщение не ждёт всю фоновую очередь профиля',
    );
    await first;
    await second;
    await btWaitFor(() => order.where((item) => item == 'profile').length == 2);
  });

  test('длинное сообщение проходит через 20-байтные записи', () async {
    final a = device('a');
    final b = device('b');
    final got = <Map<String, dynamic>>[];
    b.mesh.on('view').listen((m) => got.add(m.body));
    await a.mesh.start();
    await b.mesh.start();
    await btWaitFor(() => a.mesh.isConnected('b'));

    final body = {
      'cells': [for (var i = 0; i < 900; i++) (i * 7919) % 251],
    };
    await a.mesh.send('b', 'view', body);
    await btWaitFor(() => got.isNotEmpty);
    expect(got.single, body);
  });

  test('статус соседа приходит при знакомстве и при смене', () async {
    final a = device('a');
    final b = device('b');
    a.mesh.setStatus({'lobby': 'durak'});
    await a.mesh.start();
    await b.mesh.start();
    await btWaitFor(() => b.mesh.peer('a')?.status['lobby'] == 'durak');

    a.mesh.setStatus({'lobby': 'chess'});
    await btWaitFor(() => b.mesh.peer('a')?.status['lobby'] == 'chess');
  });

  test('ушедший сосед пропадает из списка и отправка ему падает',
      () async {
    final a = device('a');
    final b = device('b');
    final lost = <String>[];
    a.mesh.peerLost.listen(lost.add);
    await a.mesh.start();
    await b.mesh.start();
    await btWaitFor(() => a.mesh.isConnected('b') && b.mesh.isConnected('a'));

    air.setReachable('addr-a', 'addr-b', false);
    await btWaitFor(() => a.mesh.peers.isEmpty && b.mesh.peers.isEmpty);
    expect(lost, ['b']);
    await expectLater(
      a.mesh.send('b', 'chat', {'text': 'x'}),
      throwsA(isA<BtPeerUnreachable>()),
    );
  });

  test('сосед возвращается после разрыва', () async {
    final a = device('a');
    final b = device('b');
    await a.mesh.start();
    await b.mesh.start();
    await btWaitFor(() => a.mesh.isConnected('b'));

    air.setReachable('addr-a', 'addr-b', false);
    await btWaitFor(() => a.mesh.peers.isEmpty && b.mesh.peers.isEmpty);
    air.setReachable('addr-a', 'addr-b', true);
    await btWaitFor(() => a.mesh.isConnected('b') && b.mesh.isConnected('a'));
  });

  test('неудачное соединение повторяется', () async {
    final a = device('a');
    final b = device('b');
    a.radio.failNextConnects = 2;
    b.radio.failNextConnects = 2;
    await a.mesh.start();
    await b.mesh.start();
    await btWaitFor(() => a.mesh.isConnected('b') && b.mesh.isConnected('a'));
  });

  test('трое видят друг друга', () async {
    final a = device('a');
    final b = device('b');
    final c = device('c');
    await a.mesh.start();
    await b.mesh.start();
    await c.mesh.start();
    await btWaitFor(() =>
        a.mesh.peers.length == 2 &&
        b.mesh.peers.length == 2 &&
        c.mesh.peers.length == 2);
    await btSettle(200);
    expect(air.openLinkPairs, 3);
  });

  test('выключенный Bluetooth: поиск стартует после включения', () async {
    final a = device('a');
    final b = device('b');
    a.radio.setState(BtRadioState.poweredOff);
    expect(await a.mesh.start(), BtRadioState.poweredOff);
    await b.mesh.start();
    await btSettle(100);
    expect(a.mesh.peers, isEmpty);

    a.radio.setState(BtRadioState.ready);
    await btWaitFor(() => a.mesh.isConnected('b') && b.mesh.isConnected('a'));
  });

  test('пауза поиска оставляет открытые каналы', () async {
    final a = device('a');
    final b = device('b');
    await a.mesh.start();
    await b.mesh.start();
    await btWaitFor(() => a.mesh.isConnected('b') && b.mesh.isConnected('a'));

    await a.mesh.setDiscovery(false);
    expect(a.radio.isScanning, isFalse);
    expect(a.radio.isAdvertising, isFalse);
    final got = <String>[];
    b.mesh.on('game').listen((m) => got.add(m.body['x'].toString()));
    await a.mesh.send('b', 'game', {'x': 1});
    await btWaitFor(() => got.length == 1);

    await a.mesh.setDiscovery(true);
    expect(a.radio.isScanning, isTrue);
    expect(a.radio.isAdvertising, isTrue);
  });

  test('поиск не оживает, если сеть остановили, пока он включался',
      () async {
    final a = device('a');
    await a.mesh.start();
    await a.mesh.setDiscovery(false);

    // Включение поиска и остановка сети идут наперегонки — так бывает,
    // когда партия закрывается вместе с выходом из режима.
    final resumed = a.mesh.setDiscovery(true);
    final stopped = a.mesh.stop();
    await resumed;
    await stopped;
    await btSettle();

    expect(a.radio.isScanning, isFalse);
    expect(a.radio.isAdvertising, isFalse);
  });

  test('поиск не оживает после освобождения сети', () async {
    final a = device('a');
    await a.mesh.start();
    await a.mesh.setDiscovery(false);

    final resumed = a.mesh.setDiscovery(true);
    a.mesh.dispose();
    await resumed;
    await btSettle();

    expect(a.radio.isScanning, isFalse);
    expect(a.radio.isAdvertising, isFalse);
  });

  test('остановка закрывает каналы у обеих сторон', () async {
    final a = device('a');
    final b = device('b');
    await a.mesh.start();
    await b.mesh.start();
    await btWaitFor(() => a.mesh.isConnected('b') && b.mesh.isConnected('a'));

    await a.mesh.stop();
    await btWaitFor(() => b.mesh.peers.isEmpty && a.mesh.peers.isEmpty);
    expect(a.radio.isAdvertising, isFalse);
  });

  test('сосед с другой версией протокола в список не попадает', () async {
    final a = device('a');
    final radio = air.join('addr-old');
    addTearDown(radio.dispose);
    await radio.startAdvertising();
    radio.incoming.listen((link) {
      // Старая сборка: здоровается чужой версией.
      link.send(_hello(version: btProtocolVersion + 1));
    });
    await a.mesh.start();
    await btSettle(200);
    expect(a.mesh.peers, isEmpty);
    expect(air.openLinkPairs, 0);
  });

  test('молчащий сосед отключается по таймауту знакомства', () async {
    final a = device('a');
    final radio = air.join('addr-mute');
    addTearDown(radio.dispose);
    await radio.startAdvertising();
    var opened = 0;
    radio.incoming.listen((_) => opened++);
    await a.mesh.start();
    await btWaitFor(() => opened > 0);
    await btWaitFor(() => air.openLinkPairs == 0);
    expect(a.mesh.peers, isEmpty);
  });

  test('короткий обрыв не делает соседа «не рядом», канал поднимается сразу',
      () async {
    final a = device('a');
    final b = device('b');
    await a.mesh.start();
    await b.mesh.start();
    await btWaitFor(() => a.mesh.isConnected('b') && b.mesh.isConnected('a'));
    expect(a.mesh.isInRange('b'), isTrue);

    air.setReachable('addr-a', 'addr-b', false);
    await btWaitFor(() => !a.mesh.isConnected('b'));
    expect(a.mesh.isInRange('b'), isTrue,
        reason: 'сразу после обрыва сосед ещё считается рядом');

    air.setReachable('addr-a', 'addr-b', true);
    await btWaitFor(() => a.mesh.isConnected('b') && b.mesh.isConnected('a'));
    expect(a.mesh.isInRange('b'), isTrue);
  });

  test('открытый канал между двумя рядом не рвётся, пока оба на связи',
      () async {
    final a = device('a');
    final b = device('b');
    await a.mesh.start();
    await b.mesh.start();
    await btWaitFor(() => a.mesh.isConnected('b') && b.mesh.isConnected('a'));
    var lost = 0;
    a.mesh.peerLost.listen((_) => lost++);
    await btSettle(500);
    expect(lost, 0);
    expect(a.mesh.isConnected('b'), isTrue);
    expect(b.mesh.isConnected('a'), isTrue);
  });

  test('восьмой сосед не получает седьмой канал', () async {
    final devices = [for (var i = 0; i < 8; i++) device('n$i')];
    for (final item in devices) {
      await item.mesh.start();
    }
    await btWaitFor(
      () =>
          devices.every((item) => item.mesh.peers.length <= 6) &&
          devices.any((item) => item.mesh.peers.length == 6),
      timeout: const Duration(seconds: 15),
      reason: 'шесть каналов должны заполниться и не вырасти до семи',
    );
  });
}

Uint8List _hello({required int version}) => btEncodeMessage({
      't': '_hello',
      'v': version,
      'id': 'old',
      'n': 'Old build',
    });
