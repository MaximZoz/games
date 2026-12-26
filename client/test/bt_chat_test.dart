import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/bluetooth/bt_chat.dart';
import 'package:multigames_client/bluetooth/bt_memory_radio.dart';
import 'package:multigames_client/bluetooth/bt_mesh.dart';
import 'package:multigames_client/bluetooth/bt_sync.dart';
import 'package:multigames_client/chats/bt_chat_bridge.dart';

import 'support/bt_test_kit.dart';

class _Phone {
  _Phone(
    BtMemoryAir air,
    String id, {
    String? name,
    BtMemoryChatStorage? disk,
    DateTime Function()? now,
  })  : device = BtTestDevice(air, id, name: name),
        disk = disk ?? BtMemoryChatStorage() {
    chat = BtChatController(
      mesh: device.mesh,
      storage: this.disk,
      now: now,
    );
  }

  final BtTestDevice device;
  final BtMemoryChatStorage disk;
  late final BtChatController chat;

  Future<void> start() async {
    await chat.load();
    await device.mesh.start();
  }

  Future<void> dispose() async {
    chat.dispose();
    await device.dispose();
  }
}

void main() {
  late BtMemoryAir air;
  final phones = <_Phone>[];

  _Phone phone(
    String id, {
    String? name,
    BtMemoryChatStorage? disk,
    DateTime Function()? now,
  }) {
    final p = _Phone(air, id, name: name, disk: disk, now: now);
    phones.add(p);
    return p;
  }

  Future<void> meet(_Phone a, _Phone b) => btWaitFor(() =>
      a.device.mesh.isConnected(b.device.id) &&
      b.device.mesh.isConnected(a.device.id));

  setUp(() => air = BtMemoryAir());

  tearDown(() async {
    for (final p in phones) {
      await p.dispose();
    }
    phones.clear();
  });

  test('сосед без переписки виден в списке, сообщение доходит', () async {
    final a = phone('a', name: 'Аня');
    final b = phone('b', name: 'Боря');
    await a.start();
    await b.start();
    await meet(a, b);

    expect(a.chat.entries.single.name, 'Боря');
    expect(a.chat.entries.single.nearby, isTrue);
    expect(a.chat.entries.single.last, isNull);

    expect(a.chat.send('b', '  Привет!  '), isTrue);
    await btWaitFor(() => b.chat.messages('a').length == 1);
    final got = b.chat.messages('a').single;
    expect(got.text, 'Привет!');
    expect(got.mine, isFalse);
    expect(b.chat.entries.single.unread, 1);
    expect(b.chat.totalUnread, 1);
  });

  test('статус: ждёт → доставлено → прочитано', () async {
    final a = phone('a');
    final b = phone('b');
    await a.start();
    await b.start();
    await meet(a, b);

    a.chat.send('b', 'раз');
    await btWaitFor(
        () => a.chat.messages('b').single.state == BtChatState.delivered);

    b.chat.open('a');
    await btWaitFor(
        () => a.chat.messages('b').single.state == BtChatState.read);
    expect(b.chat.totalUnread, 0);

    // Переписка открыта: новое входящее сразу прочитано.
    a.chat.send('b', 'два');
    await btWaitFor(() => a.chat.messages('b').last.state == BtChatState.read);
    expect(b.chat.totalUnread, 0);
  });

  test('пустой текст не отправляется, длинный обрезается', () async {
    final a = phone('a');
    await a.start();
    expect(a.chat.send('b', '   '), isFalse);
    expect(a.chat.messages('b'), isEmpty);
    a.chat.send('b', 'я' * (btChatMaxTextLength + 50));
    expect(a.chat.messages('b').single.text.length, btChatMaxTextLength);
  });

  test('сообщение ждёт собеседника и уходит, когда он появился', () async {
    final a = phone('a');
    final b = phone('b');
    await a.start();
    await b.start();
    await meet(a, b);
    air.setReachable('addr-a', 'addr-b', false);
    await btWaitFor(() => a.device.mesh.peers.isEmpty);

    a.chat.send('b', 'ты где?');
    a.chat.send('b', 'ау');
    await btSettle();
    expect(a.chat.messages('b').map((m) => m.state),
        everyElement(BtChatState.waiting));
    await btWaitFor(() => a.chat.entries.single.nearby == false);

    air.setReachable('addr-a', 'addr-b', true);
    await btWaitFor(() => b.chat.messages('a').length == 2);
    expect(b.chat.messages('a').map((m) => m.text), ['ты где?', 'ау']);
    await btWaitFor(() => a.chat.messages('b')
        .every((m) => m.state == BtChatState.delivered));
  });

  test('повтор после обрыва не дублирует сообщение у получателя', () async {
    final a = phone('a');
    final b = phone('b');
    await a.start();
    await b.start();
    await meet(a, b);
    a.chat.send('b', 'одно');
    await btWaitFor(() => b.chat.messages('a').length == 1);
    await btWaitFor(
        () => a.chat.messages('b').single.state == BtChatState.delivered);

    // Диск отправителя помнит «ушло, но не подтверждено».
    final disk = BtMemoryChatStorage()
      ..value = a.disk.value!.replaceAll('"s":"delivered"', '"s":"sent"');
    air.setReachable('addr-a', 'addr-b', false);
    await btWaitFor(() => b.device.mesh.peers.isEmpty);
    await a.dispose();
    phones.remove(a);
    air.setReachable('addr-a', 'addr-b', true);

    final again = phone('a', disk: disk);
    await again.start();
    await meet(again, b);
    await btWaitFor(() =>
        again.chat.messages('b').single.state == BtChatState.delivered);
    expect(b.chat.messages('a').length, 1);
  });

  test('переписка переживает перезапуск', () async {
    final a = phone('a');
    final b = phone('b', name: 'Боря');
    await a.start();
    await b.start();
    await meet(a, b);
    a.chat.send('b', 'привет');
    b.chat.send('a', 'здорово');
    await btWaitFor(() =>
        a.chat.messages('b').length == 2 &&
        a.chat.messages('b').first.state == BtChatState.delivered);
    await btSettle();

    final disk = a.disk;
    await a.dispose();
    phones.remove(a);
    await b.dispose();
    phones.remove(b);

    final again = phone('a', disk: disk);
    await again.chat.load();
    final entry = again.chat.entries.single;
    expect(entry.name, 'Боря');
    expect(entry.nearby, isFalse);
    expect(entry.unread, 1);
    expect(again.chat.messages('b').map((m) => m.text),
        ['привет', 'здорово']);
  });

  test('соседи рядом идут первыми, дальше по свежести', () async {
    final a = phone('a');
    final b = phone('b', name: 'Боря');
    final c = phone('c', name: 'Вика');
    await a.start();
    await b.start();
    await c.start();
    await meet(a, b);
    await meet(a, c);
    a.chat.send('b', 'старое');
    await btSettle(20);
    a.chat.send('c', 'новое');
    expect(a.chat.entries.map((e) => e.name), ['Вика', 'Боря']);

    air.setReachable('addr-a', 'addr-c', false);
    await btWaitFor(() => !a.device.mesh.isConnected('c'));
    await btWaitFor(() => a.chat.entry('c').nearby == false);
    expect(a.chat.entries.map((e) => e.name), ['Боря', 'Вика']);
  });

  test('удалённая переписка пропадает, сосед остаётся в списке', () async {
    final a = phone('a');
    final b = phone('b');
    await a.start();
    await b.start();
    await meet(a, b);
    a.chat.send('b', 'текст');
    a.chat.deleteThread('b');
    expect(a.chat.messages('b'), isEmpty);
    expect(a.chat.entries.single.nearby, isTrue);
  });

  test('фото уходит, даже если закрыть переписку', () async {
    final a = phone('a');
    final b = phone('b');
    await a.start();
    await b.start();
    await meet(a, b);

    a.chat.open('b');
    const img = 'aGVsbG8=';
    expect(
      a.chat.send('b', '', imageBase64: img, imageMime: 'image/jpeg'),
      isTrue,
    );
    a.chat.close('b');
    await btWaitFor(() => b.chat.messages('a').any((m) => m.hasImage));
    expect(b.chat.messages('a').single.imageBase64, img);
    expect(a.chat.messages('b').single.state, isNot(BtChatState.waiting));
  });

  test('картинка доходит по Bluetooth и переживает перезапуск', () async {
    final a = phone('a');
    final b = phone('b');
    await a.start();
    await b.start();
    await meet(a, b);

    const img = 'aGVsbG8='; // "hello"
    expect(
      a.chat.send('b', 'смотри', imageBase64: img, imageMime: 'image/jpeg'),
      isTrue,
    );
    await btWaitFor(() => b.chat.messages('a').length == 1);
    final got = b.chat.messages('a').single;
    expect(got.text, 'смотри');
    expect(got.hasImage, isTrue);
    expect(got.imageBase64, img);
    expect(got.imageMime, 'image/jpeg');

    final disk = a.disk;
    await a.dispose();
    phones.remove(a);
    final again = phone('a', disk: disk);
    await again.chat.load();
    final saved = again.chat.messages('b').single;
    expect(saved.hasImage, isTrue);
    expect(saved.imageBase64, img);
    expect(saved.toJson().containsKey('imgs'), isFalse);
  });

  test('до трёх фото уходят одним сообщением и переживают перезапуск', () async {
    final a = phone('a');
    final b = phone('b');
    await a.start();
    await b.start();
    await meet(a, b);

    expect(
      a.chat.send(
        'b',
        'смотри',
        images: const [
          BtChatImage(base64: 'YQ==', mime: 'image/jpeg'),
          BtChatImage(base64: 'Yg==', mime: 'image/png'),
          BtChatImage(base64: 'Yw=='),
          BtChatImage(base64: 'ZA=='),
        ],
      ),
      isTrue,
    );
    final mine = a.chat.messages('b').single;
    expect(mine.imageCount, 3);
    expect(mine.images.map((e) => e.base64), ['YQ==', 'Yg==', 'Yw==']);
    expect(mine.imageBase64, 'YQ==');
    expect(mine.toJson()['imgs'], hasLength(3));

    await btWaitFor(() => b.chat.messages('a').length == 1);
    final got = b.chat.messages('a').single;
    expect(got.text, 'смотри');
    expect(got.imageCount, 3);
    expect(got.images.map((e) => e.mime), [
      'image/jpeg',
      'image/png',
      'image/jpeg',
    ]);

    final disk = a.disk;
    await a.dispose();
    phones.remove(a);
    final again = phone('a', disk: disk);
    await again.chat.load();
    final saved = again.chat.messages('b').single;
    expect(saved.images.map((e) => e.base64), ['YQ==', 'Yg==', 'Yw==']);
  });

  test('битое фото в альбоме не отправляет сообщение', () async {
    final a = phone('a');
    final b = phone('b');
    await a.start();
    await b.start();
    await meet(a, b);

    expect(
      a.chat.send(
        'b',
        'нет',
        images: const [
          BtChatImage(base64: 'YQ=='),
          BtChatImage(base64: '***'),
        ],
      ),
      isFalse,
    );
    expect(a.chat.messages('b'), isEmpty);
    await btSettle();
    expect(b.chat.messages('a'), isEmpty);
  });

  test('входящий альбом берёт imgs, битый кадр пропускает', () async {
    final a = phone('a');
    final b = phone('b');
    await a.start();
    await b.start();
    await meet(a, b);

    final oversized = base64Encode(Uint8List(btChatImageMaxBytes + 8));
    await a.device.mesh.send('b', btChatTopic, {
      'id': 'alb-1',
      'text': 'ряд',
      'img': 'YQ==',
      'mime': 'image/jpeg',
      'imgs': [
        {'b': 'YQ==', 'm': 'image/jpeg'},
        {'b': oversized, 'm': 'image/jpeg'},
        {'b': 'Yg==', 'm': 'image/png'},
      ],
      'at': DateTime.now().millisecondsSinceEpoch,
    });
    await btWaitFor(() => b.chat.messages('a').isNotEmpty);
    final got = b.chat.messages('a').single;
    expect(got.text, 'ряд');
    expect(got.images.map((e) => e.base64), ['YQ==', 'Yg==']);
    expect(got.images[1].mime, 'image/png');
  });

  test('блок скрывает соседа и отбрасывает входящие', () async {
    final a = phone('a');
    final b = phone('b', name: 'Боря');
    await a.start();
    await b.start();
    await meet(a, b);
    a.chat.send('b', 'привет');
    await btWaitFor(() => b.chat.messages('a').isNotEmpty);

    a.chat.block('b');
    expect(a.chat.entries, isEmpty);
    expect(a.chat.isBlocked('b'), isTrue);
    expect(a.chat.messages('b'), isEmpty);
    expect(a.chat.blockedPeers.single.name, 'Боря');

    b.chat.send('a', 'ещё раз');
    await btSettle();
    expect(a.chat.messages('b'), isEmpty);

    a.chat.unblock('b');
    expect(a.chat.isBlocked('b'), isFalse);
    expect(a.chat.blockedPeers, isEmpty);
    expect(a.chat.entries.single.name, 'Боря');
  });

  test('слишком большая картинка не уходит и не принимается', () async {
    final a = phone('a');
    final b = phone('b');
    await a.start();
    await b.start();
    await meet(a, b);

    final oversized =
        base64Encode(Uint8List(btChatImageMaxBytes + 8));
    expect(
      a.chat.send('b', 'фото', imageBase64: oversized, imageMime: 'image/jpeg'),
      isFalse,
    );
    expect(a.chat.messages('b'), isEmpty);

    // В обход send: сырое сообщение с огромным img — только текст.
    await a.device.mesh.send('b', btChatTopic, {
      'id': 'big-1',
      'text': 'только текст',
      'img': oversized,
      'mime': 'image/jpeg',
      'at': DateTime.now().millisecondsSinceEpoch,
    });
    await btWaitFor(() => b.chat.messages('a').isNotEmpty);
    final got = b.chat.messages('a').single;
    expect(got.text, 'только текст');
    expect(got.hasImage, isFalse);
  });

  test('битый файл переписки не ломает запуск', () async {
    final disk = BtMemoryChatStorage()..value = '{"threads": [1, {"id": ""}, ';
    final a = phone('a', disk: disk);
    await a.chat.load();
    expect(a.chat.loaded, isTrue);
    expect(a.chat.entries, isEmpty);
  });

  test('удаление своего сообщения уходит соседу', () async {
    final a = phone('a');
    final b = phone('b');
    await a.start();
    await b.start();
    await meet(a, b);

    expect(a.chat.send('b', 'удали меня'), isTrue);
    await btWaitFor(() => b.chat.messages('a').length == 1);
    final id = a.chat.messages('b').single.id;

    expect(a.chat.deleteMessage('b', id), isTrue);
    expect(a.chat.messages('b'), isEmpty);
    await btWaitFor(() => b.chat.messages('a').isEmpty);
    expect(a.chat.deleteMessage('b', id), isFalse);
  });

  test('ранний chat_delete отбрасывает поздний chat', () async {
    final a = phone('a');
    final b = phone('b');
    await a.start();
    await b.start();
    await meet(a, b);

    const id = 'early-del-1';
    final at = DateTime.now().millisecondsSinceEpoch;
    await a.device.mesh.send('b', 'chat_delete', {'id': id});
    await btSettle();
    expect(b.chat.messages('a'), isEmpty);

    await a.device.mesh.send('b', 'chat', {
      'id': id,
      'text': 'не должен остаться',
      'at': at,
    });
    await btSettle();
    expect(b.chat.messages('a'), isEmpty);
  });

  test('очередь удаления переживает перезапуск', () async {
    final a = phone('a');
    final b = phone('b');
    await a.start();
    await b.start();
    await meet(a, b);

    expect(a.chat.send('b', 'потом удалю'), isTrue);
    await btWaitFor(() => b.chat.messages('a').length == 1);
    final id = a.chat.messages('b').single.id;

    air.setReachable('addr-a', 'addr-b', false);
    await btWaitFor(() => a.device.mesh.peers.isEmpty);

    expect(a.chat.deleteMessage('b', id), isTrue);
    expect(a.chat.messages('b'), isEmpty);
    await btSettle();

    final disk = a.disk;
    await a.dispose();
    phones.remove(a);

    expect(b.chat.messages('a').single.text, 'потом удалю');

    final again = phone('a', disk: disk);
    await again.start();
    expect(again.chat.messages('b'), isEmpty);

    air.setReachable('addr-a', 'addr-b', true);
    await meet(again, b);
    await btWaitFor(() => b.chat.messages('a').isEmpty);
  });

  test('ответ на сообщение доходит с цитатой и переживает перезапуск', () async {
    final a = phone('a');
    final b = phone('b');
    await a.start();
    await b.start();
    await meet(a, b);

    expect(a.chat.send('b', 'основа'), isTrue);
    await btWaitFor(() => b.chat.messages('a').length == 1);
    final sourceId = a.chat.messages('b').single.id;

    expect(
      a.chat.send('b', 'ответ', replyToMessageId: sourceId),
      isTrue,
    );
    await btWaitFor(() => b.chat.messages('a').length == 2);
    final replyA = a.chat.messages('b').last;
    expect(replyA.hasReply, isTrue);
    expect(replyA.replyToId, sourceId);
    expect(replyA.replyToText, 'основа');
    expect(replyA.replyToMine, isTrue);

    final replyB = b.chat.messages('a').last;
    expect(replyB.hasReply, isTrue);
    expect(replyB.replyToId, sourceId);
    expect(replyB.replyToText, 'основа');
    // У получателя исходное — чужое (от a), значит replyToMine == false.
    expect(replyB.replyToMine, isFalse);

    final disk = a.disk;
    await a.dispose();
    phones.remove(a);
    final again = phone('a', disk: disk);
    await again.chat.load();
    final saved = again.chat.messages('b').last;
    expect(saved.replyToId, sourceId);
    expect(saved.replyToText, 'основа');
    expect(saved.replyToMine, isTrue);
  });

  test('ответ на входящее помечает replyToMine локально верно', () async {
    final a = phone('a');
    final b = phone('b');
    await a.start();
    await b.start();
    await meet(a, b);

    expect(b.chat.send('a', 'от Бори'), isTrue);
    await btWaitFor(() => a.chat.messages('b').length == 1);
    final sourceId = a.chat.messages('b').single.id;
    expect(a.chat.messages('b').single.mine, isFalse);

    expect(
      a.chat.send('b', 'ок', replyToMessageId: sourceId),
      isTrue,
    );
    await btWaitFor(() => b.chat.messages('a').length == 2);
    final reply = a.chat.messages('b').last;
    expect(reply.replyToId, sourceId);
    expect(reply.replyToMine, isFalse);

    final got = b.chat.messages('a').last;
    expect(got.replyToId, sourceId);
    // B писал исходное → у B replyToMine на ответе a == true.
    expect(got.replyToMine, isTrue);
  });

  test('правка своего сообщения доходит и переживает перезапуск', () async {
    final a = phone('a');
    final b = phone('b');
    await a.start();
    await b.start();
    await meet(a, b);

    expect(a.chat.send('b', 'черновик'), isTrue);
    await btWaitFor(() => b.chat.messages('a').length == 1);
    final id = a.chat.messages('b').single.id;

    expect(a.chat.editMessage('b', id, 'готово'), isTrue);
    expect(a.chat.messages('b').single.text, 'готово');
    expect(a.chat.messages('b').single.wasEdited, isTrue);

    await btWaitFor(() => b.chat.messages('a').single.text == 'готово');
    expect(b.chat.messages('a').single.wasEdited, isTrue);

    final disk = a.disk;
    await a.dispose();
    phones.remove(a);
    final again = phone('a', disk: disk);
    await again.chat.load();
    final saved = again.chat.messages('b').single;
    expect(saved.text, 'готово');
    expect(saved.wasEdited, isTrue);
  });

  test('правка ждёт соседа вне зоны и уходит, когда он вернулся', () async {
    final a = phone('a');
    final b = phone('b');
    await a.start();
    await b.start();
    await meet(a, b);

    expect(a.chat.send('b', 'было'), isTrue);
    await btWaitFor(() => b.chat.messages('a').length == 1);
    final id = a.chat.messages('b').single.id;

    air.setReachable('addr-a', 'addr-b', false);
    await btWaitFor(() => a.device.mesh.peers.isEmpty);

    expect(a.chat.editMessage('b', id, 'стало'), isTrue);
    expect(a.chat.messages('b').single.text, 'стало');
    expect(b.chat.messages('a').single.text, 'было');

    air.setReachable('addr-a', 'addr-b', true);
    await btWaitFor(() => b.chat.messages('a').single.text == 'стало');
    expect(b.chat.messages('a').single.wasEdited, isTrue);
  });

  test('правка вне зоны переживает рестарт и уходит после возврата', () async {
    final a = phone('a');
    final b = phone('b');
    await a.start();
    await b.start();
    await meet(a, b);

    expect(a.chat.send('b', 'черновик'), isTrue);
    await btWaitFor(() => b.chat.messages('a').length == 1);
    final id = a.chat.messages('b').single.id;

    air.setReachable('addr-a', 'addr-b', false);
    await btWaitFor(() => a.device.mesh.peers.isEmpty);

    expect(a.chat.editMessage('b', id, 'после рестарта'), isTrue);
    await btSettle();

    final disk = a.disk;
    await a.dispose();
    phones.remove(a);

    // Сосед всё ещё вне зоны: правка только в очереди на диске.
    expect(b.chat.messages('a').single.text, 'черновик');

    final again = phone('a', disk: disk);
    await again.start();
    expect(again.chat.messages('b').single.text, 'после рестарта');
    expect(again.chat.messages('b').single.wasEdited, isTrue);

    air.setReachable('addr-a', 'addr-b', true);
    await meet(again, b);
    await btWaitFor(
      () => b.chat.messages('a').single.text == 'после рестарта',
    );
    expect(b.chat.messages('a').single.wasEdited, isTrue);
  });

  test('ранний chat_edit буферизуется и применяется после chat', () async {
    final a = phone('a');
    final b = phone('b');
    await a.start();
    await b.start();
    await meet(a, b);

    const id = 'early-edit-1';
    final editedAt = DateTime.now().millisecondsSinceEpoch;
    // Правка пришла раньше самого сообщения (гонка / старый клиент).
    await a.device.mesh.send('b', 'chat_edit', {
      'id': id,
      'text': 'готово',
      'at': editedAt,
    });
    await btSettle();
    expect(b.chat.messages('a'), isEmpty);

    await a.device.mesh.send('b', 'chat', {
      'id': id,
      'text': 'черновик',
      'at': editedAt - 1000,
    });
    await btWaitFor(() => b.chat.messages('a').length == 1);
    final got = b.chat.messages('a').single;
    expect(got.text, 'готово');
    expect(got.wasEdited, isTrue);
  });

  test('правка waiting-сообщения уходит с chat и меткой изменено', () async {
    final a = phone('a');
    final b = phone('b');
    await a.start();
    await b.start();
    await meet(a, b);

    air.setReachable('addr-a', 'addr-b', false);
    await btWaitFor(() => a.device.mesh.peers.isEmpty);

    expect(a.chat.send('b', 'черновик'), isTrue);
    final id = a.chat.messages('b').single.id;
    expect(a.chat.messages('b').single.state, BtChatState.waiting);
    expect(a.chat.editMessage('b', id, 'финал'), isTrue);
    expect(a.chat.messages('b').single.text, 'финал');
    expect(a.chat.messages('b').single.wasEdited, isTrue);
    expect(b.chat.messages('a'), isEmpty);

    air.setReachable('addr-a', 'addr-b', true);
    await meet(a, b);
    await btWaitFor(() => b.chat.messages('a').length == 1);
    final got = b.chat.messages('a').single;
    expect(got.text, 'финал');
    expect(got.wasEdited, isTrue);
  });

  test('правка во время отправки chat не теряется', () async {
    final a = phone('a');
    final b = phone('b');
    await a.start();
    await b.start();
    await meet(a, b);

    a.chat.debugHoldChatSend = (deviceId, messageId) async {
      // Снимок chat уже без ea; правка должна остаться в pending → chat_edit.
      expect(a.chat.editMessage(deviceId, messageId, 'финал'), isTrue);
      expect(a.chat.messages(deviceId).single.text, 'финал');
    };

    expect(a.chat.send('b', 'черновик'), isTrue);
    await btWaitFor(() {
      final got = b.chat.messages('a');
      return got.length == 1 && got.single.text == 'финал';
    });
    expect(b.chat.messages('a').single.wasEdited, isTrue);
    expect(a.chat.messages('b').single.text, 'финал');
  });

  test('ранний chat_edit применяется к сообщению с диска при load', () async {
    final a = phone('a');
    await a.start();

    const id = 'disk-early-1';
    final at = DateTime.now().millisecondsSinceEpoch;
    final disk = BtMemoryChatStorage()
      ..value = jsonEncode({
        'v': 1,
        'threads': [
          {
            'id': 'a',
            'n': 'Аня',
            'ak': 'letter',
            'u': 0,
            'ms': [
              {
                'id': id,
                'm': false,
                't': 'черновик',
                'at': at - 1000,
                's': 'delivered',
              },
            ],
          },
        ],
      });
    final b = phone('b', disk: disk);
    // Mesh уже слушает, load ещё нет — правка уйдёт в _earlyEdits.
    await b.device.mesh.start();
    await meet(a, b);

    await a.device.mesh.send('b', 'chat_edit', {
      'id': id,
      'text': 'готово',
      'at': at,
    });
    await btSettle();
    expect(b.chat.messages('a'), isEmpty);

    await b.chat.load();
    expect(b.chat.messages('a').single.text, 'готово');
    expect(b.chat.messages('a').single.wasEdited, isTrue);
  });

  test('мост: список сообщений как в онлайн-комнате', () async {
    final a = phone('a', name: 'Аня');
    final b = phone('b', name: 'Боря');
    await a.start();
    await b.start();
    await meet(a, b);
    expect(
      a.chat.send('b', 'привет'),
      isTrue,
    );
    await btSettle();
    final items = btListMessages(
      chat: a.chat,
      deviceId: 'b',
      chatID: 'bt-b',
      selfUserId: 'self',
      limit: 20,
    );
    expect(items, hasLength(1));
    expect(items.single.body, 'привет');
    expect(items.single.senderUserID, 'self');
    expect(a.chat.deviceIdForMessage(items.single.id), 'b');
  });

  test('на связи только открытый канал, заявка и смайлик уходят на сервер',
      () async {
    final a = phone('a', name: 'Аня');
    final b = phone('b', name: 'Боря');
    b.device.mesh.setIdentity(const BtIdentity(
      deviceId: 'b',
      name: 'Боря',
      accountId: 'user-b',
    ));
    await a.start();
    await b.start();
    await meet(a, b);
    expect(a.chat.entries.single.linked, isTrue);
    expect(a.chat.accountIdFor('b'), 'user-b');
    a.chat.send('b', 'привет');
    await btWaitFor(() => b.chat.messages('a').isNotEmpty);
    a.chat.queueFriend('user-b');
    a.chat.queueEmoji('smile');

    air.setReachable('addr-a', 'addr-b', false);
    await btWaitFor(() => a.device.mesh.peers.isEmpty);
    await btWaitFor(() => a.chat.entries.single.nearby == false);
    final away = a.chat.entries.single;
    expect(away.linked, isFalse);
    expect(away.nearby, isFalse);

    final friends = <String>[];
    final emojis = <String>[];
    final uploaded = <String>[];
    final sentAt = a.chat.messages('b').single.at;
    await flushBtOfflineQueue(
      chat: a.chat,
      sendFriend: (id) async => friends.add(id),
      consumeEmoji: (code) async => emojis.add(code),
      startChat: (id) async => 'room-$id',
      sendMessage: (chatId, message) async {
        uploaded.add('$chatId:${message.text}:${message.at.toIso8601String()}');
      },
    );
    expect(friends, ['user-b']);
    expect(emojis, ['smile']);
    expect(uploaded, ['room-user-b:привет:${sentAt.toIso8601String()}']);
    expect(a.chat.isFriendQueued('user-b'), isFalse);
    expect(a.chat.pendingEmojis, isEmpty);
    expect(a.chat.pendingUploads(), isEmpty);
  });

  test('мои и его офлайн-сообщения сохраняют время написания', () async {
    var aClock = DateTime.utc(2026, 12, 10, 8, 1);
    var bClock = DateTime.utc(2026, 12, 10, 8, 40);
    final a = phone('a', name: 'Аня', now: () => aClock);
    final b = phone('b', name: 'Боря', now: () => bClock);
    a.device.mesh.setIdentity(const BtIdentity(
      deviceId: 'a',
      name: 'Аня',
      accountId: 'user-a',
    ));
    b.device.mesh.setIdentity(const BtIdentity(
      deviceId: 'b',
      name: 'Боря',
      accountId: 'user-b',
    ));
    await a.start();
    await b.start();
    await meet(a, b);

    expect(a.chat.send('b', 'утро'), isTrue);
    aClock = DateTime.utc(2026, 12, 10, 9, 15);
    expect(a.chat.send('b', 'позже'), isTrue);
    expect(b.chat.send('a', 'его'), isTrue);
    await btWaitFor(
      () => a.chat.messages('b').length == 3 && b.chat.messages('a').length == 3,
    );

    final fromA = <String>[];
    await flushBtOfflineQueue(
      chat: a.chat,
      sendFriend: (_) async {},
      consumeEmoji: (_) async {},
      startChat: (id) async => 'room-$id',
      sendMessage: (_, message) async {
        fromA.add('${message.text}@${message.at.toUtc().toIso8601String()}');
      },
    );
    final fromB = <String>[];
    await flushBtOfflineQueue(
      chat: b.chat,
      sendFriend: (_) async {},
      consumeEmoji: (_) async {},
      startChat: (id) async => 'room-$id',
      sendMessage: (_, message) async {
        fromB.add('${message.text}@${message.at.toUtc().toIso8601String()}');
      },
    );

    expect(fromA, [
      'утро@${DateTime.utc(2026, 12, 10, 8, 1).toIso8601String()}',
      'позже@${DateTime.utc(2026, 12, 10, 9, 15).toIso8601String()}',
    ]);
    expect(fromB, [
      'его@${DateTime.utc(2026, 12, 10, 8, 40).toIso8601String()}',
    ]);
  });
}
