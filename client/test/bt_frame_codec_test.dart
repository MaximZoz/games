import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:multigames_client/bluetooth/bt_codec.dart';
import 'package:multigames_client/bluetooth/bt_frame.dart';

Uint8List _bytes(int length, [int seed = 1]) {
  final random = Random(seed);
  return Uint8List.fromList(
    List<int>.generate(length, (_) => random.nextInt(256)),
  );
}

Uint8List? _feed(BtFrameAssembler assembler, List<Uint8List> chunks) {
  Uint8List? whole;
  for (final chunk in chunks) {
    whole = assembler.add(chunk);
  }
  return whole;
}

void main() {
  group('куски', () {
    test('сообщение любой длины собирается обратно байт в байт', () {
      final assembler = BtFrameAssembler();
      // 20 — BLE без согласования MTU, 182 — iPhone, 509 — Android.
      for (final chunk in const [2, 20, 182, 509]) {
        for (final length in const [0, 1, 18, 19, 20, 21, 181, 4000, 70000]) {
          final message = _bytes(length, length + chunk);
          final chunks = btSplitMessage(message, chunk);
          expect(chunks.every((c) => c.length <= chunk), isTrue);
          expect(_feed(assembler, chunks), message,
              reason: 'chunk=$chunk length=$length');
        }
      }
    });

    test('сообщение длиннее 64 кусков переживает переполнение счётчика', () {
      final message = _bytes(19 * 200);
      final chunks = btSplitMessage(message, 20);
      expect(chunks.length, 200);
      expect(_feed(BtFrameAssembler(), chunks), message);
    });

    test('потерянный кусок ломает сборку, а не склеивает мусор', () {
      final chunks = btSplitMessage(_bytes(100), 20);
      final assembler = BtFrameAssembler();
      assembler.add(chunks[0]);
      expect(() => assembler.add(chunks[2]), throwsFormatException);
    });

    test('после сбоя следующее сообщение собирается с первого куска', () {
      final assembler = BtFrameAssembler();
      final broken = btSplitMessage(_bytes(100), 20);
      assembler.add(broken[0]);
      expect(() => assembler.add(broken[3]), throwsFormatException);
      final next = _bytes(50, 7);
      expect(_feed(assembler, btSplitMessage(next, 20)), next);
    });

    test('оборванное сообщение не подмешивается в следующее', () {
      final assembler = BtFrameAssembler();
      assembler.add(btSplitMessage(_bytes(100), 20).first);
      final next = _bytes(30, 3);
      expect(_feed(assembler, btSplitMessage(next, 20)), next);
    });

    test('кусок из середины без начала отклоняется', () {
      final chunks = btSplitMessage(_bytes(100), 20);
      expect(() => BtFrameAssembler().add(chunks[1]), throwsFormatException);
    });

    test('слишком длинное сообщение не режется', () {
      expect(
        () => btSplitMessage(Uint8List(btMaxMessageBytes + 1), 20),
        throwsArgumentError,
      );
    });
  });

  group('сообщения', () {
    test('короткое идёт без сжатия и читается обратно', () {
      final message = {'t': 'chat', 'b': {'text': 'Привет 👋'}};
      final bytes = btEncodeMessage(message);
      expect(bytes.first, 0);
      expect(btDecodeMessage(bytes), message);
    });

    test('длинный вид партии сжимается и читается обратно', () {
      final message = {
        't': 'view',
        'b': {
          'players': [
            for (var i = 0; i < 6; i++)
              {'id': 'bt:$i', 'hand_count': 6, 'score': 0, 'forfeited': false},
          ],
          'board': List<int>.filled(64, 0),
        },
      };
      final bytes = btEncodeMessage(message);
      expect(bytes.first, 1);
      expect(bytes.length, lessThan(300));
      expect(btDecodeMessage(bytes), message);
    });

    test('мусор не превращается в сообщение', () {
      expect(() => btDecodeMessage(Uint8List(0)), throwsFormatException);
      expect(
        () => btDecodeMessage(Uint8List.fromList([9, 1, 2])),
        throwsFormatException,
      );
      expect(
        () => btDecodeMessage(Uint8List.fromList([1, 1, 2, 3])),
        throwsFormatException,
      );
      expect(
        () => btDecodeMessage(Uint8List.fromList([0, 0x5B, 0x5D])),
        throwsFormatException,
      );
    });
  });
}
