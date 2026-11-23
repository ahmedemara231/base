import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'buttons/app_control_theme.dart';

import '../../config/res/config_imports.dart';
import '../extensions/padding_extension.dart';
import '../extensions/sized_box_helper.dart';
import '../navigation/navigator.dart';

/// Shared modal ownership, typed results and keyboard-safe layout. A builder
/// keeps providers and form controllers in the sheet's own widget lifecycle.
Future<T?> showDefaultBottomSheet<T>({
  BuildContext? context,
  Widget? child,
  WidgetBuilder? builder,
  bool? enableDrag,
  Color? backgroundColor,
  bool withPadding = true,
  bool? isDismissible,
  bool useRootNavigator = false,
  bool? isScrollControlled,
  bool useSafeArea = true,
  bool? showDragHandle,
  Color? barrierColor,
  ShapeBorder? shape,
  Clip? clipBehavior,
  double? elevation,
  BoxConstraints? constraints,
  AnimationStyle? sheetAnimationStyle,
}) {
  assert((child == null) != (builder == null));
  final owner = context ?? Go.context;
  final glass =
      Theme.of(owner).extension<AppControlTheme>()?.useGlass == true &&
      backgroundColor == null &&
      !GlassAccessibilityData.of(owner).reduceTransparency &&
      !MediaQuery.highContrastOf(owner);
  return showModalBottomSheet<T>(
    enableDrag: enableDrag ?? true,
    isDismissible: isDismissible ?? builder != null,
    useRootNavigator: useRootNavigator,
    isScrollControlled: isScrollControlled ?? builder == null,
    useSafeArea: useSafeArea,
    showDragHandle: showDragHandle,
    context: owner,
    backgroundColor:
        (glass ? Colors.transparent : backgroundColor) ??
        (builder == null
            ? owner.appColor(AppColors.white, surface: true)
            : null),
    barrierColor:
        barrierColor ??
        (builder == null ? Colors.black.withValues(alpha: 0.8) : null),
    shape: shape,
    clipBehavior: clipBehavior,
    elevation: elevation,
    constraints: constraints,
    sheetAnimationStyle:
        MediaQuery.disableAnimationsOf(owner) ||
            MediaQuery.accessibleNavigationOf(owner)
        ? AnimationStyle.noAnimation
        : sheetAnimationStyle,
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
      ),
      child: MediaQuery.removeViewInsets(
        context: sheetContext,
        removeBottom: true,
        child: Builder(
          builder: (contentContext) {
            final content = builder != null
                ? builder(contentContext)
                : DefaultSheetBody(
                    child: !withPadding
                        ? child!
                        : Padding(padding: EdgeInsets.all(12.r), child: child),
                  );
            if (!glass) return content;
            final theme = Theme.of(contentContext);
            final settings =
                (GlassThemeData.of(contentContext)
                            .settingsFor(contentContext)
                            ?.applyTo(const LiquidGlassSettings()) ??
                        const LiquidGlassSettings())
                    .copyWith(
                      glassColor: theme.colorScheme.surface.withValues(
                        alpha: .94,
                      ),
                      chromaticAberration: 0,
                    );
            return ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(28),
              ),
              child: GlassContainer(
                quality: GlassQuality.standard,
                settings: settings,
                useOwnLayer: true,
                shape: const LiquidRoundedRectangle(borderRadius: 28),
                child: Material(
                  type: MaterialType.transparency,
                  child: content,
                ),
              ),
            );
          },
        ),
      ),
    ),
  );
}

class DefaultSheetBody extends StatelessWidget {
  final Widget child;
  const DefaultSheetBody({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          Container(
            width: 1.sw,
            decoration: BoxDecoration(
              color:
                  Theme.of(context).extension<AppControlTheme>()?.useGlass ==
                      true
                  ? Colors.transparent
                  : context.appColor(AppColors.white, surface: true),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Wrap(
              children: [
                Align(
                  alignment: Alignment.center,
                  child: Container(
                    width: 100.w,
                    height: 5.h,
                    decoration: BoxDecoration(
                      color: context.appColor(
                        AppColors.whiteGrey,
                        surface: true,
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                AppSize.sH14.szH,
                child.paddingSymmetric(vertical: 10.h),
              ],
            ),
          ),
        ],
      ).paddingSymmetric(vertical: 5.h),
    );
  }
}
