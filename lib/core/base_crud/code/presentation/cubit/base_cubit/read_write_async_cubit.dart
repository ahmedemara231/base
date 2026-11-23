import 'dart:async';
import '../../../../../error/failure.dart';
import '../../../data/models/model_imports.dart';
import '../../../data/repositories/base_read_repository.dart';
import '../../../../../../config/res/config_imports.dart' show injector;
import 'write_async_cubit.dart';
import 'base_async_cubit.dart' show BaseModel;

/// A single workflow payload that needs both reads and writes.
class ReadWriteAsyncCubit<T> extends WriteAsyncCubit<T> {
  ReadWriteAsyncCubit(super.initialData);

  BaseReadRepository get readRepository => injector<BaseReadRepository>();

  Future<void> executeRead<R extends T>({
    required ReadParams<R> params,
    AdditionalErrorHandler? additionalHandler,
    FutureOr<void> Function(BaseModel<R>)? onSuccess,
    FutureOr<void> Function(String)? onError,
  }) async {
    final BaseModel<R>? cachedData = await readRepository.readCache<R>(params);
    if (isClosed) return;
    if (cachedData != null) {
      setSuccess(cachedData);
    } else {
      setLoading();
    }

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
        setError(failure: failure);
        await onError?.call(failure.message);
      },
    );
  }
}
