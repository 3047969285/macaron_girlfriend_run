import 'package:macaron_girlfriend_run/data/song_music_controller.dart';

abstract interface class BrowserSongPlayer implements SongPlayer {
  void setVolume(double volume);
  void playFromGesture();
}
