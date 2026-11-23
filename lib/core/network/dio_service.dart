import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

import '../../config/language/languages.dart';
import '../../config/language/locale_keys.g.dart';
import '../../config/res/config_imports.dart';
import '../base_crud/code/data/models/base_model.dart';
import '../error/exceptions.dart';
import 'api_response_envelope.dart';
import 'extensions.dart';
import 'interceptors/log_interceptor.dart';
import 'network_request.dart';
import 'network_service.dart';
import 'transfer_progress.dart';

@LazySingleton(as: NetworkService)
class DioService implements NetworkService {
  DioService() : this.withDio(Dio());

  @visibleForTesting
  DioService.withDio(this._dio, {String baseUrl = ConstantManager.baseUrl}) {
    _dio.options
      ..baseUrl = baseUrl
      ..connectTimeout = const Duration(
        seconds: ConstantManager.connectTimeoutDuration,
      )
      ..receiveTimeout = const Duration(
        seconds: ConstantManager.recieveTimeoutDuration,
      )
      ..responseType = ResponseType.json;
    _dio.options.headers[HttpHeaders.acceptHeader] = Headers.jsonContentType;
    if (kDebugMode) _dio.interceptors.add(LoggerInterceptor());
  }

  final Dio _dio;
  String? _localeOverride;

  @override
  void setToken(String token) {
    final String value = token.trim().replaceFirst(
      RegExp(r'^Bearer\s+', caseSensitive: false),
      '',
    );
    if (value.isEmpty) {
      removeToken();
    } else {
      _dio.options.headers[HttpHeaders.authorizationHeader] = 'Bearer $value';
    }
    _applyLocale();
  }

  @override
  void removeToken() =>
      _dio.options.headers.remove(HttpHeaders.authorizationHeader);

  @override
  void changeLocale({String? locale}) {
    _localeOverride = locale;
    _applyLocale();
  }

  void _applyLocale() {
    final String language =
        _localeOverride ?? Languages.currentLanguage.languageCode;
    _dio.options.headers[HttpHeaders.acceptLanguageHeader] = language;
    _dio.options.headers['Lang'] = language;
  }

  @override
  Future<BaseModel<T>> callApi<T>(
    NetworkRequest request, {
    T Function(dynamic json)? mapper,
  }) async {
    if (request.cancelToken?.isCancelled ?? false) {
      throw const RequestCancelledException();
    }
    if (_dio.options.baseUrl.isEmpty && !Uri.parse(request.path).hasScheme) {
      throw StateError('Set API_BASE_URL with --dart-define.');
    }
    _applyLocale();

    final NetworkRequest prepared = request.copyWith(
      body: request.body == null
          ? null
          : Map<String, dynamic>.of(request.body!),
    );
    int? transfer;
    try {
      await prepared.prepareRequestData();
      if (request.showDownloadProgress) {
        transfer = TransferProgressRegistry.begin(receiving: true);
      }
      final Response<dynamic> response = await _dio.request<dynamic>(
        request.path,
        data: prepared.isFormData
            ? FormData.fromMap(prepared.body ?? const {})
            : prepared.body,
        queryParameters: request.queryParameters,
        cancelToken: request.cancelToken,
        onSendProgress: request.hasBodyAndProgress()
            ? request.onSendProgress
            : null,
        onReceiveProgress: request.onReceiveProgress == null && transfer == null
            ? null
            : (int received, int total) {
                if (transfer != null) {
                  TransferProgressRegistry.update(transfer, received, total);
                }
                request.onReceiveProgress?.call(received, total);
              },
        options: Options(
          method: request.asString(),
          headers: request.headers,
          sendTimeout: request.sendTimeout,
        ),
      );

      return ApiResponseEnvelope.parse<T>(
        body: response.data,
        statusCode: response.statusCode,
        headers: response.headers.map,
        mapper: mapper,
        isMutation: request.hasBodyAndProgress(),
        onResponseHeaders: request.onResponseHeaders,
      );
    } on DioException catch (error) {
      if (error.type == DioExceptionType.cancel) {
        throw const RequestCancelledException();
      }
      throw _handleError(error);
    } finally {
      if (transfer != null) TransferProgressRegistry.finish(transfer);
    }
  }

  ServerException _handleError(DioException error) {
    final Object? body = error.response?.data;
    final Object? rawMessage = body is Map ? body['message'] : null;
    final String? message = rawMessage is String && rawMessage.trim().isNotEmpty
        ? rawMessage
        : null;

    return switch (error.type) {
      DioExceptionType.connectionTimeout || DioExceptionType.connectionError =>
        NoInternetConnectionException(LocaleKeys.checkInternet),
      DioExceptionType.sendTimeout => NoInternetConnectionException(
        LocaleKeys.checkInternet,
        TransportFailureKind.sendTimeout,
      ),
      DioExceptionType.receiveTimeout => NoInternetConnectionException(
        LocaleKeys.checkInternet,
        TransportFailureKind.receiveTimeout,
      ),
      DioExceptionType.badResponse => switch (error.response?.statusCode) {
        HttpStatus.badRequest => BadRequestException(
          message ?? LocaleKeys.badRequest,
        ),
        HttpStatus.unauthorized => UnauthorizedException(
          message ?? LocaleKeys.badRequest,
        ),
        HttpStatus.locked => BlockedException(message ?? LocaleKeys.badRequest),
        HttpStatus.forbidden => NeedActiveException(
          message ?? LocaleKeys.badRequest,
        ),
        HttpStatus.notFound => NotFoundException(LocaleKeys.notFound),
        HttpStatus.conflict => ConflictException(
          message ?? LocaleKeys.serverError,
        ),
        HttpStatus.internalServerError => InternalServerErrorException(
          message ?? LocaleKeys.serverError,
        ),
        final int? status => ServerException(
          LocaleKeys.serverError,
          statusCode: status,
        ),
      },
      _ => ServerException(
        message ?? LocaleKeys.exceptionError,
        transport: TransportFailureKind.unknown,
      ),
    };
  }
}
