import 'dart:io';
import 'dart:typed_data';

Uint8List? btDeflate(Uint8List data) =>
    Uint8List.fromList(ZLibCodec(level: 6).encode(data));

Uint8List btInflate(Uint8List data) =>
    Uint8List.fromList(ZLibCodec().decode(data));
