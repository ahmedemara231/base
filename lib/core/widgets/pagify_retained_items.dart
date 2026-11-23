part of 'app_pagify.dart';

class _PagifyRetainedItems<T> extends StatelessWidget {
  const _PagifyRetainedItems({required this.owner, required this.isLoading});
  final _AppPagifyState<T> owner;
  final bool isLoading;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final int columns = owner._columnCount(context, constraints);
      return ListView.builder(
        padding: owner._usesStableHeader
            ? EdgeInsets.zero
            : owner.widget.scrollPadding == EdgeInsets.zero
            ? null
            : owner.widget.scrollPadding,
        reverse: owner.widget.isReverse,
        physics: owner._usesStableHeader
            ? const NeverScrollableScrollPhysics()
            : AlwaysScrollableScrollPhysics(parent: owner.widget.physics),
        shrinkWrap: owner._usesStableHeader || owner.widget.shrinkWrap,
        itemCount: (owner._lastSuccessfulItems.length / columns).ceil() + 1,
        itemBuilder: (context, row) {
          if (row == 0) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!owner._usesStableHeader && owner.widget.header != null)
                  owner.widget.header!,
                if (isLoading)
                  owner.widget.retainedItemsNotice?.call(
                        true,
                        () =>
                            unawaited(owner.widget.pagifyController.refresh()),
                      ) ??
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Semantics(
                          liveRegion: true,
                          child: AppText(LocaleKeys.professionalSavedData),
                        ),
                      ),
                if (owner._lastSuccessfulItems.isEmpty)
                  owner.widget.emptyListView ??
                      Center(child: AppText(LocaleKeys.notFound)),
              ],
            );
          }
          final int index = (row - 1) * columns;
          return owner._buildListItem(
            context,
            owner._lastSuccessfulItems,
            index,
            owner._lastSuccessfulItems[index],
            columns,
            includeHeader: false,
            includeFilterFooter: false,
          );
        },
      );
    },
  );
}
