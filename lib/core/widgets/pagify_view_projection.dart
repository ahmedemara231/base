part of 'app_pagify.dart';

extension _PagifyViewProjection<T> on _AppPagifyState<T> {
  Widget _buildRetainedItems({required bool isLoading}) =>
      _PagifyRetainedItems<T>(owner: this, isLoading: isLoading);

  Widget _buildErrorView(PagifyException error) {
    if (_canRetainItems) return _buildRetainedItems(isLoading: false);
    return _buildStateView(
      widget.errorBuilder?.call(error) ??
          ExceptionView(
            msg: error.msg,
            onRefresh: widget.pagifyController.refresh,
          ),
    );
  }

  Widget _buildStateView(Widget child) =>
      _PagifyReadState<T>(owner: this, child: child);

  Widget _padContent(Widget child) => widget.contentPadding == EdgeInsets.zero
      ? child
      : Padding(padding: widget.contentPadding, child: child);

  Widget _loadingView(BoxConstraints constraints) => Builder(
    builder: (context) {
      if (widget.pagifyController.items.isNotEmpty) {
        if (widget.loadMoreSkeletonItemBuilder case final buildItem?) {
          return _loadingMoreSkeletons(context, constraints, buildItem);
        }
        return widget.loadingMoreBuilder ??
            widget.loadingBuilder ??
            Padding(
              padding: const EdgeInsets.all(16),
              child: CustomLoading.showLoadingView(size: 24),
            );
      }
      if (_canRetainItems && widget.showRetainedItemsWhileLoading) {
        return _buildRetainedItems(isLoading: true);
      }
      return _buildStateView(
        widget.initialLoadingBuilder?.call(context, constraints) ??
            widget.loadingBuilder ??
            CustomLoading.showLoadingView(size: 32),
      );
    },
  );

  Widget _loadingMoreSkeletons(
    BuildContext context,
    BoxConstraints constraints,
    WidgetBuilder buildItem,
  ) {
    const int itemCount = 6;
    final bool fixedGrid = widget.rankingType == Ranking.gridView;
    final bool grid = widget.rankingType != Ranking.listView;
    final int columns = fixedGrid
        ? widget.crossAxisCount
        : _columnCount(context, constraints);
    final double gap = grid ? widget.gridSpacing : 0;
    final Widget rows = ExcludeSemantics(
      child: ExcludeFocus(
        child: IgnorePointer(
          child: Column(
            spacing: gap,
            children: [
              for (int start = 0; start < itemCount; start += columns)
                Row(
                  spacing: gap,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (int column = 0; column < columns; column++)
                      Expanded(
                        child: start + column >= itemCount
                            ? const SizedBox.shrink()
                            : fixedGrid
                            ? AspectRatio(
                                aspectRatio: widget.childAspectRatio,
                                child: buildItem(context),
                              )
                            : buildItem(context),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
    return _padContent(rows);
  }

  Widget get _emptyView => _buildStateView(
    widget.emptyListView ??
        Center(child: Column(children: [AppText(LocaleKeys.notFound)])),
  );

  Widget _buildListItem(
    BuildContext context,
    List<T> data,
    int index,
    T item,
    int columns, {
    bool includeHeader = true,
    bool includeFilterFooter = true,
  }) => _PagifyCollectionRow<T>(
    owner: this,
    data: data,
    index: index,
    columns: columns,
    includeHeader: includeHeader,
    includeFilterFooter: includeFilterFooter,
  );

  int _columnCount(BuildContext context, BoxConstraints constraints) {
    final double scale = (MediaQuery.textScalerOf(context).scale(14) / 14)
        .clamp(1, 2);
    return widget.rankingType == Ranking.adaptiveGrid &&
            constraints.hasBoundedWidth
        ? ((constraints.maxWidth -
                      widget.contentPadding
                          .resolve(Directionality.of(context))
                          .horizontal +
                      widget.gridSpacing) /
                  (widget.minimumItemWidth * scale + widget.gridSpacing))
              .floor()
              .clamp(1, widget.maximumColumns)
        : 1;
  }

  Widget _buildCollection(BuildContext context, BoxConstraints constraints) =>
      _PagifyCollection<T>(owner: this, constraints: constraints);
}
