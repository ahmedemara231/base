import 'package:flutter/widgets.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

/// Shared press physics for glass controls, independent of rendering quality.
abstract final class AppGlassInteraction {
  static const defaults = GlassInteractionSettings(
    // Leave interactionScale unset for the package's size-aware press spring.
    stretch: .2,
    anchorStretch: true,
    anchorStretchSettings: AnchorStretchSettings(
      intensity: .2,
      squashFactor: .12,
      translationDamping: .08,
      bounciness: .15,
    ),
  );

  static const _still = GlassInteractionSettings(
    interactionScale: 1,
    stretch: 0,
    anchorStretch: true,
    anchorStretchSettings: AnchorStretchSettings(
      intensity: 0,
      squashFactor: 0,
      translationDamping: 0,
      bounciness: 0,
    ),
  );

  static bool reduceMotion(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context) ||
      MediaQuery.accessibleNavigationOf(context) ||
      GlassAccessibilityData.of(context).reduceMotion;

  static GlassInteractionSettings resolve(
    BuildContext context, {
    bool enabled = true,
  }) {
    if (!enabled || reduceMotion(context)) return _still;
    final GlassInteractionSettings theme = GlassThemeData.of(
      context,
    ).interaction;
    return defaults.copyWith(
      interactionScale: theme.interactionScale,
      stretch: theme.stretch,
      resistance: theme.resistance,
      anchorStretch: theme.anchorStretch,
      anchorStretchSettings: theme.anchorStretchSettings,
    );
  }
}
