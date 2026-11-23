import 'package:equatable/equatable.dart';
import 'exceptions.dart';

typedef AdditionalErrorHandler =
    Failure? Function(Object error, StackTrace stackTrace);

class Failure extends Equatable {
  static const revocationStatusCodes = <int>{401, 403, 404, 410, 423};
  final String message;
  final int? statusCode;
  final TransportFailureKind? transport;

  const Failure(this.message, {this.statusCode, this.transport});

  bool get revokesCachedContent => revocationStatusCodes.contains(statusCode);
  bool get outcomeUnknown =>
      (statusCode ?? 0) >= 500 ||
      transport == TransportFailureKind.malformedResponse ||
      transport == TransportFailureKind.unknown;

  factory Failure.fromException(ServerException error) => Failure(
    error.message,
    statusCode: error.statusCode,
    transport: error.transport,
  );

  @override
  List<Object?> get props => [message, statusCode, transport];
}

class ServerFailure extends Failure {
  const ServerFailure(super.message, {super.statusCode, super.transport});
}

class AccessDeniedFailure extends Failure {
  const AccessDeniedFailure(super.message);

  @override
  bool get revokesCachedContent => true;
}
