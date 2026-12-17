import 'package:macaron_girlfriend_run/data/song_music_controller.dart';

abstract interface class BrowserSongPlayer implements SongPlayer {
  bool get starting;
  bool get buffering;
  void setVolume(double volume);
}
