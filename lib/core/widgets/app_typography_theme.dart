import 'package:flutter/material.dart';

/// Optional app typography for shared text and form controls. Apps that do not
/// install this extension retain their existing font choices.
@immutable
class AppTypographyTheme extends ThemeExtension<AppTypographyTheme> {
  const AppTypographyTheme({
    required this.bodyFamily,
    required this.headingFamily,
    this.headingFallback = const [],
  });

  final String bodyFamily;
  final String headingFamily;
  final List<String> headingFallback;

  TextStyle resolve(TextStyle style, {bool allowHeading = false}) {
    // Preserve explicitly chosen symbol, currency, or feature-specific fonts.
    if (style.fontFamily != null &&
        style.fontFamily != 'Tajawal' &&
        style.fontFamily != bodyFamily) {
      return style;
    }
    final bool heading =
        allowHeading &&
        (style.fontSize ?? 14) >= 18 &&
        (style.fontWeight ?? FontWeight.w400).value >= FontWeight.w600.value;
    return style.copyWith(
      fontFamily: heading ? headingFamily : bodyFamily,
      fontFamilyFallback: heading ? headingFallback : const [],
    );
  }

  @override
  AppTypographyTheme copyWith({
    String? bodyFamily,
    String? headingFamily,
    List<String>? headingFallback,
  }) => AppTypographyTheme(
    bodyFamily: bodyFamily ?? this.bodyFamily,
    headingFamily: headingFamily ?? this.headingFamily,
    headingFallback: headingFallback ?? this.headingFallback,
  );

  @override
  AppTypographyTheme lerp(covariant AppTypographyTheme? other, double t) =>
      other == null || t < .5 ? this : other;
}
