part of 'app_pagify.dart';

class _PagifyCollectionRow<T> extends StatelessWidget {
  const _PagifyCollectionRow({
    required this.owner,
    required this.data,
    required this.index,
    required this.columns,
    required this.includeHeader,
    required this.includeFilterFooter,
  });
  final _AppPagifyState<T> owner;
  final List<T> data;
  final int index;
  final int columns;
  final bool includeHeader;
  final bool includeFilterFooter;
  @override
  Widget build(BuildContext context) {
    final filter = owner.widget.filterItems;
    final List<T> visible = filter == null
        ? data
        : includeFilterFooter
        ? (owner._visibleItems ??= filter(List<T>.unmodifiable(data)))
        : filter(List<T>.unmodifiable(data));
    if (owner.widget.filterItems != null &&
        index > 0 &&
        index >= visible.length) {
      return const SizedBox.shrink();
    }
    late final Widget row;
    if (owner.widget.filterItems != null && visible.isEmpty) {
      row = owner.widget.emptyListView ?? AppText(LocaleKeys.notFound);
    } else if (owner.widget.rankingType == Ranking.adaptiveGrid) {
      if (index % columns != 0) return const SizedBox.shrink();
      row = Padding(
        padding: EdgeInsets.only(bottom: owner.widget.gridSpacing),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (int column = 0; column < columns; column++) ...[
              if (column > 0) SizedBox(width: owner.widget.gridSpacing),
              Expanded(
                child: index + column < visible.length
                    ? owner.widget.itemBuilder(
                        context,
                        visible,
                        index + column,
                        visible[index + column],
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ],
        ),
      );
    } else {
      row = owner.widget.itemBuilder(context, visible, index, visible[index]);
    }
    final Widget? header = owner.widget.header;
    final bool lastVisibleRow =
        visible.isEmpty || index + columns >= visible.length;
    final Widget? footer =
        owner.widget.filterItems != null &&
            includeFilterFooter &&
            lastVisibleRow
        ? Builder(
            builder: (footerContext) =>
                owner.widget.filteredFooterBuilder?.call(
                  footerContext,
                  owner.widget.pagifyController.hasMorePages,
                  owner.widget.pagifyController.isLoading,
                  owner._canRetainItems ? null : owner._requestError?.msg,
                  () => unawaited(owner.widget.pagifyController.loadMore()),
                ) ??
                const SizedBox.shrink(),
          )
        : null;
    final Widget rowContent = owner._padContent(
      footer == null
          ? row
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [row, footer],
            ),
    );
    final Widget content =
        index == 0 && visible.isNotEmpty && owner.widget.afterFirstRow != null
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [rowContent, owner.widget.afterFirstRow!],
          )
        : rowContent;
    if (!includeHeader ||
        index != 0 ||
        (header == null && !owner._showingSavedData)) {
      return content;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (header != null) header,
        if (owner._showingSavedData)
          Padding(
            padding: const EdgeInsets.all(8),
            child: Semantics(
              liveRegion: true,
              child: AppText(LocaleKeys.professionalSavedData),
            ),
          ),
        content,
      ],
    );
  }
}
