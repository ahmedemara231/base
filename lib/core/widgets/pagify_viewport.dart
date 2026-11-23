part of 'app_pagify.dart';

class _PagifyViewport<T> extends StatelessWidget {
  const _PagifyViewport({required this.owner});
  final _AppPagifyState<T> owner;

  @override
  Widget build(BuildContext context) {
    final Widget collection = NotificationListener<ScrollMetricsNotification>(
      onNotification: (notification) {
        if (notification.depth == 0) {
          owner._bindExternalPosition(notification.context);
        }
        return false;
      },
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification.depth == 0) {
            owner._bindExternalPosition(notification.context);
          }
          return false;
        },
        child: LayoutBuilder(
          builder: (context, constraints) =>
              owner._buildCollection(context, constraints),
        ),
      ),
    );
    return owner.widget.enablePullRefresh
        ? collection.withPullRefresher(
            onRefresh: owner.widget.pagifyController.refresh,
          )
        : collection;
  }
}
