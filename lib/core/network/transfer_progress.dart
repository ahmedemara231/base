import 'package:flutter/foundation.dart';

class TransferProgress {
  const TransferProgress({
    required this.id,
    this.receiving = false,
    this.sent = 0,
    this.total = 0,
  });
  final int id, sent, total;
  final bool receiving;
}

/// Ephemeral byte counts only. No file paths, URLs, payloads or user content.
abstract final class TransferProgressRegistry {
  static final active = ValueNotifier<List<TransferProgress>>(const []);
  static final _times = <int, DateTime>{};
  static int _serial = 0;
  static void clear() {
    _times.clear();
    active.value = const [];
  }

  static int begin({bool receiving = false}) {
    final id = ++_serial;
    active.value = [
      ...active.value,
      TransferProgress(id: id, receiving: receiving),
    ];
    return id;
  }

  static void update(int id, int sent, int total) {
    if (!active.value.any((item) => item.id == id)) return;
    final now = DateTime.now();
    if (sent != total &&
        now.difference(_times[id] ?? DateTime(1970)).inMilliseconds < 100) {
      return;
    }
    _times[id] = now;
    active.value = [
      for (final item in active.value)
        item.id == id
            ? TransferProgress(
                id: id,
                receiving: item.receiving,
                sent: sent,
                total: total,
              )
            : item,
    ];
  }

  static void finish(int? id) {
    if (id == null) return;
    _times.remove(id);
    active.value = active.value.where((item) => item.id != id).toList();
  }
}
