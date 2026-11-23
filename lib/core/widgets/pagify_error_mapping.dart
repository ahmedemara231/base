part of 'app_pagify.dart';

extension _PagifyErrorMapping<T> on _AppPagifyState<T> {
  PagifyErrorMapper get _errorMapper => PagifyErrorMapper(
    errorWhenDio:
        widget.errorMapper?.errorWhenDio ??
        (error) {
          final data = error.response?.data;
          return PagifyApiRequestException(
            data is Map
                ? (data['message'] ?? data['msg'])?.toString() ??
                      LocaleKeys.exceptionError
                : LocaleKeys.exceptionError,
            pagifyFailure: RequestFailureData(
              statusCode: error.response?.statusCode,
              statusMsg: error.response?.statusMessage,
            ),
          );
        },
    errorWhenHttp: widget.errorMapper?.errorWhenHttp,
    errorWhenOther:
        widget.errorMapper?.errorWhenOther ??
        (error) => switch (error) {
          RequestCancelledException() => PagifyCancelledException(),
          Failure() => PagifyApiRequestException(
            error.message,
            pagifyFailure: RequestFailureData(
              statusCode: error.revokesCachedContent
                  ? error.statusCode ?? 403
                  : error.statusCode,
              statusMsg: error.message,
            ),
          ),
          ServerException() => PagifyApiRequestException(
            error.message,
            pagifyFailure: RequestFailureData(
              statusCode: error.statusCode,
              statusMsg: error.message,
            ),
          ),
          _ => null,
        },
  );

  Future<void> _onError(
    BuildContext context,
    int page,
    PagifyException error,
  ) async {
    _requestError = error;
    if (error is PagifyApiRequestException &&
        Failure.revocationStatusCodes.contains(
          error.pagifyFailure.statusCode,
        )) {
      _revoked = true;
      _lastSuccessfulItems = const [];
      _hasSuccessfulRead = false;
      _showingSavedData = false;
      widget.pagifyController.clear();
      if (widget.cacheKey case final key?) {
        try {
          ObjectBoxCacheService.remove(key);
        } catch (_) {
          // Storage failure must not keep revoked content on screen.
        }
      }
    }
    if (_canRetainItems && !_revoked && error is! PagifyCancelledException) {
      Messages.showReadError(error.msg);
    }
    await widget.onError?.call(context, page, error);
  }
}
