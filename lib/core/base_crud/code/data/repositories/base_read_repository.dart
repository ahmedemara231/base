import 'package:multiple_result/multiple_result.dart';
import '../../../../error/failure.dart';
import '../models/model_imports.dart';
import '../models/base_model.dart';

abstract class BaseReadRepository {
  Future<BaseModel<T>?> readCache<T>(ReadParams<T> params);

  Future<Result<BaseModel<T>, Failure>> read<T>(
    ReadParams<T> params, {
    AdditionalErrorHandler? additionalHandler,
  });
}
