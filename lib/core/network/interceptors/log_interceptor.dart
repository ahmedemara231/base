import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../network_logging_policy.dart';

class AnsiColors {
  static const String resetColor = '\x1B[0m';
  static const String redColor = '\x1B[31m'; // Red
  static const String greenColor = '\x1B[32m'; // Green
  static const String yellowColor = '\x1B[33m'; // Yellow
  static const String cyanColor = '\x1B[36m'; // Cyan
  static const String underlined = '\x1B[4m'; // Light Yellow
  static const String blueColor = '\x1B[34m'; // Light
  static const String bold = '\x1B[1m'; // Light
}

enum Level {
  debug(color: AnsiColors.cyanColor, text: '[DEBUG]'),
  info(color: AnsiColors.greenColor, text: '[INFO]'),
  warning(color: AnsiColors.yellowColor, text: '[WARNING]'),
  error(color: AnsiColors.redColor, text: '[ERROR]'),
  alien(color: AnsiColors.redColor, text: '[ALIEN]');

  const Level({required this.color, required this.text});

  final String color;
  final String text;
}

// log different colors
void logDebug(String message, {Level level = Level.info}) {
  final now = DateTime.now();
  final timeString =
      '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}';

  if (kDebugMode) {
    try {
      final String logMessage =
          '${level.color}${level.text}[$timeString] ${message.split('\n').map((e) => '${level.color}$e').join('\n')}${AnsiColors.resetColor}';
      log(
        logMessage,
        name: '${AnsiColors.blueColor}Network${AnsiColors.resetColor}',
      );
    } catch (_) {
      // Diagnostic failures must not affect transport or expose exception text.
    }
  }
}

class LoggerInterceptor extends Interceptor {
  LoggerInterceptor({void Function(String message, Level level)? output})
    : _output = output ?? _defaultOutput;

  final void Function(String message, Level level) _output;

  static void _defaultOutput(String message, Level level) =>
      logDebug(message, level: level);

  void _emit(
    RequestOptions options,
    String outcome,
    Level level, {
    int? statusCode,
  }) {
    if (!kDebugMode || NetworkLoggingPolicy.suppressPayloads(options.path)) {
      return;
    }
    // Even headers and URI components can contain credentials on ordinary
    // endpoints. Only allowlisted transport facts reach the output sink.
    final metadata = NetworkLoggingPolicy.metadata(
      method: options.method,
      statusCode: statusCode,
    );
    try {
      _output('$outcome: $metadata', level);
    } catch (_) {
      // A diagnostic sink must never interrupt interceptor completion.
    }
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _emit(
      err.requestOptions,
      'error',
      Level.error,
      statusCode: err.response?.statusCode,
    );

    return super.onError(err, handler);
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    _emit(options, 'request', Level.info);
    return super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    _emit(
      response.requestOptions,
      'response',
      Level.debug,
      statusCode: response.statusCode,
    );

    return super.onResponse(response, handler);
  }

  // Retained for existing callers; raw paths are never used by the log sink.
  String getRequestPath(RequestOptions options) {
    return '${options.baseUrl}${options.path}${options.queryParameters.isEmpty ? '' : '?${options.queryParameters.entries.map((e) => '${e.key}=${e.value}').join('&')}'}';
  }
}
