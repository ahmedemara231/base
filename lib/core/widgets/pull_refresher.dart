import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show precisionErrorTolerance;

import '../../config/res/config_imports.dart';
import 'pull_refresher_theme.dart';

class PullRefresherWidget extends StatefulWidget {
  final Widget child;
  final Future<void> Function() onRefresh;

  const PullRefresherWidget({
    super.key,
    required this.child,
    required this.onRefresh,
  });

  @override
  State<PullRefresherWidget> createState() => _PullRefresherWidgetState();
}

class _PullRefresherWidgetState extends State<PullRefresherWidget> {
  final ValueNotifier<RefreshIndicatorStatus?> _status = ValueNotifier(null);
  RefreshIndicatorStatus? _gestureStatus;

  void _onStatusChange(RefreshIndicatorStatus? status) {
    if (!mounted) return;
    _gestureStatus = status;
    // Flutter enters drag before it knows which direction the user will pull.
    _status.value = status == RefreshIndicatorStatus.drag ? null : status;
  }

  bool _onScrollNotification(ScrollNotification notification) {
    if (notification.depth != 0 ||
        _gestureStatus != RefreshIndicatorStatus.drag) {
      return false;
    }
    final metrics = notification.metrics;
    final bool reversed = metrics.axisDirection == AxisDirection.up;
    if (notification is OverscrollNotification) {
      final bool pulling = reversed
          ? notification.overscroll > 0
          : notification.overscroll < 0;
      _status.value = pulling ? RefreshIndicatorStatus.drag : null;
    } else if (notification is ScrollUpdateNotification) {
      final bool pulling = reversed
          ? metrics.pixels > metrics.maxScrollExtent
          : metrics.pixels < metrics.minScrollExtent;
      _status.value = pulling ? RefreshIndicatorStatus.drag : null;
    }
    return false;
  }

  Future<void> _refresh() async {
    // Some Flutter versions do not notify the transition from snap to refresh.
    _onStatusChange(RefreshIndicatorStatus.refresh);
    try {
      await widget.onRefresh();
    } finally {
      _onStatusChange(RefreshIndicatorStatus.done);
    }
  }

  @override
  void dispose() {
    _status.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (context.findAncestorWidgetOfExactType<PullRefresherWidget>() != null) {
      return widget.child;
    }
    final theme = Theme.of(context).extension<PullRefresherTheme>();
    final scrollContent = ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(
        physics: AlwaysScrollableScrollPhysics(
          parent: ScrollConfiguration.of(context).getScrollPhysics(context),
        ),
      ),
      child: widget.child,
    );
    final content = Builder(
      builder: (notificationContext) => NotificationListener<ScrollNotification>(
        onNotification: (event) {
          if (event is! ScrollStartNotification || event.depth != 0) {
            return false;
          }
          final metrics = event.metrics;
          final edge = metrics.axisDirection == AxisDirection.up
              ? metrics.maxScrollExtent
              : metrics.minScrollExtent;
          // Anchored chat lists can stop a few floating-point bits from their
          // negative leading extent. RefreshIndicator requires exact equality.
          // Normalize only that start notification; retain the real position
          // and never turn a gesture away from the edge into a refresh.
          if (metrics.axis == Axis.horizontal ||
              !edge.isFinite ||
              !metrics.pixels.isFinite ||
              metrics.pixels == edge ||
              (metrics.pixels - edge).abs() > precisionErrorTolerance) {
            return false;
          }
          ScrollStartNotification(
            metrics: metrics.copyWith(pixels: edge),
            context: event.context,
            dragDetails: event.dragDetails,
          ).dispatch(notificationContext);
          return true;
        },
        child: scrollContent,
      ),
    );
    if (theme != null) {
      return Stack(
        clipBehavior: Clip.none,
        children: [
          RefreshIndicator.noSpinner(
            onRefresh: _refresh,
            onStatusChange: _onStatusChange,
            child: NotificationListener<ScrollNotification>(
              onNotification: _onScrollNotification,
              child: content,
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: IgnorePointer(
              child: ValueListenableBuilder<RefreshIndicatorStatus?>(
                valueListenable: _status,
                builder: (context, status, _) =>
                    theme.indicatorBuilder(context, status),
              ),
            ),
          ),
        ],
      );
    }
    return RefreshIndicator(
      onRefresh: widget.onRefresh,
      color: context.appColor(AppColors.primary),
      backgroundColor: Colors.white,
      child: content,
    );
  }
}
