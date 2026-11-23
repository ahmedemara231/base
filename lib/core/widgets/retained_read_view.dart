import 'package:flutter/material.dart';
import 'read_error_notice.dart';

/// Keeps the content at the same tree position through loading and errors.
class RetainedReadView extends StatelessWidget {
  const RetainedReadView({
    super.key,
    required this.child,
    this.onRefresh,
    this.errorMessage,
    this.hasError = false,
    this.hasData = true,
    this.isRefreshing = false,
  });

  final Widget child;
  final Future<void> Function()? onRefresh;
  final String? errorMessage;
  final bool hasError;

  /// An empty successful collection is data too.
  final bool hasData;
  final bool isRefreshing;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final showError = hasError && !hasData;
      final notice = showError
          ? ReadErrorNotice(message: errorMessage, onRefresh: onRefresh)
          : const SizedBox.shrink();
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 2,
            child: isRefreshing ? const LinearProgressIndicator() : null,
          ),
          if (constraints.hasBoundedHeight)
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: constraints.maxHeight * .4,
              ),
              child: showError
                  ? SingleChildScrollView(child: notice)
                  : const SizedBox.shrink(),
            )
          else
            notice,
          if (constraints.hasBoundedHeight) Expanded(child: child) else child,
        ],
      );
    },
  );
}
