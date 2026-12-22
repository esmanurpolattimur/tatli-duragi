import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers.dart';

/// Device preferences (section 3.6 and 16). They are stored on the device
/// only; a save code never carries them (section 13).
class Settings {
  const Settings({
    this.language = 'tr',
    this.musicVolume = .5,
    this.sfxVolume = .8,
    this.reduceMotion = false,
    this.untimed = false,
  });

  final String language;
  final double musicVolume, sfxVolume;

  /// Section 16: animations are cut to nothing.
  final bool reduceMotion;

  /// Section 16 "süresiz mod": patience never runs out; all else the same.
  final bool untimed;

  Settings copyWith({String? language, double? musicVolume, double? sfxVolume, bool? reduceMotion, bool? untimed}) => Settings(
        language: language ?? this.language,
        musicVolume: musicVolume ?? this.musicVolume,
        sfxVolume: sfxVolume ?? this.sfxVolume,
        reduceMotion: reduceMotion ?? this.reduceMotion,
        untimed: untimed ?? this.untimed,
      );
}

class SettingsNotifier extends Notifier<Settings> {
  static const List<String> languages = ['tr', 'en'];

  @override
  Settings build() {
    final store = ref.watch(saveStoreProvider);
    if (store == null) return const Settings();
    final lang = store.language;
    return Settings(
      language: languages.contains(lang) ? lang! : 'tr',
      musicVolume: store.musicVolume,
      sfxVolume: store.sfxVolume,
      reduceMotion: store.reduceMotion,
      untimed: store.untimed,
    );
  }

  void setLanguage(String code) {
    if (!languages.contains(code)) return;
    state = state.copyWith(language: code);
    ref.read(saveStoreProvider)?.setLanguage(code);
  }

  void setMusicVolume(double v) {
    state = state.copyWith(musicVolume: v.clamp(0, 1));
    ref.read(saveStoreProvider)?.setMusicVolume(state.musicVolume);
  }

  void setSfxVolume(double v) {
    state = state.copyWith(sfxVolume: v.clamp(0, 1));
    ref.read(saveStoreProvider)?.setSfxVolume(state.sfxVolume);
  }

  void setReduceMotion(bool v) {
    state = state.copyWith(reduceMotion: v);
    ref.read(saveStoreProvider)?.setReduceMotion(v);
  }

  void setUntimed(bool v) {
    state = state.copyWith(untimed: v);
    ref.read(saveStoreProvider)?.setUntimed(v);
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, Settings>(SettingsNotifier.new);
