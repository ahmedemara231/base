# Sokoun lifecycle patch for voice_note_kit 1.3.3

Source: https://pub.dev/packages/voice_note_kit/versions/1.3.3 (MIT; LICENSE retained).
Public recorder, AudioPlayerWidget and VoiceNotePlayerController APIs are unchanged.

The published player updates widget state after asynchronous loading, pausing,
waveform generation and stream callbacks without checking mounted. This copy guards
those updates and prevents play after disposal. It reports natural completion through
the existing onPlay callback and uses actual millisecond positions for progress/seek.
Only lib/player/audio_player_widget.dart differs from the published lib directory.

Sokoun uses directFile playback, autoLoad=false, autoPlay=false, style1 (no synthetic
waveform), and an app-owned coordinator which waits for the previous onPause callback.
The package player controls cannot bypass that coordinator: its built-in play button
has zero size and an accessible app button owns playback intent. Progress, seek and
speed still come from the real package player.

Remove this override when the upstream package provides equivalent lifecycle fixes,
after rerunning the group chat native spike and lifecycle tests. Do not edit pub cache.
