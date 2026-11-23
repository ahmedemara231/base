import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:voice_note_kit/player/player_enums/player_enums.dart';
import 'package:voice_note_kit/player/styles/style_3_widget.dart';
import 'package:voice_note_kit/player/styles/style_2_widget.dart';
import 'package:voice_note_kit/player/styles/style_1_widget.dart';
import 'package:voice_note_kit/player/styles/style_4_widget.dart';
import 'package:voice_note_kit/player/styles/style_5_widget.dart';
import 'package:voice_note_kit/player/utils/audio_player_controller.dart';

import 'package:voice_note_kit/player/utils/generate_waves_from_audio.dart';

import 'utils/blob_configuration/blob_configurations.dart';

/// The main widget for the audio player.
/// It accepts various parameters to configure the player's appearance and behavior.

class AudioPlayerWidget extends StatefulWidget {
  /// The controller for the audio player.
  final VoiceNotePlayerController? controller;

  /// The path to the audio file (can be a URL, local path, or asset).
  final String? audioPath;

  /// The source type of the audio (URL, asset, or file).
  final AudioType audioType;

  /// The size of the play/pause icon button.
  final double size;

  /// The background color of the play/pause button.
  final Color backgroundColor;

  /// The color of the play/pause icon.
  final Color iconColor;

  /// The text style for the timer display (if shown).
  final TextStyle? timerTextStyle;

  /// The shape of the play/pause button (e.g., circular or square).
  final PlayIconShapeType shapeType;

  /// The visual style to use for the player (determines layout and controls).
  final PlayerStyle playerStyle;

  /// The height of the progress bar (if shown).
  final double progressBarHeight;

  /// The color of the active progress bar.
  final Color progressBarColor;

  /// The background color of the progress bar.
  final Color progressBarBackgroundColor;

  /// The overall width of the player widget.
  final double width;

  /// Whether to show the progress bar.
  final bool showProgressBar;

  /// Whether to show the current time/duration timer.
  final bool showTimer;

  /// Whether to show the playback speed control.
  final bool showSpeedControl;

  /// A list of selectable playback speeds (e.g., [0.5, 1.0, 1.5, 2.0]).
  final List<double>? audioSpeeds;

  /// Callback function triggered when an error occurs.
  final Function(String message)? onError;

  /// Callback function triggered when the user seeks through the audio.
  final Function(double value)? onSeek;
  final void Function(Duration position, Duration duration)? onPosition;
  final VoidCallback? onCompleted;
  final Duration initialPosition;

  /// Callback function triggered when playback starts or stops.
  final Function(bool isPlaying)? onPlay;

  /// Callback function triggered when the playback speed changes.
  final Function(double speed)? onSpeedChange;

  /// Callback function triggered when the audio is paused.
  final Function()? onPause;

  /// The text direction for layout (e.g., left-to-right or right-to-left).
  final TextDirection textDirection;

  /// Whether to automatically load the audio when the widget is initialized.
  final bool autoLoad;

  /// Whether to automatically start playing the audio when loaded.
  final bool autoPlay;

  /// Stable caller-owned audio levels, available before decoding or playback.
  final List<double>? waveformData;

  /// Optional owner interception for coordinated/private-media playback.
  /// Controller.play still starts the actual package player after authorization.
  final Future<void> Function()? onPlayButtonPressed;
  final bool playButtonBusy;
  final String? playButtonLabel;
  final String? seekLabel;

  /// Creates a new instance of the [AudioPlayerWidget] widget.

  const AudioPlayerWidget({
    super.key,
    this.controller,
    this.autoLoad = true,
    this.autoPlay = false,
    this.waveformData,
    this.textDirection = TextDirection.ltr,
    required this.audioPath,
    this.audioType = AudioType.directFile,
    this.audioSpeeds,
    this.size = 56,
    this.width = 400,
    this.backgroundColor = Colors.blueAccent,
    this.iconColor = Colors.white,
    this.timerTextStyle,
    this.shapeType = PlayIconShapeType.circular,
    this.playerStyle = PlayerStyle.style1,
    this.progressBarHeight = 3.0,
    this.progressBarColor = Colors.blueAccent,
    this.progressBarBackgroundColor = Colors.grey,
    this.showProgressBar = true,
    this.showTimer = true,
    this.showSpeedControl = true,
    this.onError,
    this.onPause,
    this.onPlay,
    this.onSeek,
    this.onPosition,
    this.onCompleted,
    this.initialPosition = Duration.zero,
    this.onSpeedChange,
    this.onPlayButtonPressed,
    this.playButtonBusy = false,
    this.playButtonLabel,
    this.seekLabel,
  });

