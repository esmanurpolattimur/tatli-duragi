import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/change.dart';
import '../domain/content.dart';
import '../domain/save_data.dart';

/// Device storage. The progress save is written only at day end; the
/// preferences (change setting, later language and sound) whenever they change.
class SaveStore {
  SaveStore(this._prefs);
  final SharedPreferences _prefs;

  static const String _saveKey = 'td.save';
  static const String _changeKey = 'td.pref.change';

  static Future<SaveStore> open() async => SaveStore(await SharedPreferences.getInstance());

  /// The stored progress, or null when there is none or it cannot be read.
  SaveData? load(Content content) {
    final raw = _prefs.getString(_saveKey);
    if (raw == null) return null;
    try {
      return SaveData.fromJson((jsonDecode(raw) as Map).cast<String, Object?>(), content);
    } catch (_) {
      return null;
    }
  }

  Future<void> save(SaveData s) => _prefs.setString(_saveKey, jsonEncode(s.toJson()));

  Future<void> clear() => _prefs.remove(_saveKey);

  ChangeDifficulty get changeDifficulty {
    final n = _prefs.getString(_changeKey);
    return ChangeDifficulty.values.where((d) => d.name == n).firstOrNull ?? ChangeDifficulty.normal;
  }

  Future<void> setChangeDifficulty(ChangeDifficulty d) => _prefs.setString(_changeKey, d.name);

  // ---- device preferences (section 3.6, 16); never part of a save code ----

  static const String _langKey = 'td.pref.lang';
  static const String _musicKey = 'td.pref.music';
  static const String _sfxKey = 'td.pref.sfx';
  static const String _motionKey = 'td.pref.reduceMotion';
  static const String _untimedKey = 'td.pref.untimed';
  static const String _tutorialKey = 'td.pref.tutorialAsked';

  String? get language => _prefs.getString(_langKey);
  Future<void> setLanguage(String code) => _prefs.setString(_langKey, code);
  double get musicVolume => _prefs.getDouble(_musicKey) ?? .5;
  Future<void> setMusicVolume(double v) => _prefs.setDouble(_musicKey, v);
  double get sfxVolume => _prefs.getDouble(_sfxKey) ?? .8;
  Future<void> setSfxVolume(double v) => _prefs.setDouble(_sfxKey, v);
  bool get reduceMotion => _prefs.getBool(_motionKey) ?? false;
  Future<void> setReduceMotion(bool v) => _prefs.setBool(_motionKey, v);
  bool get untimed => _prefs.getBool(_untimedKey) ?? false;
  Future<void> setUntimed(bool v) => _prefs.setBool(_untimedKey, v);

  /// The tutorial is offered once, on the very first launch (section 14).
  bool get tutorialAsked => _prefs.getBool(_tutorialKey) ?? false;
  Future<void> setTutorialAsked() => _prefs.setBool(_tutorialKey, true);

  /// No progress saved yet: this is a first launch.
  bool get hasSave => _prefs.containsKey(_saveKey);
}
