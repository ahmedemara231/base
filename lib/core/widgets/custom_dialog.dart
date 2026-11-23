import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'buttons/app_control_theme.dart';

import '../../config/res/config_imports.dart';

Future showCustomDialog(
  BuildContext context, {
  required Widget child,
  BorderRadiusGeometry? borderRadius,
  EdgeInsetsGeometry? padding,
  EdgeInsetsGeometry? margin,
  bool barrierDismissible = true,
  Color? color,
}) async {
  showGeneralDialog(
    context: context,
    barrierLabel: ConstantManager.emptyText,
    barrierDismissible: barrierDismissible,
    barrierColor: Colors.black.withValues(alpha: 0.5),
    transitionDuration:
        MediaQuery.disableAnimationsOf(context) ||
            MediaQuery.accessibleNavigationOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 250),
    pageBuilder: (_, __, ___) {
      return Center(
        child: Material(
          color: Colors.transparent,
          child: _DialogSurface(
            color: color,
            borderRadius: borderRadius ?? BorderRadius.circular(AppSize.sH25),
            margin: margin ?? EdgeInsets.symmetric(horizontal: AppPadding.pH20),
            padding: padding ?? EdgeInsets.all(AppPadding.pH20),
            child: child,
          ),
        ),
      );
    },
    transitionBuilder: (_, anim, __, child) {
      return ScaleTransition(
        scale: Tween<double>(
          begin: .96,
          end: 1,
        ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
        child: FadeTransition(opacity: anim, child: child),
      );
    },
  );
}

class _DialogSurface extends StatelessWidget {
  const _DialogSurface({
    required this.child,
    required this.borderRadius,
    required this.margin,
    required this.padding,
    this.color,
  });
  final Widget child;
  final BorderRadiusGeometry borderRadius;
  final EdgeInsetsGeometry margin;
  final EdgeInsetsGeometry padding;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final glass =
        theme.extension<AppControlTheme>()?.useGlass == true &&
        color == null &&
        !GlassAccessibilityData.of(context).reduceTransparency &&
        !MediaQuery.highContrastOf(context);
    if (!glass) {
      return Container(
        width: double.infinity,
        margin: margin,
        padding: padding,
        decoration: BoxDecoration(
          color: color ?? context.appColor(AppColors.white, surface: true),
          borderRadius: borderRadius,
        ),
        child: child,
      );
    }
    final radius = borderRadius.resolve(Directionality.of(context));
    final settings =
        (GlassThemeData.of(
                  context,
                ).settingsFor(context)?.applyTo(const LiquidGlassSettings()) ??
                const LiquidGlassSettings())
            .copyWith(
              glassColor: theme.colorScheme.surface.withValues(alpha: .94),
              chromaticAberration: 0,
            );
    return Padding(
      padding: margin,
      child: ClipRRect(
        borderRadius: radius,
        child: GlassContainer(
          quality: GlassQuality.standard,
          useOwnLayer: true,
          shape: LiquidRoundedRectangle(borderRadius: radius.topLeft.x),
          settings: settings,
          child: Container(
            width: double.infinity,
            padding: padding,
            child: child,
          ),
        ),
      ),
    );
  }
}
