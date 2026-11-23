import 'package:flutter/material.dart';

/// Opt-in sizing for apps that let controls grow with accessibility text.
@immutable
class AppControlTheme extends ThemeExtension<AppControlTheme> {
  const AppControlTheme({
    this.minimumHeight = 48,
    this.radius = 12,
    this.textHeight,
    this.useGlass = true,
    this.useThemeColors = false,
  });

  final double minimumHeight;
  final double radius;

  /// Optional app-owned line rhythm; explicit text heights take precedence.
  final double? textHeight;
  final bool useGlass;
  final bool useThemeColors;

  @override
  AppControlTheme copyWith({
    double? minimumHeight,
    double? radius,
    double? textHeight,
    bool? useGlass,
    bool? useThemeColors,
  }) => AppControlTheme(
    minimumHeight: minimumHeight ?? this.minimumHeight,
    radius: radius ?? this.radius,
    textHeight: textHeight ?? this.textHeight,
    useGlass: useGlass ?? this.useGlass,
    useThemeColors: useThemeColors ?? this.useThemeColors,
  );

  @override
  AppControlTheme lerp(covariant AppControlTheme? other, double t) =>
      other == null
      ? this
      : AppControlTheme(
          minimumHeight:
              minimumHeight + (other.minimumHeight - minimumHeight) * t,
          radius: radius + (other.radius - radius) * t,
          useGlass: t < .5 ? useGlass : other.useGlass,
          useThemeColors: t < .5 ? useThemeColors : other.useThemeColors,
          textHeight: textHeight == null || other.textHeight == null
              ? (t < .5 ? textHeight : other.textHeight)
              : textHeight! + (other.textHeight! - textHeight!) * t,
        );
}
