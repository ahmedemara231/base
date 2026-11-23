import 'package:base/core/widgets/custom_loading.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../config/res/config_imports.dart';
import '../../extensions/padding_extension.dart';
import '../app_text.dart';
import 'custom_app_buttons/loading_button.dart';
import 'app_control_theme.dart';

class AppLoadingButton extends StatelessWidget {
  final Future<void> Function(BuildContext context) asyncCall;
  final String title;
  final double? width;
  final double? height;
  final double? borderRadius;
  final double? fontSize;
  final Color? textColor;
  final Color? buttonColor;
  final FontWeight? fontWeight;
  final TextStyle? textStyle;
  final Widget? icon;

  const AppLoadingButton({
    super.key,
    required this.asyncCall,
    required this.title,
    this.width,
    this.height,
    this.borderRadius,
    this.fontSize,
    this.textColor,
    this.buttonColor,
    this.fontWeight,
    this.textStyle,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final AppControlTheme? controls = Theme.of(
      context,
    ).extension<AppControlTheme>();
    final ColorScheme colors = Theme.of(context).colorScheme;
    final Color requested = buttonColor ?? AppColors.primary;
    final Color background =
        controls?.useThemeColors == true &&
            (requested == AppColors.primary ||
                requested == context.appColor(AppColors.primary, surface: true))
        ? colors.primary
        : context.appColor(requested, surface: true);
    final Color requestedInk = textColor ?? textStyle?.color ?? Colors.white;
    final Color ink =
        controls?.useThemeColors == true &&
            background == colors.primary &&
            requestedInk == Colors.white
        ? colors.onPrimary
        : requestedInk;
    final Widget label = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          controls?.useThemeColors == true
              ? IconTheme(
                  data: IconThemeData(color: ink),
                  child:
                      controls?.useThemeColors == true &&
                          icon is Icon &&
                          (icon! as Icon).color == Colors.white &&
                          background == colors.primary
                      ? ColorFiltered(
                          colorFilter: ColorFilter.mode(ink, BlendMode.srcIn),
                          child: icon!,
                        )
                      : icon!,
                )
              : icon!,
          SizedBox(width: 8.w),
        ],
        Flexible(
          child: AppText(
            title,
            textAlign: TextAlign.center,
            style: textStyle,
            fontSize: fontSize ?? textStyle?.fontSize ?? 14.sp,
            fontWeight: fontWeight ?? textStyle?.fontWeight ?? FontWeight.bold,
            color: ink,
          ),
        ),
      ],
    );
    return LoadingButton(
      borderRadius:
          borderRadius ??
          controls?.radius ??
          ConstantManager.buttonBorderRadiusNumber,
      height: height ?? controls?.minimumHeight ?? 45.h,
      width: width ?? double.infinity,
      btnColor: background,
      loadingWidget: SizedBox.square(
        dimension: 15.sp,
        child: CustomLoadingIndicator(color: ink).paddingAll(3.r),
      ),
      idleWidget: controls == null ? FittedBox(child: label) : label,
      call: asyncCall,
    );
  }
}
