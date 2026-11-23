part of 'app_dropinity.dart';

extension _DropinityCacheFlow<FullResponse, Model>
    on _AppDropinityState<FullResponse, Model> {
  bool get _canCache =>
      widget.cacheKey != null &&
      widget.cacheFromJson != null &&
      widget.cacheToJson != null;

  void _restoreRead() {
    if (!_canCache) return;
    try {
      final saved = ObjectBoxCacheService.read(widget.cacheKey!);
      if (saved?['items'] is! List) return;
      _lastItems = (saved!['items'] as List)
          .map(
            (item) =>
                widget.cacheFromJson!(Map<String, dynamic>.from(item as Map)),
          )
          .toList();
      _hasData = true;
    } catch (_) {
      // An invalid projection is a miss, never a partial success.
    }
  }

  Future<void> _onLoading() async {
    if (!mounted) return;
    if (_cacheKey != widget.cacheKey) {
      _cacheKey = widget.cacheKey;
      _lastItems = [];
      _hasData = false;
      _pagifyController!.clear();
      _restoreRead();
    }
    _revision++;
    _requestError = null;
    _readCompletion ??= Completer<void>();
    _feedback.value = (true, null);
    // Populate the package's actual selectable rows during loading. This emits
    // a local list change, never its remote-success callback.
    if (_hasData && _pagifyController!.items.isEmpty) {
      for (final item in _lastItems) {
        _pagifyController!.addItem(item);
      }
    }
  }

  Future<void> _onSuccess(BuildContext context, List<dynamic> items) async {
    if (!mounted) {
      return;
    }
    _lastItems = items.cast<Model>().toList();
    _hasData = true;
    _feedback.value = (false, null);
    if (_canCache) {
      try {
        if (_lastItems.isEmpty && !widget.cacheEmptyList) {
          ObjectBoxCacheService.remove(widget.cacheKey!);
        } else {
          ObjectBoxCacheService.save(widget.cacheKey!, {
            'items': _lastItems.map(widget.cacheToJson!).toList(),
          });
        }
      } catch (_) {}
    }
    _completeRead();
  }

  void _onError(BuildContext context, int page, PagifyException error) {
    if (!mounted) {
      return;
    }
    final message = (_requestError ?? error).msg;
    _feedback.value = (false, message);
    if (_hasData && error is! PagifyCancelledException) {
      Messages.showReadError(message, onRetry: _retry);
    }
    _completeRead();
  }
}
