/// Служебные параметры адреса Bluetooth-лобби: в настройки партии не входят.
const btLobbyReservedQueryKeys = {'join', 'invite'};

/// Настройки партии из адреса лобби без служебных ключей.
Map<String, String> btLobbySettingsFromQuery(Map<String, String> query) {
  return {
    for (final entry in query.entries)
      if (!btLobbyReservedQueryKeys.contains(entry.key) &&
          entry.value.trim().isNotEmpty)
        entry.key: entry.value,
  };
}

/// Одинаковые настройки лобби: ключи и значения совпадают как строки.
bool btLobbySettingsMatch(Map<dynamic, dynamic> a, Map<dynamic, dynamic> b) {
  final left = _normalized(a);
  final right = _normalized(b);
  if (left.length != right.length) return false;
  for (final entry in left.entries) {
    if (right[entry.key] != entry.value) return false;
  }
  return true;
}

Map<String, String> _normalized(Map<dynamic, dynamic> raw) {
  final out = <String, String>{};
  for (final entry in raw.entries) {
    final key = '${entry.key}'.trim();
    if (key.isEmpty || btLobbyReservedQueryKeys.contains(key)) continue;
    final value = '${entry.value}'.trim();
    if (value.isEmpty) continue;
    out[key] = value;
  }
  return out;
}

Map<String, dynamic> btLobbySettingsMap(Object? raw) {
  if (raw is! Map) return const {};
  return {
    for (final entry in raw.entries) '${entry.key}': entry.value,
  };
}
