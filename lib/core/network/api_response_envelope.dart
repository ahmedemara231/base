import '../../config/language/locale_keys.g.dart';
import '../base_crud/code/data/models/base_model.dart';
import '../error/exceptions.dart';
import '../error/failure.dart';
import 'response_metadata.dart';

/// Decode the shared payload once. Optional copy and additive metadata do not
/// determine whether an otherwise valid resource was returned.
abstract final class ApiResponseEnvelope {
  static BaseModel<T> parse<T>({
    required Object? body,
    required int? statusCode,
    required Map<String, List<String>> headers,
    T Function(dynamic)? mapper,
    bool isMutation = false,
    void Function(Map<String, String>)? onResponseHeaders,
  }) {
    try {
      if (statusCode == null ||
          statusCode < 200 ||
          statusCode >= 300 ||
          body is! Map ||
          !body.containsKey('data')) {
        throw const FormatException('Invalid JSON API envelope.');
      }
      final payload = body['data'];
      final metadata = ResponseMetadata.fromHeaders(statusCode, headers);
      onResponseHeaders?.call(metadata.headers);
      final dynamic input = payload is List && metadata.isPaginated
          ? metadata.collection(payload)
          : payload;
      return BaseModel<T>.fromJson(
        Map<String, dynamic>.from(body),
        jsonToModel: (_) => mapper == null ? input as T : mapper(input),
      ).copyWith(readSource: ReadSource.remote);
    } on RequestCancelledException {
      rethrow;
    } on ServerException {
      rethrow;
    } on Failure catch (failure) {
      throw ServerException(
        failure.message,
        statusCode:
            failure.statusCode ?? (failure.revokesCachedContent ? 403 : null),
        transport: failure.transport,
      );
    } catch (_) {
      throw ServerException(
        isMutation
            ? LocaleKeys.requestMalformedResponse
            : LocaleKeys.exceptionError,
        transport: TransportFailureKind.malformedResponse,
      );
    }
  }
}
