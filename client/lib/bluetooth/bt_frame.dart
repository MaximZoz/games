import 'dart:typed_data';

/// Режет сообщение на куски под размер одной BLE-записи и собирает обратно.
///
/// Первый байт куска — заголовок: биты 0–5 номер куска по модулю 64,
/// бит 6 «первый кусок», бит 7 «последний кусок». Номер ловит потерю
/// или перестановку: BLE обещает порядок, но оборванная запись на
/// середине сообщения иначе склеила бы два разных сообщения в мусор.
const int _seqMask = 0x3F;
const int _firstFlag = 0x40;
const int _lastFlag = 0x80;

/// Больше этого в одно сообщение не кладём: вид партии — единицы килобайт.
const int btMaxMessageBytes = 256 * 1024;

/// Фоновая часть профиля не должна держать канал дольше короткой записи:
/// иначе сообщение и ход ждут, пока уйдёт аватар или фото.
const int btBackgroundMessageBytes = 768;

/// Меньше двух байт на кусок не бывает: заголовок и хотя бы байт данных.
const int btMinChunkBytes = 2;

List<Uint8List> btSplitMessage(Uint8List message, int maxChunkBytes) {
  if (maxChunkBytes < btMinChunkBytes) {
    throw ArgumentError.value(maxChunkBytes, 'maxChunkBytes');
  }
  if (message.length > btMaxMessageBytes) {
    throw ArgumentError('message is too large: ${message.length}');
  }
  final room = maxChunkBytes - 1;
  final chunks = <Uint8List>[];
  var offset = 0;
  var seq = 0;
  do {
    final end =
        offset + room > message.length ? message.length : offset + room;
    final chunk = Uint8List(1 + end - offset);
    var header = seq & _seqMask;
    if (offset == 0) header |= _firstFlag;
    if (end == message.length) header |= _lastFlag;
    chunk[0] = header;
    chunk.setRange(1, chunk.length, message, offset);
    chunks.add(chunk);
    offset = end;
    seq++;
  } while (offset < message.length);
  return chunks;
}

class BtFrameAssembler {
  final BytesBuilder _buffer = BytesBuilder(copy: false);
  int _nextSeq = 0;
  bool _open = false;

  /// Возвращает сообщение, когда пришёл последний кусок.
  /// Бросает [FormatException], если поток кусков повреждён.
  Uint8List? add(Uint8List chunk) {
    if (chunk.isEmpty) throw const FormatException('empty chunk');
    final header = chunk[0];
    final first = header & _firstFlag != 0;
    final last = header & _lastFlag != 0;
    final seq = header & _seqMask;
    if (first) {
      _buffer.clear();
      _nextSeq = 0;
      _open = true;
    } else if (!_open) {
      throw const FormatException('chunk without a first chunk');
    }
    if (seq != (_nextSeq & _seqMask)) {
      _reset();
      throw FormatException('chunk $seq out of order');
    }
    _nextSeq++;
    _buffer.add(Uint8List.sublistView(chunk, 1));
    if (_buffer.length > btMaxMessageBytes) {
      _reset();
      throw const FormatException('message is too large');
    }
    if (!last) return null;
    final message = _buffer.takeBytes();
    _reset();
    return message;
  }

  void _reset() {
    _buffer.clear();
    _nextSeq = 0;
    _open = false;
  }
}
