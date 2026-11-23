import 'dart:async';
import 'dart:convert';
import 'dart:developer' as dev;
import 'dart:io';
import 'dart:math' as math;
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'helpers/data_and_pagination_data.dart';
import 'helpers/errors.dart';
import 'helpers/status_stream.dart';

part 'helpers/controller.dart';
part 'helpers/cursor_controller.dart';
part 'helpers/ranking.dart';
part 'helpers/scroll_controller.dart';
part 'widgets/text.dart';
part 'extensions/null_extension.dart';
part 'extensions/zero_extension.dart';
part 'helpers/add_frame.dart';
part 'helpers/custom_bool.dart';

/// [FullResponse] is the type of the API response.
/// [Model] is the type of each data item in the list.
class Pagify<FullResponse, Model> extends StatefulWidget {
  /// scroll physics [ScrollPhysics]
  final ScrollPhysics? physics;

  /// custom Scroll controller [ScrollController]
  final ScrollController? scrollController;

  /// [padding] property in list and grid view
  final EdgeInsetsGeometry padding;

  /// [itemExtent] property in list and grid view
  final double? itemExtent;

  /// [cacheExtent] property in list and grid view
  final double? cacheExtent;

  /// Called whenever the async call status changes.
  final FutureOr<void> Function(PagifyAsyncCallStatus status)? onUpdateStatus;

  /// Whether the list should be displayed in reverse order.
  final bool isReverse;

  /// Whether to show a "No Data" alert when no data is available.
  final bool showNoDataAlert;

  /// Determines the layout type (grid or list).
  final _RankingType _rankingType;

  /// Maps network and HTTP errors to messages.
  final PagifyErrorMapper errorMapper;

  /// Callback to handle scroll position changes.
  final void Function(
    ScrollPosition position,
    bool isMaxTop,
    bool isMaxBottom,
    bool isMiddle,
  )? onScrollPositionChanged;

  /// listen to network connectivity changes
  final bool listenToNetworkConnectivityChanges;

  /// make action when connectivity changed
  final FutureOr<void> Function(bool isConnected)? onConnectivityChanged;

  /// Callback fired before an async call starts loading.
  final FutureOr<void> Function()? onLoading;

  /// Callback fired when data is successfully fetched.
  final FutureOr<void> Function(BuildContext context, List<Model> data)?
      onSuccess;

  /// Callback fired when an error occurs while fetching data.
  final FutureOr<void> Function(
    BuildContext context,
    int currentPage,
    PagifyException exception,
  )? onError;

  /// The asynchronous API call to fetch paginated data.
  final Future<FullResponse> Function(BuildContext context, int currentPage)
      asyncCall;

  /// Maps the API [FullResponse] to a [PagifyData] object containing items and pagination info.
  final PagifyData<Model> Function(FullResponse response) mapper;

  /// Builds each list/grid item widget.
  final Widget Function(
    BuildContext context,
    List<Model> data,
    int index,
    Model element,
  ) itemBuilder;

  /// Custom loading widget to display while fetching data.
  final Widget? loadingBuilder;

  /// Custom widget to display when an error occurs.
  final Widget Function(PagifyException e)? errorBuilder;

  /// choose if need to ignore [ErrorBuilder] and keep the list visible when error occurs and list is not empty
  final bool ignoreErrorBuilderWhenErrorOccursAndListIsNotEmpty;

  /// Custom widget to display when the data list is empty.
  final Widget? emptyListView;

  /// A scrolling header whose state survives loading, empty and error changes.
  /// Available for forward lists with natural item heights.
  final Widget? header;

  /// Controller for interacting with the pagination state.
  final PagifyController<Model> controller;

  /// Scroll direction for the list/grid.
  final Axis? scrollDirection;

  /// Whether the list/grid should shrink-wrap its contents.
  final bool? shrinkWrap;

  /// Spacing between rows in [GridView].
  final double? mainAxisSpacing;

  /// Spacing between columns in [GridView].
  final double? crossAxisSpacing;

  /// Aspect ratio for each child in [GridView].
  final double? childAspectRatio;

  /// Number of columns in [GridView].
  final int? crossAxisCount;

