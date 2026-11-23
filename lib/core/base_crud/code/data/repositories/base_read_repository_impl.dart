part of '../base_data_imports.dart';

@LazySingleton(as: BaseReadRepository)
class BaseReadRepositoryImpl implements BaseReadRepository {
  final BaseRemoteDataSource baseRemoteDataSource;
  BaseReadRepositoryImpl({required this.baseRemoteDataSource});

  @override
  Future<BaseModel<T>?> readCache<T>(ReadParams<T> params) =>
      CachedRead.read(params);

  @override
  Future<Result<BaseModel<T>, Failure>> read<T>(
    ReadParams<T> params, {
    AdditionalErrorHandler? additionalHandler,
  }) => baseRemoteDataSource
      .crudCall<T>(params)
      .handleCallbackWithCache(
        params: params,
        additionalHandler: additionalHandler,
      );
}
