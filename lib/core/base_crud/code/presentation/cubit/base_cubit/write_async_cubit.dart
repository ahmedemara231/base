import 'dart:async';
import 'package:multiple_result/multiple_result.dart';
import 'package:base/core/base_crud/code/data/models/model_imports.dart';
import '../../../../../error/failure.dart';
import '../../../data/repositories/base_write_repository.dart';
import '../../../../../../config/res/config_imports.dart' show injector;
import 'base_async_cubit.dart';

class WriteAsyncCubit<T> extends BaseAsyncCubit<T> {
  WriteAsyncCubit(super.initialData);

  BaseWriteRepository get writeRepository => injector<BaseWriteRepository>();

  Future<void> executeWrite<R>({
    required WriteParams<R> params,
    AdditionalErrorHandler? additionalHandler,
    FutureOr<void> Function(BaseModel<R>)? onSuccess,
    FutureOr<void> Function(String)? onError,
  }) => executeWriteWorkflow(
    operation: () =>
        writeRepository.write(params, additionalHandler: additionalHandler),
    onSuccess: onSuccess,
    onError: onError,
  );

  /// Runs a write that needs preflight, uploads, or durable reconciliation.
  Future<void> executeWriteWorkflow<R>({
    required Future<Result<BaseModel<R>, Failure>> Function() operation,
    FutureOr<void> Function(BaseModel<R>)? onSuccess,
    FutureOr<void> Function(String)? onError,
  }) async {
    setLoading();
    final result = await operation();

    if (isClosed) return;
    await result.when<Future<void>>(
      (response) async {
        emit(
          state.copyWith(
            status: BaseStatus.success,
            hasData: state.hasData,
            baseModel: state.baseModel.copyWith(msg: response.msg),
            failure: null,
          ),
        );
        await onSuccess?.call(response);
      },
      (failure) async {
        setError(failure: failure);
        await onError?.call(failure.message);
      },
    );
  }
}
