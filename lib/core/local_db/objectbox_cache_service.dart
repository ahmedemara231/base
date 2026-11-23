import 'dart:convert';

import 'package:path_provider/path_provider.dart';

import '../../objectbox.g.dart';
import '../helpers/cache_service.dart';
import 'cached_response.dart';

class ObjectBoxCacheService {
  static late final Store _store;
  static Box<CachedResponse>? _box;
  static final Map<String, String> _memory = {};

  static Future<void> init() async {
    final docsDir = await getApplicationDocumentsDirectory();
    _store = await openStore(directory: '${docsDir.path}/objectbox');
    _box = _store.box<CachedResponse>();
    try {
      const String indexKey = 'protected_read_index_v1';
      final String? raw = await SecureStorage.read(indexKey);
      if (raw != null) {
        final Map index = jsonDecode(raw) as Map;
        for (final String key in index.keys.cast<String>()) {
          await SecureStorage.delete(
            'protected_read_v1_${base64Url.encode(utf8.encode(key))}',
          );
        }
        await SecureStorage.delete(indexKey);
      }
    } catch (_) {
      // Retain the index so cleanup can retry on a later startup.
    }
  }

  static void clearMemory() => _memory.clear();

  static void _remember(String key, String value) {
    _memory.remove(key);
    _memory[key] = value;
    int bytes = _memory.values.fold<int>(
      0,
      (sum, json) => sum + utf8.encode(json).length,
    );
    while (_memory.length > 200 || bytes > 32 * 1024 * 1024) {
      bytes -= utf8.encode(_memory.remove(_memory.keys.first)!).length;
    }
  }

  static void save(
    String key,
    Map<String, dynamic> json, {
    String? requestIdentity,
  }) {
    final String value = jsonEncode({
      'schema': 3,
      if (requestIdentity != null) 'request_identity': requestIdentity,
      'saved_at': DateTime.now().toUtc().toIso8601String(),
      'value': json,
    });
    if (utf8.encode(value).length > 32 * 1024 * 1024) return;
    _remember(key, value);
    final Box<CachedResponse>? box = _box;
    if (box == null) return;
    final Query<CachedResponse> query = box
        .query(CachedResponse_.key.equals(key))
        .build();
    try {
      final CachedResponse? existing = query.findFirst();
      if (existing == null) {
        box.put(CachedResponse(key: key, jsonValue: value));
      } else {
        existing.jsonValue = value;
        box.put(existing);
      }
    } finally {
      query.close();
    }
    _prune(box);
  }

  static Map<String, dynamic>? read(String key, {String? requestIdentity}) {
    String? value = _memory[key];
    final Box<CachedResponse>? box = _box;
    if (value == null && box != null) {
      final Query<CachedResponse> query = box
          .query(CachedResponse_.key.equals(key))
          .build();
      try {
        value = query.findFirst()?.jsonValue;
      } finally {
        query.close();
      }
    }
    if (value == null) return null;
    try {
      final Map<String, dynamic> envelope = Map<String, dynamic>.from(
        jsonDecode(value) as Map,
      );
      if (envelope['schema'] != 3) return null;
      if (requestIdentity != null &&
          envelope['request_identity'] != requestIdentity) {
        return null;
      }
      return Map<String, dynamic>.from(envelope['value'] as Map);
    } catch (_) {
      return null;
    }
  }

  static void _prune(Box<CachedResponse> box) {
    final List<CachedResponse> entries = box.getAll();
    DateTime savedAt(CachedResponse entry) {
      try {
        final Map envelope = jsonDecode(entry.jsonValue) as Map;
        return DateTime.tryParse('${envelope['saved_at']}') ??
            DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
      } catch (_) {
        return DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
      }
    }

    entries.sort((a, b) => savedAt(a).compareTo(savedAt(b)));
    int bytes = entries.fold<int>(
      0,
      (sum, entry) => sum + utf8.encode(entry.jsonValue).length,
    );
    while (entries.length > 200 || bytes > 32 * 1024 * 1024) {
      final CachedResponse oldest = entries.removeAt(0);
      bytes -= utf8.encode(oldest.jsonValue).length;
      box.remove(oldest.id);
      _memory.remove(oldest.key);
    }
  }

  static void remove(String key) {
    _memory.remove(key);
    final Query<CachedResponse>? query = _box
        ?.query(CachedResponse_.key.equals(key))
        .build();
    try {
      query?.remove();
    } finally {
      query?.close();
    }
  }

  static void removeByPrefix(String prefix) {
    _memory.removeWhere((key, _) => key.startsWith(prefix));
    final Query<CachedResponse>? query = _box
        ?.query(CachedResponse_.key.startsWith(prefix))
        .build();
    try {
      query?.remove();
    } finally {
      query?.close();
    }
  }

  static Future<void> clearAll() async {
    clearMemory();
    _box?.removeAll();
  }
}
