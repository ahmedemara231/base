import 'package:multiple_result/multiple_result.dart';
import '../../../../error/failure.dart';
import '../models/model_imports.dart';
import '../models/base_model.dart';

/// Ordinary errors return Failure; cancellation throws RequestCancelledException.
abstract class BaseWriteRepository {
  Future<Result<BaseModel<T>, Failure>> write<T>(
    WriteParams<T> params, {
    AdditionalErrorHandler? additionalHandler,
  });
}