  @override
  State<AudioPlayerWidget> createState() => _AudioPlayerWidgetState();
}

class _AudioPlayerWidgetState extends State<AudioPlayerWidget> {
  void _refresh(VoidCallback change) {
    if (mounted) setState(change);
  }

  late AudioPlayer _audioPlayer;
  bool _isPlaying = false;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;
  double _progress = 0.0;
  double _currentSpeed = 1.0;

  List<double> _waveform = [];
  final List<StreamSubscription<dynamic>> _subscriptions = [];

  void _updateProgress() {
    final total = _duration.inMilliseconds;
    final current = _position.inMilliseconds.clamp(0, total > 0 ? total : 0);
    _position = Duration(milliseconds: current);
    _progress = total > 0 ? (current / total).clamp(0.0, 1.0) : 0.0;
  }

  @override
  void didUpdateWidget(AudioPlayerWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.waveformData?.isNotEmpty == true)
      _waveform = widget.waveformData!;
  }

  @override
  void initState() {
    super.initState();

    _audioPlayer = AudioPlayer();

    widget.controller?.bind(
      play: _playAudio,
      pause: _pauseAudio,
      seek: _seekTo,
      seekPosition: _seekToPosition,
      setSpeed: _setSpeed,
    );

    if (widget.autoLoad) {
      initializeFiles();
    }

    if (widget.autoPlay) {
      _playAudio();
    }
    _waveform = widget.waveformData ?? const [];
    if (_waveform.isEmpty &&
        widget.playerStyle == PlayerStyle.style5 &&
        !kIsWeb) {
      generateWaveform(widget.audioType, widget.audioPath).then((value) {
        _refresh(() {
          if (widget.waveformData?.isNotEmpty != true) _waveform = value;
        });
      });
    }
    _subscriptions.add(_audioPlayer.positionStream.listen((position) {
      _refresh(() {
        _position = position;
        _updateProgress();
        widget.onPosition?.call(_position, _duration);
      });
    }));

    _subscriptions.add(_audioPlayer.durationStream.listen((duration) {
      _refresh(() {
        _duration = (duration?.isNegative ?? true) ? Duration.zero : duration!;
        _updateProgress();
      });
    }));

    _subscriptions.add(_audioPlayer.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        _refresh(() {
          _isPlaying = false;
          _position = _duration;
          _updateProgress();
        });
        if (mounted) {
          widget.onPlay?.call(false);
          widget.onCompleted?.call();
        }
      }
    }));
  }

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    widget.controller?.bind();
    unawaited(_audioPlayer.dispose());
    super.dispose();
  }

  initializeFiles() async {
    if (_audioPlayer.audioSource == null) {
      if (widget.audioType == AudioType.assets) {
        await _audioPlayer.setAsset(widget.audioPath!);
      } else if (widget.audioType == AudioType.directFile) {
        await _audioPlayer.setFilePath(widget.audioPath!);
      } else if (widget.audioType == AudioType.url) {
        await _audioPlayer.setUrl(widget.audioPath!);
      }
      await _audioPlayer.setSpeed(_currentSpeed);
      await _restorePosition();
      _refresh(() {});
    }
  }

  Future<void> _restorePosition() async {
    final duration = _audioPlayer.duration;
    if (widget.initialPosition > Duration.zero &&
        duration != null &&
        widget.initialPosition < duration) {
      await _audioPlayer.seek(widget.initialPosition);
    }
  }

  Future<void> _playAudio() async {
    try {
      if (_audioPlayer.playerState.processingState ==
          ProcessingState.completed) {
        await _audioPlayer.seek(Duration.zero);
        _position = Duration.zero;
        _progress = 0;
      }
      if (_audioPlayer.audioSource == null) {
        if (widget.audioType == AudioType.assets) {
          await _audioPlayer.setAsset(widget.audioPath!);
        } else if (widget.audioType == AudioType.directFile) {
          await _audioPlayer.setFilePath(widget.audioPath!);
        } else if (widget.audioType == AudioType.url) {
          await _audioPlayer.setUrl(widget.audioPath!);
        } else if (widget.audioType == AudioType.blobforWeb) {
          final audioUrl = await getBlobUrl(widget.audioPath!);

          await _audioPlayer.setUrl(audioUrl);
        }
        await _audioPlayer.setSpeed(_currentSpeed);
        await _restorePosition();
      }

      if (!mounted) return;
      unawaited(_audioPlayer.play().catchError((Object error) {
        if (mounted) {
          _refresh(() => _isPlaying = false);
          widget.onPlay?.call(false);
          widget.onError?.call(error.toString());
        }
      }));
      _refresh(() {
        _isPlaying = true;
      });

      if (widget.onPlay != null) {
        widget.onPlay!(_isPlaying);
      }
    } catch (e) {
      if (widget.onError != null) {
        widget.onError!("$e");
      }
    }
  }

  Future<void> _pauseAudio() async {
    await _audioPlayer.pause();
    if (!mounted) return;
    if (widget.onPause != null) {
      widget.onPause!();
    }

    _refresh(() {
      _isPlaying = false;
    });
    if (widget.onPlay != null) {
      widget.onPlay!(_isPlaying);
    }
  }

  Future<bool> _seekToPosition(Duration position) async {
    if (!mounted || position.isNegative || widget.audioPath == null)
      return false;
    await initializeFiles();
    final duration = _audioPlayer.duration;
    if (!mounted ||
        duration == null ||
        duration <= Duration.zero ||
        position >= duration) return false;
    await _audioPlayer.seek(position);
    return mounted;
  }

  Future<void> _seekTo(double value) async {
    if (!value.isFinite || _duration <= Duration.zero || !mounted) return;
    if (value > 1) {
      value = 1;
    }
    if (value < 0) {
      value = 0;
    }
    final position =
        Duration(milliseconds: (value * _duration.inMilliseconds).round());
    if (widget.onSeek != null) {
      widget.onSeek!(value);
    }
    await _audioPlayer.seek(position);
  }

  Future<void> _setSpeed(double speed) async {
    if (!speed.isFinite || speed <= 0) return;
    // Retain the chosen speed before native IO so a quick pause/resume cannot
    // reinitialize playback with the previous value.
    _refresh(() {
      _currentSpeed = speed;
    });
    await _audioPlayer.setSpeed(speed);
    if (widget.onSpeedChange != null) {
      widget.onSpeedChange!(speed);
    }
  }

  @override
  Widget build(BuildContext context) {
    switch (widget.playerStyle) {
      case PlayerStyle.style1:
        return StyleOneWidget(
          widget: widget,
          isPlaying: _isPlaying,
          progress: _progress,
          position: _position,
          duration: _duration,
          showProgressBar: widget.showProgressBar,
          showTimer: widget.showTimer,
          currentSpeed: _currentSpeed,
          showSpeedControl: widget.showSpeedControl,
          playbackSpeeds: widget.audioSpeeds ?? const [0.5, 1.0, 1.5, 2.0],
          setSpeed: _setSpeed,
          playAudio: _playAudio,
          pauseAudio: _pauseAudio,
          seekTo: _seekTo,
        );
      case PlayerStyle.style2:
        return StyleTwoWidget(
          widget: widget,
          isPlaying: _isPlaying,
          progress: _progress,
          position: _position,
          duration: _duration,
          showProgressBar: widget.showProgressBar,
          showTimer: widget.showTimer,
          currentSpeed: _currentSpeed,
          showSpeedControl: widget.showSpeedControl,
          playbackSpeeds: widget.audioSpeeds ?? const [0.5, 1.0, 1.5, 2.0],
          setSpeed: _setSpeed,
          playAudio: _playAudio,
          pauseAudio: _pauseAudio,
          seekTo: _seekTo,
        );
      case PlayerStyle.style3:
        return StyleThreeWidget(
          widget: widget,
          isPlaying: _isPlaying,
          progress: _progress,
          position: _position,
          duration: _duration,
          playAudio: _playAudio,
          pauseAudio: _pauseAudio,
          seekTo: _seekTo,
        );
      case PlayerStyle.style4:
        return StyleFourWidget(
          widget: widget,
          isPlaying: _isPlaying,
          progress: _progress,
          position: _position,
          duration: _duration,
          currentSpeed: _currentSpeed,
          showSpeedControl: widget.showSpeedControl,
          playbackSpeeds: widget.audioSpeeds ?? const [0.5, 1.0, 1.5, 2.0],
          setSpeed: _setSpeed,
          playAudio: _playAudio,
          pauseAudio: _pauseAudio,
          seekTo: _seekTo,
        );
      case PlayerStyle.style5:
        return StyleFiveWidget(
          waveformData: _waveform,
          widget: widget,
          isPlaying: _isPlaying,
          progress: _progress,
          position: _position,
          duration: _duration,
          showProgressBar: widget.showProgressBar,
          showTimer: widget.showTimer,
          currentSpeed: _currentSpeed,
          showSpeedControl: widget.showSpeedControl,
          playbackSpeeds: widget.audioSpeeds ?? const [0.5, 1.0, 1.5, 2.0],
          setSpeed: _setSpeed,
          playAudio: _playAudio,
          pauseAudio: _pauseAudio,
          seekTo: _seekTo,
        );
    }
  }
}
