part of 'app_dropinity.dart';

class _AppDropinityState<FullResponse, Model>
    extends State<AppDropinity<FullResponse, Model>> {
  late final DropinityController dropinityController;
  PagifyController<Model>? _pagifyController;
  TextEditingController? _searchController;
  Timer? _searchDebounce;
  final _feedback = ValueNotifier<(bool, String?)>((false, null));

  String? _cacheKey;
  List<Model> _lastItems = [];
  bool _hasData = false;
  int _revision = 0;
  Completer<void>? _readCompletion;
  PagifyException? _requestError;

  Future<FullResponse> _loadRead(BuildContext context, int page) async {
    final revision = _revision;
    final key = widget.cacheKey;
    final query = _searchController?.text.trim() ?? '';
    bool active() =>
        mounted &&
        revision == _revision &&
        key == widget.cacheKey &&
        query == (_searchController?.text.trim() ?? '');
    try {
      final response = await (widget.asyncSearchCall == null
          ? widget.asyncCall!(context, page)
          : widget.asyncSearchCall!(context, page, query));
      if (!active()) throw PagifyCancelledException();
      // Validate before clearing the retained rows; an empty list is valid.
      (response as List<Model>).length;
      _pagifyController!.clear();
      return response;
    } catch (error) {
      if (!active() ||
          error is PagifyCancelledException ||
          error is RequestCancelledException) {
        if (active()) {
          _feedback.value = (false, null);
          _completeRead();
        }
        throw PagifyCancelledException();
      }
      final Failure failure = error is ServerException
          ? Failure.fromException(error)
          : error is Failure
          ? error
          : Failure(LocaleKeys.exceptionError);
      _requestError = error is PagifyException
          ? error
          : PagifyApiRequestException(
              failure.message,
              pagifyFailure: RequestFailureData(
                statusCode: failure.statusCode,
                statusMsg: failure.message,
              ),
            );
      if (failure.revokesCachedContent) {
        _lastItems = [];
        _hasData = false;
        _pagifyController!.clear();
        if (widget.cacheKey != null) {
          try {
            ObjectBoxCacheService.remove(widget.cacheKey!);
          } catch (_) {}
        }
      }
      throw _requestError!;
    }
  }

  void _completeRead() {
    _readCompletion?.complete();
    _readCompletion = null;
  }

  Future<void> _retry() {
    if (_feedback.value.$1) {
      return _readCompletion?.future ?? Future<void>.value();
    }
    _readCompletion ??= Completer<void>();
    final future = _readCompletion!.future;
    if (dropinityController.isExpanded) {
      unawaited(_pagifyController!.refresh());
    } else {
      dropinityController.expand();
    }
    return future;
  }

  @override
  void initState() {
    dropinityController = widget.controller ?? DropinityController();
    if (widget.type == DropinityType.api) {
      _pagifyController = PagifyController<Model>();
    }
    if (widget.asyncSearchCall != null) {
      _searchController = TextEditingController()
        ..addListener(_onSearchChanged);
    }
    _cacheKey = widget.cacheKey;
    _restoreRead();

    super.initState();
  }

  void _onSearchChanged() {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) {
        return;
      }
      _revision++;
      _lastItems = [];
      _hasData = false;
      _pagifyController!.clear();
      unawaited(_pagifyController!.refresh());
    });
  }

  @override
  void dispose() {
    _revision++;
    _completeRead();
    _feedback.dispose();
    _searchDebounce?.cancel();
    _searchController?.dispose();
    _pagifyController?.dispose();
    if (widget.controller == null) dropinityController.dispose();
    super.dispose();
  }

  void _onCollapse() {
    _searchDebounce?.cancel();
    _revision++;
    _feedback.value = (false, null);
    _completeRead();
  }

  @override
  Widget build(BuildContext context) =>
      _DropinityContent<FullResponse, Model>(owner: this);
}
