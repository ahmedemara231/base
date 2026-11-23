import 'package:dio/dio.dart';

class HeadersInterceptor extends Interceptor {
  HeadersInterceptor(this._headersProvider);

  final Map<String, dynamic> Function() _headersProvider;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    for (final header in _headersProvider().entries) {
      options.headers.putIfAbsent(header.key, () => header.value);
    }
    handler.next(options);
  }
}
