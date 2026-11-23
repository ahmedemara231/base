import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

part 'shimmer_scope.dart';
part 'shimmer_mask.dart';

/// Paints passive shapes using the nearest viewport's single downward sweep.
/// Keep card surfaces outside this widget so only the content catches the light.
class CustomShimmer extends StatelessWidget {
  const CustomShimmer({
    required this.child,
    this.baseColor,
    this.highlightColor,
    this.duration = const Duration(milliseconds: 2000),
    super.key,
  });

  final Widget child;
  final Color? baseColor;
  final Color? highlightColor;

  /// Includes a quiet final tenth after the band has left the viewport.
  /// An enclosing [ShimmerScope] owns timing when multiple shapes share it.
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final scope = _ShimmerInherited.maybeOf(context);
    if (scope == null) {
      return ShimmerScope(
        duration: duration,
        child: CustomShimmer(
          baseColor: baseColor,
          highlightColor: highlightColor,
          duration: duration,
          child: child,
        ),
      );
    }
    final colors = Theme.of(context).colorScheme;
    final dark = colors.brightness == Brightness.dark;
    return IgnorePointer(
      child: ExcludeFocus(
        child: ExcludeSemantics(
          child: _ShimmerMask(
            scope: scope,
            enabled: TickerMode.valuesOf(context).enabled,
            base:
                baseColor ??
                Color.lerp(colors.surface, colors.onSurface, dark ? .10 : .06)!,
            highlight:
                highlightColor ??
                Color.lerp(colors.surface, colors.onSurface, dark ? .18 : .02)!,
            child: child,
          ),
        ),
      ),
    );
  }
}