  /// Text to display when there is no internet connection.
  final String? noConnectionText;

  /// Implicit Scrolling [bool]
  final bool? allowImplicitScrolling;

  /// page snapping [bool]
  final bool? pageSnapping;

  /// on page changed [Function]
  final void Function(int)? onPageChanged;

  /// page view controller [PageController]
  final PageController? pageController;

  /// Optional cache key for offline support.
  /// Must be provided together with [cacheToJson], [cacheFromJson], [onSaveCache], and [onReadCache].
  final String? cacheKey;

  /// Converts a [Model] item to a JSON map for caching.
  final Map<String, dynamic> Function(Model item)? cacheToJson;

  /// Converts a cached JSON map back to a [Model] item.
  final Model Function(Map<String, dynamic> json)? cacheFromJson;

  /// Called to persist the fetched items list when a request succeeds.
  final void Function(String key, List<Map<String, dynamic>> items)?
      onSaveCache;

  /// Called to restore items from cache when a request fails.
  /// Return `null` or an empty list if no cache exists.
  final List<Map<String, dynamic>>? Function(String key)? onReadCache;

  /// Identity of the query/account/environment served by this widget.
  /// Results are discarded if this changes while a request is pending.
  final Object? requestScope;

  /// Allows callers to reject work after their account/session has ended.
  final bool Function()? isRequestActive;

  /// Creates a paginated widget with a [GridView] layout.
  Pagify.gridView({
    super.key,
    required this.controller,
    required this.asyncCall,
    required this.mapper,
    required this.errorMapper,
    required this.itemBuilder,
    this.physics,
    this.scrollController,
    this.onScrollPositionChanged,
    this.padding = const EdgeInsets.all(0),
    this.cacheExtent,
    this.listenToNetworkConnectivityChanges = false,
    this.onConnectivityChanged,
    this.onUpdateStatus,
    this.isReverse = false,
    this.onLoading,
    this.onSuccess,
    this.onError,
    this.ignoreErrorBuilderWhenErrorOccursAndListIsNotEmpty = false,
    this.showNoDataAlert = false,
    this.loadingBuilder,
    this.errorBuilder,
    this.emptyListView,
    this.mainAxisSpacing,
    this.crossAxisSpacing,
    this.childAspectRatio = 1,
    this.scrollDirection,
    this.crossAxisCount,
    this.noConnectionText,
    this.cacheKey,
    this.cacheToJson,
    this.cacheFromJson,
    this.onSaveCache,
    this.onReadCache,
    this.requestScope,
    this.isRequestActive,
  })  : _rankingType = _RankingType.gridView,
        header = null,
        shrinkWrap = true,
        itemExtent = null,
        pageSnapping = null,
        allowImplicitScrolling = null,
        onPageChanged = null,
        pageController = null,
        assert(
          errorMapper.errorWhenHttp._isNotNull ||
              errorMapper.errorWhenDio._isNotNull,
        ),
        assert(cacheExtent._isNotEqualZero),
        assert(
          (listenToNetworkConnectivityChanges &&
                  (onConnectivityChanged._isNull ||
                      onConnectivityChanged._isNotNull)) ||
              (!listenToNetworkConnectivityChanges &&
                  onConnectivityChanged._isNull),
        );

