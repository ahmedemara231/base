import 'package:multiple_result/multiple_result.dart';
import '../../config/language/locale_keys.g.dart';
import '../base_crud/code/data/models/base_model.dart';
import '../error/exceptions.dart';
import '../error/failure.dart';
import '../base_crud/code/data/models/model_imports.dart';
import '../local_db/cached_read.dart';

extension CachedReadCallback<T> on Future<BaseModel<T>> {
  Future<Result<BaseModel<T>, Failure>> handleCallbackWithCache({
    required ReadParams<T> params,
    Failure? Function(Object error, StackTrace stackTrace)? additionalHandler,
  }) async {
    final result = await handleCallbackWithFailure(
      additionalHandler: additionalHandler,
    );
    return result.when<Future<Result<BaseModel<T>, Failure>>>(
      (response) async {
        await CachedRead.save(params, response.data);
        return Success(response);
      },
      (failure) async {
        if (failure.revokesCachedContent) CachedRead.invalidate(params);
        return Error(failure);
      },
    );
  }
}

extension ErrorHandler<T> on Future<T> {
  Future<Result<T, Failure>> handleCallbackWithFailure({
    Failure? Function(Object error, StackTrace stackTrace)? additionalHandler,
  }) async {
    try {
      return Success(await this);
    } catch (error, stackTrace) {
      final Failure? customFailure = additionalHandler?.call(error, stackTrace);
      if (customFailure != null) {
        return Error(customFailure);
      }

      if (error is ServerException) return Error(Failure.fromException(error));

      return Error(
        Failure(
            LocaleKeys.exceptionError,
            transport: TransportFailureKind.malformedResponse,
          ),
      );
    }
  }
}
