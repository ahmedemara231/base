part of 'app_pagify.dart';

class _PagifyCollection<T> extends StatelessWidget {
  const _PagifyCollection({required this.owner, required this.constraints});
  final _AppPagifyState<T> owner;
  final BoxConstraints constraints;
  @override
  Widget build(BuildContext context) {
    owner._visibleItems = null;
    // Join a surrounding coordinated header only for the page's scrollable
    // collection. Embedded/non-scrolling lists and reverse timelines keep
    // their own positions.
    final nested = context.findAncestorStateOfType<NestedScrollViewState>();
    final primary = PrimaryScrollController.maybeOf(context);
    final scrollController =
        constraints.hasBoundedHeight &&
            !owner.widget.isReverse &&
            owner.widget.physics is! NeverScrollableScrollPhysics &&
            primary == nested?.innerController
        ? primary
        : null;
    final int columns = owner._columnCount(context, constraints);
    if (owner.widget.rankingType != Ranking.gridView) {
      return Pagify<(List<T>, PaginationData), T>.listView(
        key: owner.widget.key,
        scrollController: scrollController,
        header: owner._usesStableHeader ? owner.widget.header : null,
        padding: owner.widget.scrollPadding,
        isReverse: owner.widget.isReverse,
        physics: owner._usesStableHeader && owner.widget.enablePullRefresh
            ? AlwaysScrollableScrollPhysics(parent: owner.widget.physics)
            : owner.widget.physics,
        cacheExtent: owner.widget.cacheExtent,
        itemExtent: owner.widget.rankingType == Ranking.adaptiveGrid
            ? null
            : owner.widget.itemExtent,
        noConnectionText:
            owner.widget.noConnectionText ?? LocaleKeys.checkInternet,
        onLoading: owner._onLoading,
        onError: owner._onError,
        onSuccess: owner._onSuccess,
        listenToNetworkConnectivityChanges:
            owner.widget.onConnectivityChanged != null,
        onConnectivityChanged: owner.widget.onConnectivityChanged,
        onUpdateStatus: owner._onUpdateStatus,
        shrinkWrap: owner.widget.shrinkWrap,
        emptyListView: owner._emptyView,
        controller: owner.widget.pagifyController,
        asyncCall: owner._loadPage,
        isRequestActive: () => owner.mounted,
        loadingBuilder: owner._loadingView(constraints),
        mapper: (data) => PagifyData(data: data.$1, paginationData: data.$2),
        ignoreErrorBuilderWhenErrorOccursAndListIsNotEmpty: true,
        errorBuilder: owner._buildErrorView,
        errorMapper: owner._errorMapper,
        itemBuilder: (context, data, index, item) => owner._buildListItem(
          context,
          data,
          index,
          item,
          columns,
          includeHeader: !owner._usesStableHeader,
        ),
      );
    } else {
      return Pagify<(List<T>, PaginationData), T>.gridView(
        key: owner.widget.key,
        scrollController: scrollController,
        padding: owner.widget.contentPadding.add(owner.widget.scrollPadding),
        isReverse: owner.widget.isReverse,
        physics: owner.widget.physics,
        cacheExtent: owner.widget.cacheExtent,
        noConnectionText:
            owner.widget.noConnectionText ?? LocaleKeys.checkInternet,
        onLoading: owner._onLoading,
        onError: owner._onError,
        onSuccess: owner._onSuccess,
        listenToNetworkConnectivityChanges:
            owner.widget.onConnectivityChanged != null,
        onConnectivityChanged: owner.widget.onConnectivityChanged,
        onUpdateStatus: owner._onUpdateStatus,
        crossAxisCount: owner.widget.crossAxisCount,
        childAspectRatio: owner.widget.childAspectRatio,
        mainAxisSpacing: owner.widget.gridSpacing,
        crossAxisSpacing: owner.widget.gridSpacing,
        emptyListView: owner._emptyView,
        controller: owner.widget.pagifyController,
        asyncCall: owner._loadPage,
        isRequestActive: () => owner.mounted,
        loadingBuilder: owner._loadingView(constraints),
        mapper: (data) => PagifyData(data: data.$1, paginationData: data.$2),
        ignoreErrorBuilderWhenErrorOccursAndListIsNotEmpty: true,
        errorBuilder: owner._buildErrorView,
        errorMapper: owner._errorMapper,
        itemBuilder: owner.widget.itemBuilder,
      );
    }
  }
}
