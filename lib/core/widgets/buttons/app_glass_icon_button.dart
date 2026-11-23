import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import '../../../config/res/config_imports.dart';
import 'app_glass_interaction.dart';

/// A shared glass action with native focus, disabled and accessibility behavior.
class AppGlassIconButton extends StatelessWidget {
  const AppGlassIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.color,
    this.disabledColor,
    this.backgroundColor,
    this.borderColor,
    this.roundedSquare = false,
    this.focusNode,
    this.autofocus = false,
    this.semanticValue,
    this.isSelected,
    this.size,
  });

  final Widget icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final Color? color;
  final Color? disabledColor;
  final Color? backgroundColor;
  final Color? borderColor;
  final bool roundedSquare;
  final FocusNode? focusNode;
  final bool autofocus;
  final String? semanticValue;
  final bool? isSelected;
  final double? size;

  @override
  Widget build(BuildContext context) {
    final Color foreground = color ?? context.appColor(AppColors.sokoonNavy);
    final GlassInteractionSettings interaction = AppGlassInteraction.resolve(
      context,
      enabled: onPressed != null,
    );
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final defaults = LiquidGlassSettings(
      glassColor: Theme.of(
        context,
      ).colorScheme.surface.withValues(alpha: dark ? .32 : .18),
      blur: dark ? 10 : 8,
      thickness: 28,
      chromaticAberration: .01,
      lightIntensity: dark ? .45 : .55,
      edgeAbsorption: .04,
      rimShade: .55,
      rimLight: .7,
    );
    final settings =
        (GlassThemeData.of(context).settingsFor(context)?.applyTo(defaults) ??
                defaults)
            .copyWith(glassColor: backgroundColor);
    Widget button = DecoratedBox(
      decoration: BoxDecoration(
        shape: roundedSquare ? BoxShape.rectangle : BoxShape.circle,
        borderRadius: roundedSquare ? BorderRadius.circular(12.r) : null,
        border: borderColor == null ? null : Border.all(color: borderColor!),
      ),
      position: DecorationPosition.foreground,
      child: GlassTheme(
        // GlassIconButton forwards scale but reads stretch from its theme.
        data: GlassThemeData.of(context).copyWith(interaction: interaction),
        child: GlassIconButton(
          icon: IconTheme(
            data: IconThemeData(
              color: onPressed == null
                  ? disabledColor ?? foreground.withValues(alpha: .4)
                  : foreground,
              size: 24.r,
            ),
            child: icon,
          ),
          onPressed: onPressed,
          semanticLabel: tooltip,
          size: size ?? 48.r,
          shape: roundedSquare
              ? GlassIconButtonShape.roundedSquare
              : GlassIconButtonShape.circle,
          borderRadius: 12.r,
          // Stationary app bars can request premium; other controls stay standard.
          quality:
              GlassIsolationScope.defaultQualityOf(context) ??
              GlassQuality.standard,
          settings: settings,
          useOwnLayer: true,
          interactionScale: interaction.interactionScale ?? 1.12,
          anchorStretch: interaction.anchorStretch!,
          anchorStretchSettings: interaction.anchorStretchSettings,
          persistPressOnDrag: false,
          glowColor:
              onPressed == null || AppGlassInteraction.reduceMotion(context)
              ? Colors.transparent
              : null,
          glowRadius: 1.6,
          focusNode: focusNode,
          autofocus: autofocus,
        ),
      ),
    );
    if (tooltip != null) {
      button = Tooltip(
        message: tooltip!,
        excludeFromSemantics: true,
        child: button,
      );
    }
    return MergeSemantics(
      child: Semantics(
        value: semanticValue,
        selected: isSelected,
        child: button,
      ),
    );
  }
}
