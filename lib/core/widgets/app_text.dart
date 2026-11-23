import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../config/res/config_imports.dart';
import 'buttons/app_control_theme.dart';
import 'app_typography_theme.dart';

class AppText extends StatelessWidget {
  final bool withIcon;
  final String text;
  final Color? color;
  final double? fontSize;
  final FontWeight? _fontWeight;

  /// Base typography. Individual styling arguments override this style.
  final TextStyle? style;
  final TextAlign textAlign;
  final TextOverflow? overflow;
  final int? maxLines;
  final double? height;
  final TextDecoration? decoration;

  FontWeight get fontWeight =>
      _fontWeight ?? style?.fontWeight ?? FontWeight.normal;

  const AppText(
    this.text, {
    super.key,
    this.icon,
    this.color,
    this.withIcon = false,
    this.decoration,
    this.fontSize,
    this._fontWeight,
    this.style,
    this.overflow,
    this.textAlign = TextAlign.start,
    this.maxLines,
    this.height,
  });

  final Widget? icon;
  const AppText.withIcon({
    super.key,
    required this.icon,
    required this.text,
    this.decoration,
    this.withIcon = true,
    this.color,
    this.fontSize,
    this._fontWeight,
    this.style,
    this.textAlign = TextAlign.start,
    this.overflow,
    this.maxLines,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    TextStyle effectiveStyle = style == null
        ? TextStyle(
            decoration: decoration,
            color: color,
            fontSize: fontSize ?? (withIcon ? FontSize.s16 : null),
            fontWeight: fontWeight,
            height: height,
            fontFamily: ConstantManager.fontFamily,
          )
        : style!.copyWith(
            decoration: decoration,
            color: color,
            fontSize:
                fontSize ?? (withIcon ? style!.fontSize ?? FontSize.s16 : null),
            fontWeight: _fontWeight,
            height: height,
          );
    effectiveStyle =
        Theme.of(context).extension<AppTypographyTheme>()?.resolve(
          effectiveStyle,
          allowHeading: true,
        ) ??
        effectiveStyle;
    final Color? ink = effectiveStyle.color;
    if (effectiveStyle.height == null) {
      effectiveStyle = effectiveStyle.copyWith(
        height: Theme.of(context).extension<AppControlTheme>()?.textHeight,
      );
    }
    if (ink != null) {
      effectiveStyle = effectiveStyle.copyWith(color: context.appColor(ink));
    }
    switch (withIcon) {
      case true:
        return Row(
          spacing: 5.w,
          children: [
            icon!,
            Text(
              text,
              textAlign: textAlign,
              overflow: overflow,
              maxLines: maxLines,
              style: effectiveStyle,
            ),
          ],
        );
      default:
        return Text(
          text,
          textAlign: textAlign,
          overflow: overflow,
          maxLines: maxLines,
          style: effectiveStyle,
        );
    }
  }
}
