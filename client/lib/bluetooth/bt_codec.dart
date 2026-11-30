import 'dart:convert';
import 'dart:typed_data';

import 'package:multigames_client/bluetooth/bt_zlib_stub.dart'
    if (dart.library.io) 'package:multigames_client/bluetooth/bt_zlib_io.dart';

/// Сообщение — JSON-объект. Первый байт говорит, сжато ли тело:
/// вид карточной партии в zlib в 3–5 раз короче, а BLE отдаёт
/// около 180 байт за одну запись.
const int _rawBody = 0;
const int _zlibBody = 1;

/// Короткие сообщения сжимать бессмысленно: заголовок zlib съест выигрыш.
const int _compressFromBytes = 160;

Uint8List btEncodeMessage(Map<String, dynamic> message) {
  final body = Uint8List.fromList(utf8.encode(jsonEncode(message)));
  if (body.length >= _compressFromBytes) {
    final packed = btDeflate(body);
    if (packed != null && packed.length < body.length) {
      return (BytesBuilder(copy: false)
            ..addByte(_zlibBody)
            ..add(packed))
          .takeBytes();
    }
  }
  return (BytesBuilder(copy: false)
        ..addByte(_rawBody)
        ..add(body))
      .takeBytes();
}

/// Бросает [FormatException], если это не наше сообщение.
Map<String, dynamic> btDecodeMessage(Uint8List bytes) {
  if (bytes.isEmpty) throw const FormatException('empty message');
  final payload = Uint8List.sublistView(bytes, 1);
  final Uint8List body;
  switch (bytes[0]) {
    case _rawBody:
      body = payload;
    case _zlibBody:
      try {
        body = btInflate(payload);
      } catch (error) {
        throw FormatException('bad zlib body: $error');
      }
    default:
      throw FormatException('unknown body kind ${bytes[0]}');
  }
  final decoded = jsonDecode(utf8.decode(body));
  if (decoded is! Map<String, dynamic>) {
    throw const FormatException('message is not an object');
  }
  return decoded;
}
