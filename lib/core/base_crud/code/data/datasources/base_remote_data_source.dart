part of '../base_data_imports.dart';

abstract class BaseRemoteDataSource {
  Future<BaseModel<T>> crudCall<T>(RequestParams<T> param);
}

@LazySingleton(as: BaseRemoteDataSource)
class BaseRemoteDataSourceImpl implements BaseRemoteDataSource {
  final NetworkService dioService;

  BaseRemoteDataSourceImpl({required this.dioService});

  @override
  Future<BaseModel<T>> crudCall<T>(RequestParams<T> param) async {
    final response = await dioService.callApi<T>(
      NetworkRequest(
        path: param.api,
        method: param.httpRequestType.requestMethod,
        body: param.body,
        isFormData: param.isFromData,
        queryParameters: param.queryParameters,
        headers: param.headers,
        onSendProgress: param.onSendProgress,
        onReceiveProgress: param.onReceiveProgress,
        cancelToken: param.cancelToken,
        sendTimeout: param.sendTimeout,
      ),
      mapper: param.mapper,
    );

    return response;
  }
}
