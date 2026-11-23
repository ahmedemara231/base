import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import '../../../config/res/config_imports.dart';
import '../../extensions/context_extension.dart';
import 'app_control_theme.dart';
import '../app_typography_theme.dart';

class DefaultButton extends StatelessWidget {
  final String? title;
  final Function()? onTap;
  final Color? textColor;
  final Color? color;
  final Color? borderColor;
  final double borderWidth;
  final BorderRadius? borderRadius;
  final EdgeInsets? margin;
  final EdgeInsetsGeometry? padding;
  final double? width;
  final double? fontSize;
  final double? height;

  /// Allows content to grow vertically when [height] is not provided.
  final double? minHeight;
  final double? elevation;
  final bool? disabled;
  final FontWeight? fontWeight;
  final TextStyle? textStyle;
  final Widget? customChild;
  final bool isFitted;

  const DefaultButton({
    super.key,
    this.title,
    this.onTap,
    this.color,
    this.disabled,
    this.textColor,
    this.borderRadius,
    this.margin,
    this.padding,
    this.borderColor,
    this.borderWidth = 1,
    this.fontSize,
    this.width,
    this.height,
    this.minHeight,
    this.fontWeight,
    this.textStyle,
    this.elevation,
    this.customChild,
    this.isFitted = true,
  });

  Widget _defaultChild(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool themed =
        theme.extension<AppControlTheme>()?.useThemeColors == true;
    final TextStyle style = textStyle == null
        ? TextStyle(
            color: themed
                ? null
                : context.appColor(textColor ?? AppColors.buttonText),
            fontSize: fontSize ?? FontSize.s13,
            fontFamily: ConstantManager.fontFamily,
            fontWeight: fontWeight ?? FontWeightManager.medium,
          )
        : textStyle!.copyWith(
            color: themed
                ? null
                : context.appColor(
                    textColor ?? textStyle!.color ?? AppColors.buttonText,
                  ),
            fontSize: fontSize,
            fontWeight: fontWeight,
          );
    return Text(
      title ?? 'Click!',
      style: (theme.extension<AppTypographyTheme>()?.resolve(style) ?? style)
          .copyWith(color: themed ? _foreground(context) : style.color),
    );
  }

  Color _background(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color requested = color ?? AppColors.primary;
    if (theme.extension<AppControlTheme>()?.useThemeColors == true &&
        (requested == AppColors.primary ||
            requested == context.appColor(AppColors.primary, surface: true))) {
      return theme.colorScheme.primary;
    }
    return context.appColor(requested, surface: true);
  }

  Color? _foreground(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    if (disabled == true || onTap == null) {
      return theme.elevatedButtonTheme.style?.foregroundColor?.resolve({
        WidgetState.disabled,
      });
    }
    final Color background = _background(context);
    final Color? requestedInk = textColor ?? textStyle?.color;
    if (background == theme.colorScheme.primary &&
        (requestedInk == null || requestedInk == AppColors.white)) {
      return theme.colorScheme.onPrimary;
    }
    return requestedInk == null ? null : context.appColor(requestedInk);
  }

  @override
  Widget build(BuildContext context) {
    final AppControlTheme? controls = Theme.of(
      context,
    ).extension<AppControlTheme>();
    final bool grow = controls != null;
    final bool themed = controls?.useThemeColors == true;
    final bool glass =
        controls?.useGlass == true &&
        !GlassAccessibilityData.of(context).reduceTransparency &&
        !MediaQuery.highContrastOf(context);
    final radius =
        borderRadius ??
        BorderRadius.circular(controls?.radius ?? AppCircular.r5);
    return SizedBox(
      width: width ?? (grow ? double.infinity : context.width * .9),
      height: grow ? null : height ?? (minHeight == null ? AppSize.sH45 : null),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: grow
              ? (height ?? minHeight ?? controls.minimumHeight).clamp(
                  controls.minimumHeight,
                  double.infinity,
                )
              : minHeight ?? 0,
        ),
        child: ElevatedButton(
          onPressed: disabled == true ? null : onTap,
          style:
              ElevatedButton.styleFrom(
                splashFactory: InkRipple.splashFactory,
                surfaceTintColor: context.appColor(
                  color ?? AppColors.buttonColor,
                  surface: true,
                ),
                foregroundColor: themed
                    ? _foreground(context)
                    : context.appColor(textColor ?? AppColors.buttonText),
                backgroundColor: glass
                    ? Colors.transparent
                    : _background(context),
                padding: padding,
                shape: RoundedRectangleBorder(
                  borderRadius: radius,
                  side: borderColor != null
                      ? BorderSide(
                          color: context.appColor(
                            borderColor ?? Colors.grey[200]!,
                          ),
                          width: borderWidth,
                        )
                      : BorderSide.none,
                ),
                elevation: elevation ?? ConstantManager.zeroAsDouble,
              ).copyWith(
                backgroundBuilder: glass
                    ? (context, states, child) {
                        final disabled = states.contains(WidgetState.disabled);
                        final theme = Theme.of(context);
                        final base = disabled
                            ? theme.colorScheme.surfaceContainerHighest
                            : _background(context);
                        final settings =
                            (GlassThemeData.of(context)
                                        .settingsFor(context)
                                        ?.applyTo(
                                          const LiquidGlassSettings(),
                                        ) ??
                                    const LiquidGlassSettings())
                                .copyWith(
                                  // Keep the branded action's contrast over media.
                                  glassColor: base.withValues(
                                    alpha: disabled ? .9 : base.a * .94,
                                  ),
                                  chromaticAberration: 0,
                                );
                        return ClipRRect(
                          borderRadius: radius,
                          child: GlassContainer(
                            quality: GlassQuality.standard,
                            useOwnLayer: true,
                            settings: settings,
                            shape: LiquidRoundedRectangle(
                              borderRadius: radius.topLeft.x,
                            ),
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                borderRadius: radius,
                                border: Border.all(
                                  color: Colors.white.withValues(
                                    alpha: disabled ? .08 : .22,
                                  ),
                                ),
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Colors.white.withValues(alpha: .10),
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                              child: child,
                            ),
                          ),
                        );
                      }
                    : null,
              ),
          child: isFitted && !grow
              ? FittedBox(child: customChild ?? _defaultChild(context))
              : customChild ?? _defaultChild(context),
        ),
      ),
    );
  }
}
