import 'package:flutter/material.dart';

/// A button that allows the user to adjust the playback speed
/// by tapping it to cycle through different predefined speeds.
class SpeedButton extends StatelessWidget {
  /// Current playback speed (e.g., 1.0x, 1.5x, etc.)
  final double currentSpeed;

  /// List of available playback speeds (e.g., [1.0, 1.5, 2.0])
  final List<double> playbackSpeeds;

  /// Callback function to set the selected speed
  final Function(double speed) setSpeed;

  /// Color of the text and icon displayed on the button
  final Color iconColor;

  /// Optional background color for the button
  final Color? backgroundColor;
  final Size? minimumSize;

  /// Constructor for the [SpeedButton]
  const SpeedButton({
    super.key,
    required this.currentSpeed,
    required this.playbackSpeeds,
    required this.setSpeed,
    required this.iconColor,
    this.backgroundColor,
    this.minimumSize,
  });

  @override
  Widget build(BuildContext context) {
    final duration = MediaQuery.disableAnimationsOf(context) ||
            MediaQuery.accessibleNavigationOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 160);
    void next() {
      if (playbackSpeeds.isEmpty) return;
      setSpeed(playbackSpeeds[
          (playbackSpeeds.indexOf(currentSpeed) + 1) % playbackSpeeds.length]);
    }

    final content = Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: backgroundColor ?? iconColor.withValues(alpha: .2),
      ),
      child: AnimatedSwitcher(
        duration: duration,
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: .85, end: 1).animate(animation),
            child: child,
          ),
        ),
        child: Text('${currentSpeed}x',
            key: ValueKey(currentSpeed),
            textDirection: TextDirection.ltr,
            style: TextStyle(color: iconColor, fontSize: 14)),
      ),
    );
    if (minimumSize != null) {
      return TextButton(
        onPressed: playbackSpeeds.isEmpty ? null : next,
        style: TextButton.styleFrom(
            minimumSize: minimumSize, padding: EdgeInsets.zero),
        child: content,
      );
    }
    return GestureDetector(
      // GestureDetector allows the user to tap the button and trigger an action
      onTap: next,
      child: content,
    );
  }
}
