import 'package:macaron_girlfriend_run/data/audio_cues.dart';
import 'package:macaron_girlfriend_run/data/browser_song.dart';

BrowserSongPlayer? createBrowserSongPlayer(
  List<String> assets,
  void Function(Duration) onPosition,
  void Function() onEnded,
  void Function() onInterrupted,
  void Function() onRetry, {
  void Function(bool)? onBuffering,
  CueBank? mixer,
  void Function()? onMediaPause,
}) => null;
