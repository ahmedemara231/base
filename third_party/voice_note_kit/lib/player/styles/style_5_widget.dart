// whatsapp_player_style.dart

import 'package:flutter/material.dart';
import 'package:voice_note_kit/player/audio_player_widget.dart';
import 'package:voice_note_kit/player/utils/format_duration.dart';
import 'package:voice_note_kit/player/widgets/custom_speed_button.dart';
import 'package:voice_note_kit/player/widgets/wave_slider.dart';

/// A widget that represents the fifth player style.
class StyleFiveWidget extends StatelessWidget {
  /// Constructor for the StyleFiveWidget
  final AudioPlayerWidget widget;

  /// is playing or not
  final bool isPlaying;

  /// progress
  final double progress;

  /// position
  final Duration position;

  /// duration
  final Duration duration;

  /// show progress bar
  final bool showProgressBar;

  /// show timer
  final bool showTimer;

  /// play audio
  final Function playAudio;

  /// pause audio
  final Function pauseAudio;

  /// seek to
  final Function(double) seekTo;

  /// waveform
  final List<double> waveformData;

  /// size

  final bool showSpeedControl; // New property
  /// background color
  final List<double> playbackSpeeds; // New property
  /// current speed
  final double currentSpeed;

  /// size

  final Function(double) setSpeed;

  /// Constructor for the [StyleFiveWidget]

  const StyleFiveWidget({
    super.key,
    required this.widget,
    required this.isPlaying,
    required this.progress,
    required this.position,
    required this.duration,
    required this.showProgressBar,
    required this.showTimer,
    required this.playAudio,
    required this.pauseAudio,
    required this.seekTo,
    required this.showSpeedControl,
    required this.playbackSpeeds,
    required this.currentSpeed,
    required this.setSpeed,
    required this.waveformData,
  });

  @override
  Widget build(BuildContext context) {
    final timerStyle = widget.timerTextStyle ??
        TextStyle(color: widget.iconColor, fontSize: 14);
    final play = IconButton(
      tooltip: widget.playButtonLabel,
      onPressed: widget.playButtonBusy
          ? null
          : () {
              if (widget.onPlayButtonPressed != null) {
                widget.onPlayButtonPressed!();
              } else {
                isPlaying ? pauseAudio() : playAudio();
              }
            },
      style: IconButton.styleFrom(
        fixedSize: Size.square(widget.size < 48 ? 48 : widget.size),
        backgroundColor: widget.iconColor.withValues(alpha: .2),
        foregroundColor: widget.iconColor,
        disabledBackgroundColor: widget.iconColor.withValues(alpha: .2),
      ),
      icon: widget.playButtonBusy
          ? SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(
                  color: widget.iconColor, strokeWidth: 2))
          : RotatedBox(
              quarterTurns: widget.textDirection == TextDirection.rtl ? 2 : 0,
              child: Icon(isPlaying ? Icons.pause : Icons.play_arrow,
                  size: widget.size * .6),
            ),
    );
    final wave = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showTimer)
          Text(formatDuration(position),
              textDirection: TextDirection.ltr, style: timerStyle),
        if (showProgressBar)
          Semantics(
            label: widget.seekLabel,
            child: WaveformSlider(
              waveform: waveformData,
              textDirection: widget.textDirection,
              progress: progress,
              inactiveColor: widget.progressBarBackgroundColor,
              activeColor: widget.progressBarColor,
              onSeek: seekTo,
            ),
          ),
      ],
    );
    final total = Text(formatDuration(duration),
        textDirection: TextDirection.ltr, style: timerStyle);
    final speed = SpeedButton(
      currentSpeed: currentSpeed,
      playbackSpeeds: playbackSpeeds,
      setSpeed: setSpeed,
      iconColor: widget.iconColor,
      minimumSize: const Size(48, 48),
    );
    return Directionality(
      textDirection: widget.textDirection,
      child: Container(
        width: widget.width,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: widget.backgroundColor,
          borderRadius: BorderRadius.circular(20),
        ),
        child: LayoutBuilder(builder: (context, bounds) {
          final stacked = bounds.maxWidth < 260 ||
              MediaQuery.textScalerOf(context).scale(14) > 20;
          return Column(mainAxisSize: MainAxisSize.min, children: [
            Row(children: [
              if (widget.size > 0) ...[play, const SizedBox(width: 12)],
              Expanded(child: wave),
              if (!stacked && showTimer) ...[const SizedBox(width: 8), total],
              if (!stacked && showSpeedControl) ...[
                const SizedBox(width: 8),
                speed
              ],
            ]),
            if (stacked && (showTimer || showSpeedControl))
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                if (showTimer) total,
                if (showSpeedControl) speed,
              ]),
          ]);
        }),
      ),
    );
  }
}
