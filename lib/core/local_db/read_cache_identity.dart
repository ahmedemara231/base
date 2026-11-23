import 'dart:convert';
import 'package:crypto/crypto.dart';
import '../base_crud/code/data/models/model_imports.dart';

/// Stored as envelope metadata, never as authentication material in a key.
abstract final class ReadCacheIdentity {
  static String of(ReadParams request) {
    final headers = <String, dynamic>{};
    for (final entry
        in (request.headers ?? const <String, dynamic>{}).entries) {
      final name = entry.key.toLowerCase();
      if (!RegExp(
        r'authorization|cookie|token|api[-_]key|secret|password',
      ).hasMatch(name)) {
        headers[name] = entry.value;
      }
    }
    return sha256
        .convert(
          utf8.encode(
            jsonEncode(
              _canonical([
                request.api,
                request.httpRequestType.name,
                request.body,
                request.queryParameters ?? const {},
                headers,
              ]),
            ),
          ),
        )
        .toString();
  }

  static Object? _canonical(Object? value) {
    if (value is Map) {
      final keys = value.keys.map((key) => key.toString()).toList()..sort();
      return {for (final key in keys) key: _canonical(value[key])};
    }
    if (value is Iterable) return value.map(_canonical).toList();
    return value;
  }
}
