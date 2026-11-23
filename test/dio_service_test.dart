import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:base/core/error/exceptions.dart';
import 'package:base/core/network/dio_service.dart';
import 'package:base/core/network/network_request.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

const _baseUrl = 'https://example.invalid/api/';

class _Adapter implements HttpClientAdapter {
  _Adapter(this.respond);

  final FutureOr<ResponseBody> Function(RequestOptions) respond;
  late RequestOptions request;
  List<int> bytes = const [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    request = options;
    if (requestStream != null) {
      bytes = await requestStream.expand((chunk) => chunk).toList();
    }
    return respond(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(Object data, int status) {
  final String value = jsonEncode(data);
  return ResponseBody.fromString(
    value,
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
      Headers.contentLengthHeader: [utf8.encode(value).length.toString()],
    },
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final NetworkRequest read = NetworkRequest(
    method: RequestMethod.get,
    path: 'sample',
    queryParameters: {'page': 2},
  );

  test('sends Bearer and locale headers and maps a typed response', () async {
    final adapter = _Adapter(
      (_) => _json({
        'data': {'name': 'sample'},
      }, 200),
    );
    final Dio dio = Dio()..httpClientAdapter = adapter;
    addTearDown(dio.close);
    final client = DioService.withDio(dio, baseUrl: _baseUrl);
    client.setToken('bearer opaqueBearerValue');
    client.changeLocale(locale: 'ar');

    final response = await client.callApi<String>(
      read,
      mapper: (data) => (data as Map)['name'] as String,
    );

    expect(response.data, 'sample');
    expect(adapter.request.uri.toString(), '${_baseUrl}sample?page=2');
    expect(
      adapter.request.headers[HttpHeaders.authorizationHeader],
      'Bearer opaqueBearerValue',
    );
    expect(adapter.request.headers[HttpHeaders.acceptLanguageHeader], 'ar');
    expect(adapter.request.headers['Lang'], 'ar');

    client.removeToken();
    await client.callApi<Map<String, dynamic>>(read);
    expect(
      adapter.request.headers.containsKey(HttpHeaders.authorizationHeader),
      isFalse,
    );
  });

  test('rebuilds multipart bodies and reports transfer progress', () async {
    final Directory directory = await Directory.systemTemp.createTemp(
      'base_upload',
    );
    addTearDown(() => directory.delete(recursive: true));
    final File file = await File.fromUri(
      directory.uri.resolve('sample.txt'),
    ).writeAsString('file data');
    final adapter = _Adapter((_) => _json({'data': 'uploaded'}, 200));
    final Dio dio = Dio()..httpClientAdapter = adapter;
    addTearDown(dio.close);
    final client = DioService.withDio(dio, baseUrl: _baseUrl);
    int sent = 0;
    int received = 0;
    final NetworkRequest upload = NetworkRequest(
      method: RequestMethod.post,
      path: 'upload',
      body: {'file': file},
      onSendProgress: (count, _) => sent = count,
      onReceiveProgress: (count, _) => received = count,
    );

    await client.callApi<String>(upload);
    final response = await client.callApi<String>(upload);

    expect(response.data, 'uploaded');
    expect(adapter.request.data, isA<FormData>());
    expect(utf8.decode(adapter.bytes), contains('file data'));
    expect(upload.body?['file'], same(file));
    expect(sent, greaterThan(0));
    expect(received, greaterThan(0));
  });

  test('short-circuits a cancelled read', () async {
    final adapter = _Adapter((_) => throw StateError('Unexpected request'));
    final Dio dio = Dio()..httpClientAdapter = adapter;
    addTearDown(dio.close);
    final client = DioService.withDio(dio, baseUrl: _baseUrl);

    final CancelToken token = CancelToken()..cancel();
    await expectLater(
      client.callApi<Object?>(read.copyWith(cancelToken: token)),
      throwsA(isA<RequestCancelledException>()),
    );
  });

  test('passes cancellation through to a request already in flight', () async {
    final started = Completer<void>();
    final response = Completer<ResponseBody>();
    final adapter = _Adapter((_) {
      started.complete();
      return response.future;
    });
    final Dio dio = Dio()..httpClientAdapter = adapter;
    addTearDown(dio.close);
    final client = DioService.withDio(dio, baseUrl: _baseUrl);
    final CancelToken token = CancelToken();
    final pending = client.callApi<Object?>(read.copyWith(cancelToken: token));
    final assertion = expectLater(
      pending,
      throwsA(isA<RequestCancelledException>()),
    );
    await started.future;
    token.cancel();
    await assertion;
    response.complete(_json({'data': null}, 200));
  });

  test('preserves server messages and handles non-JSON error bodies', () async {
    final adapter = _Adapter(
      (options) => options.path == 'sample'
          ? _json({'message': 'localized backend message'}, 403)
          : ResponseBody.fromString('gateway error', 503),
    );
    final Dio dio = Dio()..httpClientAdapter = adapter;
    addTearDown(dio.close);
    final client = DioService.withDio(dio, baseUrl: _baseUrl);

    await expectLater(
      client.callApi<void>(read),
      throwsA(
        isA<NeedActiveException>().having(
          (error) => error.message,
          'message',
          'localized backend message',
        ),
      ),
    );
    await expectLater(
      client.callApi<void>(read.copyWith(path: 'unavailable')),
      throwsA(
        isA<ServerException>().having(
          (error) => error.statusCode,
          'status',
          503,
        ),
      ),
    );
  });
}