  /// Creates a paginated widget with a [ListView] layout.
  Pagify.listView({
    super.key,
    required this.controller,
    required this.asyncCall,
    required this.mapper,
    required this.errorMapper,
    required this.itemBuilder,
    this.physics,
    this.scrollController,
    this.onScrollPositionChanged,
    this.padding = const EdgeInsets.all(0),
    this.itemExtent,
    this.cacheExtent,
    this.listenToNetworkConnectivityChanges = false,
    this.onConnectivityChanged,
    this.onUpdateStatus,
    this.isReverse = false,
    this.onLoading,
    this.onSuccess,
    this.onError,
    this.ignoreErrorBuilderWhenErrorOccursAndListIsNotEmpty = false,
    this.showNoDataAlert = false,
    this.loadingBuilder,
    this.errorBuilder,
    this.emptyListView,
    this.header,
    this.shrinkWrap,
    this.scrollDirection,
    this.noConnectionText,
    this.cacheKey,
    this.cacheToJson,
    this.cacheFromJson,
    this.onSaveCache,
    this.onReadCache,
    this.requestScope,
    this.isRequestActive,
  })  : _rankingType = _RankingType.listView,
        crossAxisCount = null,
        childAspectRatio = null,
        crossAxisSpacing = null,
        mainAxisSpacing = null,
        pageSnapping = null,
        allowImplicitScrolling = null,
        onPageChanged = null,
        pageController = null,
        assert(header == null || (!isReverse && itemExtent == null)),
        assert(
          errorMapper.errorWhenHttp._isNotNull ||
              errorMapper.errorWhenDio._isNotNull,
        ),
        assert(itemExtent._isNotEqualZero && cacheExtent._isNotEqualZero),
        assert(
          (listenToNetworkConnectivityChanges &&
                  (onConnectivityChanged._isNull ||
                      onConnectivityChanged._isNotNull)) ||
              (!listenToNetworkConnectivityChanges &&
                  onConnectivityChanged._isNull),
        );

  /// Creates a paginated widget with a [PageView] layout.
  Pagify.pageView({
    super.key,
    required this.controller,
    required this.asyncCall,
    required this.mapper,
    required this.errorMapper,
    required this.itemBuilder,
    this.physics,
    this.onPageChanged,
    this.allowImplicitScrolling,
    this.pageController,
    this.pageSnapping,
    this.onScrollPositionChanged,
    this.listenToNetworkConnectivityChanges = false,
    this.onConnectivityChanged,
    this.onUpdateStatus,
    this.isReverse = false,
    this.onLoading,
    this.onSuccess,
    this.onError,
    this.ignoreErrorBuilderWhenErrorOccursAndListIsNotEmpty = false,
    this.showNoDataAlert = false,
    this.loadingBuilder,
    this.errorBuilder,
    this.emptyListView,
    this.scrollDirection,
    this.noConnectionText,
    this.cacheKey,
    this.cacheToJson,
    this.cacheFromJson,
    this.onSaveCache,
    this.onReadCache,
    this.requestScope,
    this.isRequestActive,
  })  : _rankingType = _RankingType.pageView,
        header = null,
        crossAxisCount = null,
        childAspectRatio = null,
        crossAxisSpacing = null,
        mainAxisSpacing = null,
        itemExtent = null,
        cacheExtent = null,
        shrinkWrap = null,
        scrollController = null,
        padding = const EdgeInsets.all(0),
        assert(
          errorMapper.errorWhenHttp._isNotNull ||
              errorMapper.errorWhenDio._isNotNull,
        ),
        assert(
          (listenToNetworkConnectivityChanges &&
                  (onConnectivityChanged._isNull ||
                      onConnectivityChanged._isNotNull)) ||
              (!listenToNetworkConnectivityChanges &&
                  onConnectivityChanged._isNull),
        );

  @override
  State<Pagify<FullResponse, Model>> createState() =>
      _PagifyState<FullResponse, Model>();
}

