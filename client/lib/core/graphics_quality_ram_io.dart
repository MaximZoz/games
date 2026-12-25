import 'dart:io';

/// MemTotal из /proc/meminfo, если файл доступен (Android, Linux).
int? physicalRamMegabytes() {
  try {
    final text = File('/proc/meminfo').readAsStringSync();
    final match = RegExp(r'MemTotal:\s+(\d+)').firstMatch(text);
    if (match == null) return null;
    final kb = int.tryParse(match.group(1)!);
    if (kb == null || kb <= 0) return null;
    return kb ~/ 1024;
  } catch (_) {
    return null;
  }
}
