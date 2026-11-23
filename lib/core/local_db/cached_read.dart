import 'package:base/core/network/interceptors/log_interceptor.dart';

import '../base_crud/code/data/models/base_model.dart';
import '../base_crud/code/data/models/model_imports.dart';
import 'objectbox_cache_service.dart';
import 'read_cache_identity.dart';

abstract final class CachedRead {
  static Future<BaseModel<T>?> read<T>(ReadParams<T> request) async {
    if (request.cacheKey.isEmpty) {
      return null;
    }
    try {
      final json = ObjectBoxCacheService.read(
        request.cacheKey,
        requestIdentity: ReadCacheIdentity.of(request),
      );
      if (json == null) return null;
      final T data = request.fromCacheJson(json);
      if (data == null) return null;
      return BaseModel<T>(
        msg: '',
        data: data,
        readSource: ReadSource.cache,
      );
    }catch (e) {
      logDebug('the cache error is ${e.toString()}');
      return null;
    }
  }

  static Future<void> save<T>(ReadParams<T> request, T data) async {
    if (request.cacheKey.isEmpty){
      return;
    }
    try {
      final Map<String, dynamic> json = request.toJson(data);
      ObjectBoxCacheService.save(
        request.cacheKey,
        json,
        requestIdentity: ReadCacheIdentity.of(request),
      );
    } catch (e) {
      logDebug('error when cache data ${e.toString()}');
    }
  }

  static void invalidate<T>(ReadParams<T> request) {
    if (request.cacheKey.isEmpty) return;
    ObjectBoxCacheService.remove(request.cacheKey);
  }
}
