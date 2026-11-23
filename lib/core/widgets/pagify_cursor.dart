part of 'app_pagify.dart';

/// The caller owns authorization and the custom viewport/scroll anchors.
/// Pagify owns rows, cursor, loading and retry state in both list modes.
class _CursorPagify<T> extends StatelessWidget {
  const _CursorPagify({
    super.key,
    required this.controller,
    required this.builder,
    required this.empty,
  });
  final CursorPagifyController<T> controller;
  final Widget Function(BuildContext, List<T>, CursorPaginationState) builder;
  final Widget empty;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: controller.pagination,
    builder: (context, page, _) {
      final items = controller.items;
      if (items.isEmpty && page.loading) {
        return const Center(child: CustomLoadingIndicator());
      }
      final error = page.error;
      final failure = error == null
          ? null
          : error is Failure
          ? error
          : Failure.fromException(
              error is ServerException
                  ? error
                  : ServerException(
                      LocaleKeys.exceptionError,
                      transport: TransportFailureKind.unknown,
                    ),
            );
      if (items.isEmpty && failure != null) {
        return ExceptionView(msg: failure.message, onRetry: controller.retry);
      }
      if (items.isEmpty) {
        return empty;
      }
      return Column(
        children: [
          if (failure != null)
            TextButton.icon(
              onPressed: controller.retry,
              icon: const Icon(Icons.refresh),
              label: AppText(failure.message),
            ),
          Expanded(child: builder(context, items, page)),
        ],
      );
    },
  );
}
