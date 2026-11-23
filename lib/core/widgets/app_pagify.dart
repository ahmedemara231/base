import 'dart:async';
import 'package:flutter/material.dart';
import 'package:base/core/widgets/toast_messages/toast_message.dart';
import 'package:pagify/helpers/data_and_pagination_data.dart';
import 'package:pagify/helpers/errors.dart';
import 'package:pagify/helpers/status_stream.dart';
import 'package:pagify/pagify.dart';
import '../../config/language/locale_keys.g.dart';
import '../error/exceptions.dart';
import '../error/failure.dart';
import '../extensions/widget_extension.dart';
import '../helpers/status_builder.dart';
import '../local_db/objectbox_cache_service.dart';
import 'app_text.dart';
import 'custom_loading.dart';
import 'exeption_view.dart';
part 'pagify_viewport.dart';
part 'pagify_cursor.dart';
part 'pagify_collection.dart';
part 'pagify_collection_row.dart';
part 'pagify_read_state.dart';
part 'pagify_retained_items.dart';
part 'pagify_cache_flow.dart';
part 'pagify_error_mapping.dart';
part 'pagify_view_projection.dart';

enum Ranking { listView, gridView, adaptiveGrid }

class AppPagify<T> extends StatefulWidget {
  static Widget cursor<E>({
    Key? key,
    required CursorPagifyController<E> controller,
    required Widget Function(BuildContext, List<E>, CursorPaginationState)
    builder,
    required Widget empty,
  }) => _CursorPagify<E>(
    key: key,
    controller: controller,
    builder: builder,
    empty: empty,
  );

  final ScrollPhysics? physics;

  /// Natural-height rows for cards that must accommodate larger text.
  final double minimumItemWidth;
  final int maximumColumns;
  final double gridSpacing;
  final int crossAxisCount;
  final double childAspectRatio;
  final Ranking rankingType;
  final ScrollController? scrollController;
  final Future<(List<T>, PaginationData)> Function(
    BuildContext context,
    int page,
  )
  asyncCall;
  final Widget Function(
    BuildContext context,
    List<T> data,
    int index,
    T element,
  )
  itemBuilder;
  final PagifyController<T> pagifyController;

  /// Set to false when the caller owns and disposes the controller.
  final bool disposeController;

  /// Uses the shared pull refresher and waits for the first page to finish.
  final bool enablePullRefresh;

  /// Keeps the last successful collection visible while its first page changes.
  /// The notice must explain that these items belong to the previous response.
  final bool retainItemsOnRefresh;
  final Widget Function(bool isLoading, VoidCallback retry)?
  retainedItemsNotice;
  final FutureOr<void> Function(PagifyAsyncCallStatus)? onUpdateStatus;
  final bool shrinkWrap;
  final Widget? emptyListView;

  /// Scrolls above list/adaptive-grid content, including loading and errors.
  final Widget? header;

  /// Optional editorial section after the first complete row. This changes
  /// presentation only; pagination, cache and entity indices stay unchanged.
  final Widget? afterFirstRow;

  /// Optional display projection for locally filtered collections. Source
  /// items, cache contents and server page boundaries remain untouched.
  final List<T> Function(List<T> items)? filterItems;
  final Widget Function(
    BuildContext context,
    bool hasMorePages,
    bool isLoading,
    String? errorMessage,
    VoidCallback loadMore,
  )?
  filteredFooterBuilder;

  /// Insets collection rows and states without narrowing the scrolling header.
  final EdgeInsetsGeometry contentPadding;

  /// Insets the whole scrollable, including its header and final pagination
  /// controls. Useful when content scrolls underneath floating navigation.
  /// Unlike [contentPadding], this is applied once, not to every row.
  final EdgeInsetsGeometry scrollPadding;
  final bool isReverse;
  final double? cacheExtent;
  final double? itemExtent;
  final String? noConnectionText;

  /// Legacy fallback used by both states when the explicit builders are absent.
  final Widget? loadingBuilder;

  /// Receives the collection viewport constraints, not the unbounded footer's.
  final LayoutWidgetBuilder? initialLoadingBuilder;

  /// Builds one passive placeholder for the next-page loading footer.
  final WidgetBuilder? loadMoreSkeletonItemBuilder;
  final Widget? loadingMoreBuilder;
  final Widget Function(PagifyException error)? errorBuilder;
  final PagifyErrorMapper? errorMapper;
  final FutureOr<void> Function()? onLoading;
  final FutureOr<void> Function(BuildContext, int, PagifyException)? onError;
  final FutureOr<void> Function(BuildContext, List<T>)? onSuccess;
  final FutureOr<void> Function(bool isConnected)? onConnectivityChanged;

  /// Provide a key, policy and both serializers to enable offline storage.
  final String? cacheKey;

  /// Saves an authoritative empty result, replacing any previously saved rows.
  /// If disabled, an empty result removes the old saved collection.
  final bool cacheEmptyList;

