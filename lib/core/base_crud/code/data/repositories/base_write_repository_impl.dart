part of '../base_data_imports.dart';

@LazySingleton(as: BaseWriteRepository)
class BaseWriteRepositoryImpl implements BaseWriteRepository {
  BaseWriteRepositoryImpl({required this.baseRemoteDataSource});
  final BaseRemoteDataSource baseRemoteDataSource;

  @override
  Future<Result<BaseModel<T>, Failure>> write<T>(
    WriteParams<T> params, {
    AdditionalErrorHandler? additionalHandler,
  }) => baseRemoteDataSource
      .crudCall<T>(params)
      .handleCallbackWithFailure(additionalHandler: additionalHandler);
}