/// [State] object of pagify widget object
class _PagifyState<FullResponse, Model>
    extends State<Pagify<FullResponse, Model>> {
  late RetainableScrollController _scrollController =
      RetainableScrollController(coordinator: widget.scrollController);
  late AsyncCallStatusInterceptor _asyncCallState;
  int _totalPages = 0;
  int _currentPage = 1;
  int _requestVersion = 0;
  Completer<void>? _pendingRequest;
  Object? _pendingScope;
  bool _refreshing = false;
  StreamSubscription<PagifyAsyncCallStatus>? _statusSubscription;

  void _listenStatusChanges() {
    _statusSubscription = _asyncCallState.listenStatusChanges.listen(
      (event) => widget.onUpdateStatus!(event),
    );
  }

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    widget.controller
      .._initPagifyState(this)
      .._initScrollController();
    _asyncCallState = AsyncCallStatusInterceptor();
    if (widget.listenToNetworkConnectivityChanges) {
      _listenToNetworkChanges();
    }
    if (widget.onUpdateStatus._isNotNull) {
      _listenStatusChanges();
    }

    _fetchDataFirstTime();
  }

  @override
  void didUpdateWidget(covariant Pagify<FullResponse, Model> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.requestScope != widget.requestScope) {
      // A caller can request refresh before Flutter rebuilds the new filter.
      // That request belongs to the old scope and will be discarded. Start
      // the replacement here, after the query/cache identity is installed.
      _fetchDataFirstTime();
    }
    if (oldWidget.scrollController != widget.scrollController) {
      final previous = _scrollController;
      previous.removeListener(_onScroll);
      _scrollController =
          RetainableScrollController(coordinator: widget.scrollController);
      _scrollController.addListener(_onScroll);
      widget.controller._initScrollController();
      // Scrollable detaches the old controller during the following build.
      WidgetsBinding.instance.addPostFrameCallback((_) => previous.dispose());
    }
  }

  @override
  void dispose() {
    _requestVersion++;
    _pendingRequest?.complete();
    _pendingRequest = null;
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _asyncCallState.dispose();
    _connectivitySubscription?.cancel();
    _statusSubscription?.cancel();
    super.dispose();
  }

  late PagifyException _pagifyException;
  late PagifyApiRequestException _failure;

  void _logError(Exception e) {
    if (e is DioException) {
      String prettyJson = const JsonEncoder.withIndent(
        '  ',
      ).convert(e.response?.data);
      dev.log('error : $prettyJson');
    } else if (e is HttpException) {
      String prettyJson = const JsonEncoder.withIndent('  ').convert(e.message);
      dev.log('error : $prettyJson');
    }
  }

  PagifyException _mapError(Object error) {
    if (error is PagifyException) {
      return error;
    }
    if (error is DioException) {
      return widget.errorMapper.errorWhenDio?.call(error) ??
          PagifyApiRequestException.initial();
    }
    if (error is HttpException) {
      return widget.errorMapper.errorWhenHttp?.call(error) ??
          PagifyApiRequestException.initial();
    }
    return widget.errorMapper.errorWhenOther?.call(error) ??
        PagifyApiRequestException(
          'There is error occur $error',
          pagifyFailure: RequestFailureData.initial(),
        );
  }

  Future<void> _errorHandler(Object error, {bool Function()? isActive}) async {
    final exception = _mapError(error);
    if (exception is PagifyCancelledException) {
      _asyncCallState.updateAllStatues(PagifyAsyncCallStatus.initial);
      return;
    }
    _pagifyException = exception;
    _failure = exception is PagifyApiRequestException
        ? exception
        : PagifyApiRequestException(
            exception.msg,
            pagifyFailure: RequestFailureData.initial(),
          );
    if (error is Exception) {
      _logError(error);
    }
    await widget.onError?.call(context, _currentPage, exception);
    if (!mounted || !(isActive?.call() ?? true)) {
      return;
    }
    _asyncCallState.updateAllStatues(
      exception is PagifyNetworkException
          ? PagifyAsyncCallStatus.networkError
          : PagifyAsyncCallStatus.error,
    );
  }

  void _onScroll() => unawaited(_startScrolling());

  bool get _isMaxTop =>
      _scrollController.position.pixels ==
      _scrollController.position.minScrollExtent;

  bool get _isMaxBottom =>
      _scrollController.position.pixels ==
      _scrollController.position.maxScrollExtent;

  void _listenToScrollPositionChanges() => widget.onScrollPositionChanged?.call(
        _scrollController.position,
        _isMaxTop,
        _isMaxBottom,
        (!_isMaxTop && !_isMaxBottom),
      );

  Future<void> _startScrolling() async {
    if (_scrollController.positions.length != 1) {
      return;
    }
    _listenToScrollPositionChanges();
    if (widget.isReverse ? _isMaxTop : _isMaxBottom) {
      await _fetchPage(refresh: false);
    }
  }

  Future<void> _fetchPage(
      {required bool refresh, bool replacePending = false}) {
    if (!mounted || !(widget.isRequestActive?.call() ?? true)) {
      return Future.value();
    }
    final pending = _pendingRequest;
    if (!replacePending &&
        pending != null &&
        _pendingScope == widget.requestScope &&
        (!refresh || _refreshing)) {
      return pending.future;
    }
    if (!refresh && !_hasMoreData) {
      return Future.value();
    }

    final version = ++_requestVersion;
    final scope = widget.requestScope;
    pending?.complete();
    final completer = Completer<void>();
    _pendingRequest = completer;
    _pendingScope = scope;
    _refreshing = refresh;
    bool active() =>
        mounted &&
        version == _requestVersion &&
        scope == widget.requestScope &&
        (widget.isRequestActive?.call() ?? true);

    Future<void> request() async {
      try {
        // Loading callbacks may update ancestors while Pagify is mounting.
        await Future<void>.value();
        if (!active()) {
          return;
        }
        if (refresh) {
          _currentPage = 1;
          widget.controller.clear();
        }
        _asyncCallState.updateAllStatues(PagifyAsyncCallStatus.loading);
        await widget.onLoading?.call();
        if (!active()) {
          return;
        }
        if (widget.scrollController == null) {
          _scrollController.retainOffset();
        }
        final response = await _callApi(widget.asyncCall, active);
        if (!mounted || !active()) {
          return;
        }
        final result = widget.mapper(response);
        _totalPages = result.paginationData.totalPages;
        _currentPage++;
        widget.controller._updateItems(
          newItems: result.data,
          isReverse: !refresh && widget.isReverse,
        );
        _saveCacheIfNeeded();
        await widget.onSuccess?.call(context, _itemsList);
        if (!active()) {
          return;
        }
        _asyncCallState.updateAllStatues(PagifyAsyncCallStatus.success);
        if (!refresh && widget.scrollController == null) {
          _scrollController.restoreOffset(
            isReverse: widget.isReverse,
            subList: result.data,
            totalCurrentItems: _itemsList.length,
            itemExtent: widget.itemExtent,
          );
        } else if (widget.isReverse) {
          _Frame.addBefore(() {
            if (active()) {
              _scrollDownWhileGetDataFirstTimeWhenReverse();
            }
          });
        }
      } catch (error) {
        if (!active()) {
          return;
        }
        final exception = _mapError(error);
        await _errorHandler(exception, isActive: active);
        if (active() &&
            exception is! PagifyCancelledException &&
            _itemsIsEmpty) {
          _tryRestoreFromCache();
        }
      } finally {
        if (version == _requestVersion) {
          _pendingRequest = null;
          if (!completer.isCompleted) {
            completer.complete();
          }
        }
      }
    }

    unawaited(request());
    return completer.future;
  }

  late final Connectivity _connectivity = Connectivity();

  Future<void> _checkAndMake({
    required List<ConnectivityResult> connectivityResult,
    required FutureOr<void> Function() onConnected,
    required FutureOr<void> Function() onDisconnected,
  }) async {
    if (connectivityResult.contains(ConnectivityResult.none)) {
      await onDisconnected.call();
    } else {
      await onConnected.call();
    }
  }

  String get _getNoInternetText =>
      widget.noConnectionText ?? 'Check your internet connection';

  Future<FullResponse> _callApi(
    Future<FullResponse> Function(BuildContext context, int currentPage)
        asyncCall,
    bool Function() active,
  ) async {
    // Interface availability is only a hint (notably on iOS simulators and
    // during network handovers). Let the actual request determine reachability.
    if (!active()) {
      throw PagifyCancelledException();
    }
    return asyncCall(context, _currentPage);
  }

  final _CustomBool _isFirstFireToInternetInterceptor = _CustomBool(true);

  FutureOr<void> _checkIsFirstTime(
    _CustomBool val, {
    required FutureOr<void> Function() onNotFirstTime,
  }) async {
    if (val.isFirst) {
      val.isFirst = false;
      return;
    } else {
      await onNotFirstTime.call();
    }
  }

  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  void _listenToNetworkChanges() => _connectivitySubscription =
          _connectivity.onConnectivityChanged.listen((networkStatus) {
        _checkIsFirstTime(
          _isFirstFireToInternetInterceptor,
          onNotFirstTime: () => _checkAndMake(
            connectivityResult: networkStatus,
            onConnected: () async {
              if (_asyncCallState.currentState.isNetworkError) {
                _asyncCallState.setLastStatusAsCurrent(
                  ifLastIsLoading: () async {
                    if (_currentPage == 1) {
                      await _fetchDataFirstTime();
                    } else {
                      if (widget.isReverse) {
                        widget.controller.moveToMaxTop();
                      } else {
                        widget.controller.moveToMaxBottom();
                      }
                      _onScroll();
                    }
                  },
                );
              }
              await widget.onConnectivityChanged?.call(true);
            },
            onDisconnected: () async {
              await widget.onConnectivityChanged?.call(false);
            },
          ),
        );
      });

  Future<void> _fetchDataFirstTime() => _fetchPage(refresh: true);

  void _scrollDownWhileGetDataFirstTimeWhenReverse() {
    if (_itemsIsNotEmpty && _scrollController.hasClients) {
      _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
    }
  }

  bool get _hasCacheConfig =>
      widget.cacheKey._isNotNull &&
      widget.cacheToJson._isNotNull &&
      widget.cacheFromJson._isNotNull &&
      widget.onSaveCache._isNotNull &&
      widget.onReadCache._isNotNull;

  void _saveCacheIfNeeded() {
    if (_hasCacheConfig && _itemsIsNotEmpty) {
      final jsonList = _itemsList.map(widget.cacheToJson!).toList();
      widget.onSaveCache!(widget.cacheKey!, jsonList);
    }
  }

  bool _tryRestoreFromCache() {
    if (!_hasCacheConfig) {
      return false;
    }
    final cached = widget.onReadCache!(widget.cacheKey!);
    if (cached._isNull || cached!.isEmpty) {
      return false;
    }
    final items = cached.map(widget.cacheFromJson!).toList();
    widget.controller._updateItems(newItems: items);
    _asyncCallState.updateAllStatues(PagifyAsyncCallStatus.success);
    return true;
  }

  Widget _listRanking() {
    if (widget._rankingType.isGridView) {
      return _gridView();
    } else if (widget._rankingType.isListView) {
      return _listView();
    } else if (widget._rankingType.isPageView) {
      return _pageView();
    }

    return _listView();
  }

  bool get _hasMoreData => _currentPage <= _totalPages;
  bool get _shouldShowLoading =>
      _hasMoreData && _asyncCallState.currentState.isLoading;
  bool get _shouldShowNoData => widget.showNoDataAlert && !_hasMoreData;
  final Widget _noMoreDataText = const _PagifyText(
    'No more data',
    textAlign: TextAlign.center,
    color: Colors.grey,
  );

  Widget _buildExtraItemSuchNoMoreDataOrLoading({Widget? defaultWidget}) {
    if (_shouldShowNoData) {
      return _noMoreDataText;
    } else if (_shouldShowLoading) {
      return _loadingWidget;
    } else {
      return defaultWidget ?? const SizedBox.shrink();
    }
  }

  Widget _buildItemBuilder({required int index, required List<Model> value}) =>
      index < value.length
          ? widget.itemBuilder(context, value, index, value[index])
          : _buildExtraItemSuchNoMoreDataOrLoading();

  Widget _buildItemBuilderWhenReverse({
    required int index,
    required List<Model> value,
  }) {
    if (index._isEqualZero && (_shouldShowLoading || _shouldShowNoData)) {
      return _buildExtraItemSuchNoMoreDataOrLoading();
    }

    int dataIndex =
        (_shouldShowLoading || _shouldShowNoData) ? index - 1 : index;
    return widget.itemBuilder(context, value, dataIndex, value[dataIndex]);
  }

  int _buildItemCount(List<Model> value) {
    if ((_shouldShowNoData) || (_shouldShowLoading)) {
      return value.length + 1;
    } else {
      return value.length;
    }
  }

  Widget _listView() => PrimaryScrollController.none(
          child: Align(
        alignment:
            widget.isReverse ? Alignment.bottomCenter : Alignment.topCenter,
        child: ListView.builder(
          padding: widget.padding,
          physics: widget.physics,
          itemExtent: widget.itemExtent,
          cacheExtent: widget.cacheExtent,
          scrollDirection: widget.scrollDirection ?? Axis.vertical,
          shrinkWrap: widget.shrinkWrap ?? false,
          controller: _scrollController,
          itemCount: _buildItemCount(_itemsList),
          itemBuilder: (context, index) => widget.isReverse
              ? _buildItemBuilderWhenReverse(index: index, value: _itemsList)
              : _buildItemBuilder(index: index, value: _itemsList),
        ),
      ));

  Widget _gridView() => PrimaryScrollController.none(
          child: SingleChildScrollView(
        controller: _scrollController,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: widget.isReverse
              ? MainAxisAlignment.end
              : MainAxisAlignment.start,
          children: [
            if (widget.isReverse) _buildExtraItemSuchNoMoreDataOrLoading(),
            GridView.count(
              padding: widget.padding,
              cacheExtent: widget.cacheExtent,
              shrinkWrap: widget.shrinkWrap!,
              crossAxisCount: widget.crossAxisCount ?? 2,
              mainAxisSpacing: widget.mainAxisSpacing ?? 0.0,
              crossAxisSpacing: widget.crossAxisSpacing ?? 0.0,
              childAspectRatio: widget.childAspectRatio ?? 1,
              scrollDirection: widget.scrollDirection ?? Axis.vertical,
              physics: widget.physics ?? const NeverScrollableScrollPhysics(),
              children: List.generate(
                _itemsList.length,
                (index) => widget.itemBuilder(
                  context,
                  _itemsList,
                  index,
                  _itemsList[index],
                ),
              ),
            ),
            if (!widget.isReverse) _buildExtraItemSuchNoMoreDataOrLoading(),
          ],
        ),
      ));

  Widget _pageView() => Align(
        alignment:
            widget.isReverse ? Alignment.bottomCenter : Alignment.topCenter,
        child: PageView.builder(
          allowImplicitScrolling: widget.allowImplicitScrolling ?? false,
          pageSnapping: widget.pageSnapping ?? true,
          physics: widget.physics,
          onPageChanged: widget.onPageChanged,
          scrollDirection: widget.scrollDirection ?? Axis.vertical,
          controller: widget.pageController,
          itemCount: _buildItemCount(_itemsList),
          itemBuilder: (context, index) => widget.isReverse
              ? _buildItemBuilderWhenReverse(index: index, value: _itemsList)
              : _buildItemBuilder(index: index, value: _itemsList),
        ),
      );

  List<Model> get _itemsList => List.from(widget.controller._items.value);
  bool get _itemsIsNotEmpty => _itemsList.isNotEmpty;
  bool get _itemsIsEmpty => _itemsList.isEmpty;

  Widget get _buildLoadingView =>
      _itemsIsEmpty ? _loadingWidget : _listRanking();

  Widget get _loadingWidget => widget.loadingBuilder._isNull
      ? const Center(
          child: SizedBox.square(
            dimension: 30,
            child: CircularProgressIndicator.adaptive(),
          ),
        )
      : widget.loadingBuilder!;

  Widget get _buildErrorWidget => _itemsIsNotEmpty
      ? _showListOrErrorBuilderBasedUserNeeds
      : _buildErrorViewBasedErrorBuilder;

  Widget get _showListOrErrorBuilderBasedUserNeeds =>
      widget.ignoreErrorBuilderWhenErrorOccursAndListIsNotEmpty
          ? _listRanking()
          : _buildErrorViewBasedErrorBuilder;

  Widget get _buildErrorViewBasedErrorBuilder => widget.errorBuilder._isNull
      ? _buildDefaultErrorView
      : widget.errorBuilder!.call(_pagifyException);

  Widget get _buildDefaultErrorView =>
      _asyncCallState.currentState.isNetworkError
          ? Column(
              children: [
                const Icon(Icons.wifi_off_sharp, color: Colors.blue, size: 30),
                const SizedBox(height: 10),
                Text(
                  _getNoInternetText,
                  style: const TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            )
          : Column(
              spacing: 10,
              children: [
                const Icon(Icons.error, color: Colors.red, size: 30),
                Text(
                  _failure.msg,
                  style: const TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            );

  Widget get _buildSuccessWidget =>
      _itemsIsNotEmpty ? _listRanking() : _buildEmptyListView;

  Widget get _buildEmptyListView => widget.emptyListView._isNotNull
      ? widget.emptyListView!
      : Column(
          children: [
            const Icon(Icons.do_not_disturb_alt, color: Colors.red, size: 30),
            const SizedBox(height: 10),
            Text('There is no data right now!'),
          ],
        );

  Widget _listWithHeader(AsyncSnapshot<PagifyAsyncCallStatus> snapshot) {
    final status = _asyncCallState.currentState;
    final failed = status.isError || status.isNetworkError;
    final showRows = _itemsIsNotEmpty &&
        (!failed || widget.ignoreErrorBuilderWhenErrorOccursAndListIsNotEmpty);
    final Widget body;
    if (showRows) {
      body = SliverList.builder(
        itemCount: _buildItemCount(_itemsList),
        itemBuilder: (context, index) =>
            _buildItemBuilder(index: index, value: _itemsList),
      );
    } else {
      final content = failed
          ? _buildErrorViewBasedErrorBuilder
          : status.isLoading ||
                  snapshot.connectionState == ConnectionState.waiting
              ? _loadingWidget
              : _buildEmptyListView;
      // Avoid intrinsic-height queries: state content can contain LayoutBuilder
      // or a shrink-wrapped retained list. A minimum viewport height still
      // leaves room for refresh gestures when the state is short.
      body = SliverLayoutBuilder(
        builder: (context, constraints) => SliverToBoxAdapter(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: widget.shrinkWrap == true
                  ? 0
                  : math.max(
                      0,
                      constraints.viewportMainAxisExtent -
                          constraints.precedingScrollExtent,
                    ),
            ),
            child: content,
          ),
        ),
      );
    }
    return PrimaryScrollController.none(
        child: CustomScrollView(
      controller: _scrollController,
      physics: widget.physics,
      cacheExtent: widget.cacheExtent,
      shrinkWrap: widget.shrinkWrap ?? false,
      scrollDirection: widget.scrollDirection ?? Axis.vertical,
      slivers: [
        SliverPadding(
          padding: widget.padding,
          sliver: SliverMainAxisGroup(
            slivers: [
              // This element stays in one position across every read state.
              SliverToBoxAdapter(child: widget.header),
              body,
            ],
          ),
        ),
      ],
    ));
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<PagifyAsyncCallStatus>(
      stream: _asyncCallState.listenStatusChanges,
      builder: (context, snapshot) => widget.header != null
          ? _listWithHeader(snapshot)
          : SnapshotHandler(
              snapshot: snapshot,
              loadingWidget: _loadingWidget,
              activeStateCallBack: (snapshot) => snapshot.hasData
                  ? snapshot.data!.isError || snapshot.data!.isNetworkError
                      ? _buildErrorWidget
                      : _asyncCallState.currentState.isLoading
                          ? _buildLoadingView
                          : _buildSuccessWidget
                  : const _PagifyText('the stream throws an exception'),
            ),
    );
  }
}

/// A widget that wraps a [StreamBuilder] to handle [PagifyAsyncCallStatus]
/// and render the appropriate UI state (loading, error, or success).
class SnapshotHandler extends StatelessWidget {
  /// Snapshot from the [StreamBuilder] containing pagination state.
  final AsyncSnapshot<PagifyAsyncCallStatus> snapshot;

  /// Widget to display while loading.
  final Widget loadingWidget;

  /// Callback to build the active UI state when the stream has data.
  final Widget Function(AsyncSnapshot<PagifyAsyncCallStatus> snapshot)
      activeStateCallBack;

  /// Creates a snapshot handler for managing async call UI states.
  const SnapshotHandler({
    super.key,
    required this.snapshot,
    required this.loadingWidget,
    required this.activeStateCallBack,
  });

  Widget get _checkStreamStatesAndBuildView {
    switch (snapshot.connectionState) {
      case ConnectionState.waiting:
        return loadingWidget;

      case ConnectionState.none:
        return const _PagifyText('no stream connection!');

      default:
        return activeStateCallBack.call(snapshot);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _checkStreamStatesAndBuildView;
  }
}
