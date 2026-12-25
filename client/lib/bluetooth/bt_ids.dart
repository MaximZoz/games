/// Префикс id соперника по Bluetooth. Такой игрок живёт только на соседнем
/// телефоне: профиля, чата на сервере и заявки в друзья у него нет.
const String btPlayerIdPrefix = 'bt:';

bool isBtPlayerId(String id) => id.startsWith(btPlayerIdPrefix);

/// Настоящий id аккаунта, а не локальный игрок офлайна и не сосед по радио.
bool btIsAccountId(String? id) {
  final value = id?.trim() ?? '';
  if (value.isEmpty) return false;
  if (value == 'local:player') return false;
  if (value.startsWith(btPlayerIdPrefix) || value.startsWith('bot:')) {
    return false;
  }
  return true;
}

/// Id устройства соседа из id игрока; null — это не сосед по Bluetooth.
String? btDeviceIdOf(String playerId) {
  final id = playerId.trim();
  if (!isBtPlayerId(id)) return null;
  final device = id.substring(btPlayerIdPrefix.length);
  return device.isEmpty ? null : device;
}

/// За столом есть сосед по Bluetooth: сервер о такой партии не знает,
/// поэтому серверные действия (например, предложение ничьей) недоступны.
bool hasBtPlayer(Iterable<String> ids) => ids.any(isBtPlayerId);

/// Загруженное фото профиля (не буква из BLE hello).
bool btIsFileAvatar(String kind, String? value) {
  if (kind.trim().toLowerCase() != 'file') return false;
  return value != null && value.trim().isNotEmpty;
}

/// Hello и реклама отдают букву; snap и тред могут хранить file — не затирать.
({String kind, String? value}) btRicherAvatar({
  required String kindA,
  String? valueA,
  required String kindB,
  String? valueB,
}) {
  if (btIsFileAvatar(kindA, valueA)) {
    return (kind: kindA, value: valueA);
  }
  if (btIsFileAvatar(kindB, valueB)) {
    return (kind: kindB, value: valueB);
  }
  final b = kindB.trim();
  if (b.isNotEmpty) return (kind: kindB, value: valueB);
  return (kind: kindA, value: valueA);
}

String? btRicherOptionalField(String? incoming, String? stored) {
  final trimmed = incoming?.trim() ?? '';
  if (trimmed.isNotEmpty) return trimmed;
  final keep = stored?.trim() ?? '';
  return keep.isEmpty ? null : keep;
}
