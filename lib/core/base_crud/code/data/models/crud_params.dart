part of 'model_imports.dart';

enum HttpRequestType {
  get(requestMethod: RequestMethod.get),
  post(requestMethod: RequestMethod.post),
  put(requestMethod: RequestMethod.put),
  patch(requestMethod: RequestMethod.patch),
  delete(requestMethod: RequestMethod.delete);

  final RequestMethod requestMethod;
  const HttpRequestType({required this.requestMethod});
}

/// Shared transport and response parsing; repositories select read/write semantics.
abstract class RequestParams<T> {
  final String api;
  final HttpRequestType httpRequestType;
  final Map<String, dynamic>? body;
  final Map<String, dynamic>? queryParameters;
  final Map<String, dynamic>? headers;
  final T Function(dynamic json)? mapper;
  final bool isFromData;
  final void Function(int, int)? onSendProgress;
  final void Function(int, int)? onReceiveProgress;
  final CancelToken? cancelToken;
  final Duration? sendTimeout;

  const RequestParams({
    required this.api,
    required this.httpRequestType,
    this.body,
    this.queryParameters,
    this.headers,
    this.mapper,
    this.isFromData = false,
    this.onSendProgress,
    this.onReceiveProgress,
    this.cancelToken,
    this.sendTimeout,
  });

  RequestParams<T> copyWith({
    String? api,
    HttpRequestType? httpRequestType,
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    T Function(dynamic json)? mapper,
    bool? isFromData,
    void Function(int, int)? onSendProgress,
    void Function(int, int)? onReceiveProgress,
    CancelToken? cancelToken,
    Duration? sendTimeout,
  });
}

/// Read request with a durable cache and an explicit, typed storage format.
class ReadParams<T> extends RequestParams<T> {
  final String cacheKey;
  final T Function(Map<String, dynamic> json) fromCacheJson;
  final Map<String, dynamic> Function(T) toJson;

  const ReadParams({
    required super.api,
    required super.httpRequestType,
    super.body,
    super.queryParameters,
    super.headers,
    super.mapper,
    super.isFromData = false,
    super.onSendProgress,
    super.onReceiveProgress,
    super.cancelToken,
    super.sendTimeout,
    required this.cacheKey,
    required this.fromCacheJson,
    required this.toJson,
  });

  @override
  ReadParams<T> copyWith({
    String? api,
    HttpRequestType? httpRequestType,
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    T Function(dynamic json)? mapper,
    bool? isFromData,
    void Function(int, int)? onSendProgress,
    void Function(int, int)? onReceiveProgress,
    CancelToken? cancelToken,
    Duration? sendTimeout,
    String? cacheKey,
    T Function(Map<String, dynamic> json)? fromCacheJson,
    Map<String, dynamic> Function(T)? toJson,
  }) => ReadParams<T>(
    api: api ?? this.api,
    httpRequestType: httpRequestType ?? this.httpRequestType,
    body: body ?? this.body,
    queryParameters: queryParameters ?? this.queryParameters,
    headers: headers ?? this.headers,
    mapper: mapper ?? this.mapper,
    isFromData: isFromData ?? this.isFromData,
    onSendProgress: onSendProgress ?? this.onSendProgress,
    onReceiveProgress: onReceiveProgress ?? this.onReceiveProgress,
    cancelToken: cancelToken ?? this.cancelToken,
    sendTimeout: sendTimeout ?? this.sendTimeout,
    cacheKey: cacheKey ?? this.cacheKey,
    fromCacheJson: fromCacheJson ?? this.fromCacheJson,
    toJson: toJson ?? this.toJson,
  );
}

/// Mutation request. Read-cache fallback is intentionally unavailable.
class WriteParams<T> extends RequestParams<T> {
  const WriteParams({
    required super.api,
    required super.httpRequestType,
    super.body,
    super.queryParameters,
    super.headers,
    super.mapper,
    super.isFromData = false,
    super.onSendProgress,
    super.onReceiveProgress,
    super.cancelToken,
    super.sendTimeout,
  });

  @override
  WriteParams<T> copyWith({
    String? api,
    HttpRequestType? httpRequestType,
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    T Function(dynamic json)? mapper,
    bool? isFromData,
    void Function(int, int)? onSendProgress,
    void Function(int, int)? onReceiveProgress,
    CancelToken? cancelToken,
    Duration? sendTimeout,
  }) => WriteParams<T>(
    api: api ?? this.api,
    httpRequestType: httpRequestType ?? this.httpRequestType,
    body: body ?? this.body,
    queryParameters: queryParameters ?? this.queryParameters,
    headers: headers ?? this.headers,
    mapper: mapper ?? this.mapper,
    isFromData: isFromData ?? this.isFromData,
    onSendProgress: onSendProgress ?? this.onSendProgress,
    onReceiveProgress: onReceiveProgress ?? this.onReceiveProgress,
    cancelToken: cancelToken ?? this.cancelToken,
    sendTimeout: sendTimeout ?? this.sendTimeout,
  );
}