  /// Allows retained rows to fill the viewport during a first-page request.
  final bool showRetainedItemsWhileLoading;

  /// Opt in to retaining successful reads when a refresh fails.
  final ErrorType errorType;
  final bool Function()? canPersistItems;
  final Map<String, dynamic> Function(T item)? cacheToJson;
  final T Function(Map<String, dynamic> json)? cacheFromJson;

  const AppPagify({
    super.key,
    required this.asyncCall,
    required this.itemBuilder,
    required this.pagifyController,
    this.disposeController = true,
    this.enablePullRefresh = false,
    this.retainItemsOnRefresh = false,
    this.retainedItemsNotice,
    this.physics,
    this.minimumItemWidth = 320,
    this.maximumColumns = 3,
    this.gridSpacing = 16,
    this.crossAxisCount = 2,
    this.childAspectRatio = 1,
    this.scrollController,
    this.rankingType = Ranking.listView,
    this.onUpdateStatus,
    this.shrinkWrap = true,
    this.emptyListView,
    this.header,
    this.afterFirstRow,
    this.filterItems,
    this.filteredFooterBuilder,
    this.contentPadding = EdgeInsets.zero,
    this.scrollPadding = EdgeInsets.zero,
    this.isReverse = false,
    this.cacheExtent,
    this.itemExtent,
    this.noConnectionText,
    this.loadingBuilder,
    this.initialLoadingBuilder,
    this.loadMoreSkeletonItemBuilder,
    this.loadingMoreBuilder,
    this.errorBuilder,
    this.errorMapper,
    this.onLoading,
    this.onError,
    this.onSuccess,
    this.onConnectivityChanged,
    this.cacheKey,
    this.cacheEmptyList = true,
    this.showRetainedItemsWhileLoading = true,

    this.errorType = ErrorType.defaultView,
    this.canPersistItems,
    this.cacheToJson,
    this.cacheFromJson,
  }) : assert(header == null || rankingType != Ranking.gridView),
       assert(header == null || itemExtent == null),
       assert(!retainItemsOnRefresh || retainedItemsNotice != null),
       assert(!retainItemsOnRefresh || rankingType != Ranking.gridView),
       assert(filterItems == null || rankingType != Ranking.gridView),
       assert(filterItems == null || itemExtent == null),
       assert(filterItems == null || !isReverse);

  @override
  State<AppPagify<T>> createState() => _AppPagifyState<T>();
}

class _AppPagifyState<T> extends State<AppPagify<T>> {
  int _readRevision = 0;
  bool get _usesStableHeader => widget.header != null && !widget.isReverse;

  // Presentation snapshots for cache/refresh notices. Pagify owns the live
  // collection, page boundaries, request lifecycle and retries.
  List<T> _lastSuccessfulItems = const [];
  bool _hasSuccessfulRead = false;
  List<T>? _visibleItems;
  PagifyException? _requestError;
  bool _revoked = false;
  bool _showingSavedData = false;
  String? _visibleCacheKey;
  ScrollPosition? _externalPosition;

  @override
  void initState() {
    super.initState();
    _visibleCacheKey = widget.cacheKey;
    _restoreCachedItems();
  }

  Future<(List<T>, PaginationData)> _loadPage(
    BuildContext context,
    int page,
  ) async {
    if (!mounted) {
      throw const RequestCancelledException();
    }
    if (page == 1) {
      _readRevision++;
    }
    final revision = _readRevision;
    final key = widget.cacheKey;
    try {
      final result = await widget.asyncCall(context, page);
      if (!mounted || revision != _readRevision || key != widget.cacheKey) {
        throw const RequestCancelledException();
      }
      return result;
    } catch (_) {
      if (!mounted || revision != _readRevision) {
        throw const RequestCancelledException();
      }
      rethrow;
    }
  }

  @override
  void didUpdateWidget(covariant AppPagify<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.cacheKey != widget.cacheKey ||
        oldWidget.pagifyController != widget.pagifyController) {
      _readRevision++;
    }
  }

  void _bindExternalPosition(BuildContext? notificationContext) {
    final external = widget.scrollController;
    final position = notificationContext == null
        ? null
        : Scrollable.maybeOf(notificationContext)?.position;
    if (external == null ||
        position == null ||
        identical(position, _externalPosition)) {
      return;
    }
    if (_externalPosition != null &&
        external.positions.contains(_externalPosition)) {
      external.detach(_externalPosition!);
    }
    _externalPosition = position;
    external.attach(position);
  }

  Future<void> _onUpdateStatus(PagifyAsyncCallStatus status) async {
    _visibleItems = null;
    await widget.onUpdateStatus?.call(status);
  }

  @override
  void dispose() {
    _readRevision++;
    if (_externalPosition != null &&
        widget.scrollController?.positions.contains(_externalPosition) ==
            true) {
      widget.scrollController!.detach(_externalPosition!);
    }
    if (widget.disposeController) {
      widget.pagifyController.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _PagifyViewport<T>(owner: this);
}
