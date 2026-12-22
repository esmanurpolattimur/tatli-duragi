import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Section 15 sound effects. The files in assets/audio are synthesised for
/// this game (nothing taken from elsewhere).
enum Sfx { cupboard, drop, sprinkle, sauce, lid, coin, card, doorbell, level }

/// What the game asks of sound. Tests use [SilentAudio].
abstract class GameAudio {
  void play(Sfx s);
  void setVolumes({required double music, required double sfx});

  /// Web browsers allow sound only after the first touch (section 15).
  void unlock();
}

/// No sound; remembers what would have played.
class SilentAudio implements GameAudio {
  final List<Sfx> played = [];
  bool unlocked = false;
  double music = 0, sfx = 0;

  @override
  void play(Sfx s) => played.add(s);

  @override
  void setVolumes({required double music, required double sfx}) {
    this.music = music;
    this.sfx = sfx;
  }

  @override
  void unlock() => unlocked = true;
}

/// Sound through audioplayers: a small pool for effects, one player that
/// walks through the three calm tracks.
class PlayerAudio implements GameAudio {
  static const List<String> tracks = ['music_morning', 'music_noon', 'music_evening'];

  final List<AudioPlayer> _pool = List.generate(4, (_) => AudioPlayer()..setReleaseMode(ReleaseMode.stop));
  final AudioPlayer _music = AudioPlayer();
  int _next = 0, _track = 0;
  double _musicVolume = .5, _sfxVolume = .8;
  bool _unlocked = false;

  PlayerAudio() {
    _music.onPlayerComplete.listen((_) {
      _track = (_track + 1) % tracks.length;
      _playTrack();
    });
  }

  void _playTrack() {
    if (!_unlocked || _musicVolume <= 0) return;
    _music.play(AssetSource('audio/${tracks[_track]}.wav'), volume: _musicVolume).catchError((_) {});
  }

  @override
  void play(Sfx s) {
    if (!_unlocked || _sfxVolume <= 0) return;
    final p = _pool[_next];
    _next = (_next + 1) % _pool.length;
    p.play(AssetSource('audio/${s.name}.wav'), volume: _sfxVolume).catchError((_) {});
  }

  @override
  void setVolumes({required double music, required double sfx}) {
    final wasSilent = _musicVolume <= 0;
    _musicVolume = music;
    _sfxVolume = sfx;
    if (music <= 0) {
      _music.pause();
    } else if (wasSilent && _unlocked) {
      _playTrack();
    } else {
      _music.setVolume(music);
    }
  }

  @override
  void unlock() {
    if (_unlocked) return;
    _unlocked = true;
    _playTrack();
  }
}

/// Silent unless the app overrides it (main.dart does).
final audioProvider = Provider<GameAudio>((ref) => SilentAudio());
