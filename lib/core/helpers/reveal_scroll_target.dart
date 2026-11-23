import 'package:flutter/widgets.dart';

/// Reveals a target without starting competing animations on a coordinated
/// inner/outer scroll position. The inner position also moves the page header.
Future<void> revealScrollTarget(
  BuildContext context, {
  double alignment = 0,
  Duration duration = Duration.zero,
  Curve curve = Curves.ease,
}) {
  final scrollable = Scrollable.maybeOf(context);
  final nested = context.findAncestorStateOfType<NestedScrollViewState>();
  final target = context.findRenderObject();
  if (target != null &&
      scrollable != null &&
      nested != null &&
      nested.innerController.positions.contains(scrollable.position)) {
    return scrollable.position.ensureVisible(
      target,
      alignment: alignment,
      duration: duration,
      curve: curve,
    );
  }
  return Scrollable.ensureVisible(
    context,
    alignment: alignment,
    duration: duration,
    curve: curve,
  );
}
