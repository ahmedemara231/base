import 'dart:async';
import 'package:base/config/language/locale_keys.g.dart';
import 'package:base/core/extensions/object.dart';
import 'package:base/core/local_db/objectbox_cache_service.dart';
import 'package:base/core/widgets/toast_messages/toast_message.dart';

import '../../../../../error/failure.dart';
import '../../../data/models/model_imports.dart';
import '../../../data/repositories/base_read_repository.dart';
import '../../../../../../config/res/config_imports.dart' show injector;
import 'base_async_cubit.dart';

class ReadAsyncCubit<T> extends BaseAsyncCubit<T?> {
  ReadAsyncCubit(super.initialData);

  BaseReadRepository get readRepository => injector<BaseReadRepository>();

  Future<void> executeRead<R extends T?>({
    required ReadParams<R> params,
    AdditionalErrorHandler? additionalHandler,
    FutureOr<void> Function(BaseModel<R>)? onSuccess,
    FutureOr<void> Function(String)? onError,
    bool isRefresh = false,
  }) async {
    final BaseModel<R>? cachedData = await readRepository.readCache<R>(params);
    final bool existingCachedData = cachedData.isNotNull;
    if (existingCachedData && !isRefresh) {
      setSuccess(cachedData!);
      return;
    }

    setLoading();
    final result = await readRepository.read(
      params,
      additionalHandler: additionalHandler,
    );

    if (isClosed) return;
    await result.when<Future<void>>(
      (response) async {
        setSuccess(response);
        await onSuccess?.call(response);
      },
      (failure) async {
        if(existingCachedData && !failure.revokesCachedContent){
          setSuccess(cachedData!.copyWith(msg: LocaleKeys.dataFetchError));
          Messages.showReadError(state.baseModel.msg);
          return;
        }
        ObjectBoxCacheService.remove(params.cacheKey);
        setError(failure: failure);
        await onError?.call(failure.message);
      },
    );
  }
}
