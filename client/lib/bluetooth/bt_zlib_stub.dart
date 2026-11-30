import 'dart:typed_data';

/// Веб: Bluetooth-режима нет, сжатие не нужно.
Uint8List? btDeflate(Uint8List data) => null;

Uint8List btInflate(Uint8List data) =>
    throw UnsupportedError('zlib is not available on this platform');
