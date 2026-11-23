part of '../pagify.dart';

/// An opaque server cursor. Failed requests retain the same cursor for retry.
class CursorPage<T> {
  const CursorPage(
      {required this.items, this.nextCursor, this.hasMore = false});
  final List<T> items;
  final String? nextCursor;
  final bool hasMore;
}

class CursorPaginationState {
  const CursorPaginationState({
    this.nextCursor,
    this.hasMore = false,
    this.loading = false,
    this.loaded = false,
    this.error,
  });
  final String? nextCursor;
  final bool hasMore, loading, loaded;
  final Object? error;
}

/// Supports cursor APIs and custom viewports without a second list owner.
/// It can load before mounting, for example after conversation authorization.
class CursorPagifyController<T> extends PagifyController<T> {
  final pagination = ValueNotifier(const CursorPaginationState());
  Future<CursorPage<T>> Function(String? cursor)? _loader;
  void Function(CursorPage<T> page, bool replace)? _merge;
  FutureOr<void> Function(Object error)? _onError;
  Future<void>? _request;
  int _epoch = 0;
  bool _disposed = false;

  void configure({
    required Future<CursorPage<T>> Function(String? cursor) loadPage,
    void Function(CursorPage<T> page, bool replace)? merge,
    FutureOr<void> Function(Object error)? onError,
  }) {
    _loader = loadPage;
    _merge = merge;
    _onError = onError;
  }

  @override
  bool get isLoading => pagination.value.loading;
  @override
  bool get isSuccess => pagination.value.loaded && !isError;
  @override
  bool get isError => pagination.value.error != null;
  @override
  bool get hasMorePages => pagination.value.hasMore;

  void replaceItems(Iterable<T> values) {
    if (_disposed) {
      return;
    }
    _items.value = List<T>.of(values);
    pagination.value = CursorPaginationState(
      nextCursor: pagination.value.nextCursor,
      hasMore: hasMorePages,
      loading: isLoading,
      loaded: pagination.value.loaded,
      error: pagination.value.error,
    );
  }

  /// Install an authorized context window (e.g. a message deep link).
  void setWindow({required String? nextCursor, required bool hasMore}) {
    if (_disposed) {
      return;
    }
    _epoch++;
    _request = null;
    pagination.value = CursorPaginationState(
      nextCursor: nextCursor,
      hasMore: hasMore,
      loaded: true,
    );
  }

  @override
  Future<void> refresh({bool replacePending = false}) {
    if (_disposed) {
      return Future.value();
    }
    _epoch++;
    _request = null;
    return _load(replace: true);
  }

  @override
  Future<void> loadMore() {
    if (_request != null) {
      return _request!;
    }
    if (!hasMorePages || _disposed) {
      return Future.value();
    }
    return _load(replace: false);
  }

  @override
  Future<void> retry() => pagination.value.loaded ? loadMore() : refresh();

  Future<void> _load({required bool replace}) {
    final loader = _loader;
    if (_disposed || loader == null) {
      return Future.value();
    }
    final epoch = _epoch;
    final previous = pagination.value;
    pagination.value = CursorPaginationState(
      nextCursor: previous.nextCursor,
      hasMore: previous.hasMore,
      loaded: previous.loaded,
      loading: true,
    );
    final task = () async {
      try {
        final page = await loader(replace ? null : previous.nextCursor);
        if (_disposed || epoch != _epoch) {
          return;
        }
        if (_merge case final merge?) {
          merge(page, replace);
        } else {
          replaceItems([if (!replace) ...items, ...page.items]);
        }
        if (_disposed || epoch != _epoch) {
          return;
        }
        pagination.value = CursorPaginationState(
          nextCursor: page.nextCursor,
          hasMore: page.hasMore && page.nextCursor?.isNotEmpty == true,
          loaded: true,
        );
      } catch (error) {
        if (_disposed || epoch != _epoch) {
          return;
        }
        pagination.value = CursorPaginationState(
          nextCursor: previous.nextCursor,
          hasMore: previous.hasMore,
          loaded: replace ? false : previous.loaded,
          error: error,
        );
        await _onError?.call(error);
      } finally {
        if (epoch == _epoch) {
          _request = null;
        }
      }
    }();
    _request = task;
    return task;
  }

  @override
  void clear() {
    if (_disposed) {
      return;
    }
    _epoch++;
    _request = null;
    _items.value = [];
    pagination.value = const CursorPaginationState();
  }

  @override
  void dispose() {
    if (_disposed) {
      return;
    }
    _disposed = true;
    _epoch++;
    pagination.dispose();
    super.dispose();
  }
}
