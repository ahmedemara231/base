part of 'app_pagify.dart';

extension _PagifyCacheFlow<T> on _AppPagifyState<T> {
  void _restoreCachedItems() {
    if (widget.cacheKey != null &&
        widget.cacheFromJson != null &&
        widget.cacheToJson != null) {
      try {
        final saved = ObjectBoxCacheService.read(widget.cacheKey!);
        if (saved?['items'] is! List) return;
        final items = (saved!['items'] as List)
            .map(
              (item) =>
                  widget.cacheFromJson!(Map<String, dynamic>.from(item as Map)),
            )
            .toList();
        _visibleCacheKey = widget.cacheKey;
        _lastSuccessfulItems = items;
        _hasSuccessfulRead = true;
        _showingSavedData = _hasSuccessfulRead;
      } catch (_) {
        /* A malformed cache is never a replacement for a request. */
      }
    }
  }

  Future<void> _onLoading() async {
    _requestError = null;
    await widget.onLoading?.call();
    if (!mounted) return;
    // Pagify checks connectivity before invoking asyncCall. Restore the
    // selected filter's cache before requesting remote data,
    // so offline requests can still display it without entering asyncCall.
    if (!_hasSuccessfulRead || _visibleCacheKey != widget.cacheKey) {
      _revoked = false;
      _restoreCachedItems();
    }
  }

  Future<void> _onSuccess(BuildContext context, List<T> items) async {
    _showingSavedData = false;
    _revoked = false;
    _visibleItems = null;
    _visibleCacheKey = widget.cacheKey;
    _lastSuccessfulItems = List<T>.of(items);
    _hasSuccessfulRead = true;
    if (widget.cacheKey != null &&
        widget.cacheToJson != null &&
        widget.cacheFromJson != null &&
        (widget.canPersistItems?.call() ?? true)) {
      try {
        if (items.isEmpty && !widget.cacheEmptyList) {
          ObjectBoxCacheService.remove(widget.cacheKey!);
        } else {
          ObjectBoxCacheService.save(widget.cacheKey!, {
            'items': items.map(widget.cacheToJson!).toList(),
          });
        }
      } catch (_) {
        // Remote success, including an empty page, is authoritative.
      }
    }
    if (context.mounted) await widget.onSuccess?.call(context, items);
  }

  bool get _canRetainItems =>
      !_revoked &&
      (_visibleCacheKey == widget.cacheKey ||
          (widget.retainItemsOnRefresh && _lastSuccessfulItems.isNotEmpty)) &&
      (_hasSuccessfulRead || _lastSuccessfulItems.isNotEmpty);
}
