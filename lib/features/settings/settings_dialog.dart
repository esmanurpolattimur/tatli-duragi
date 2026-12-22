import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/palette.dart';
import '../../data/save_codec.dart';
import '../../domain/change.dart';
import '../../domain/money.dart';
import '../../l10n/app_localizations.dart';
import '../../state/game_state.dart';
import '../day_end/day_summary.dart';
import '../kitchen/kitchen_widgets.dart';
import '../tutorial/tutorial_state.dart';
import '../../state/settings.dart';

/// Section 3.6 menu: Continue, language, sound, change setting, tutorial,
/// accessibility (section 16), save code, new game.
class SettingsDialog extends ConsumerStatefulWidget {
  const SettingsDialog({super.key});
  @override
  ConsumerState<SettingsDialog> createState() => _SettingsDialogState();
}

class _SettingsDialogState extends ConsumerState<SettingsDialog> {
  final TextEditingController _code = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<bool> _confirm(String title, String body, {bool danger = false}) async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: Theme2.cream,
        title: Text(title, style: labelStyle.copyWith(fontSize: 24, color: Theme2.navy)),
        content: SizedBox(width: 420, child: Text(body, style: labelStyle.copyWith(fontWeight: FontWeight.w500))),
        actions: [
          TextButton(key: const ValueKey('confirmNo'), onPressed: () => Navigator.of(c).pop(false), child: Text(l.cancel, style: labelStyle)),
          PillButton(key: const ValueKey('confirmYes'), label: l.confirm, color: danger ? Theme2.bad : Theme2.good, onPressed: () => Navigator.of(c).pop(true)),
        ],
      ),
    );
    return ok ?? false;
  }

  Future<void> _load() async {
    final l = AppLocalizations.of(context);
    final game = ref.read(gameProvider.notifier);
    try {
      final data = game.parseCode(_code.text);
      setState(() => _error = null);
      final ok = await _confirm(l.loadCodeConfirmTitle, l.loadCodeConfirmBody(data.day, formatCents(data.money)));
      if (!ok || !mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      final nav = Navigator.of(context);
      await game.applySave(data);
      nav.pop();
      messenger.showSnackBar(SnackBar(content: Text(l.codeLoaded, style: const TextStyle(fontSize: 18)), behavior: SnackBarBehavior.floating, width: 420));
    } on SaveCodeException catch (e) {
      setState(() => _error = l.codeError(l.codeErrorReason(e.error.name)));
    }
  }

  Future<void> _newGame() async {
    final l = AppLocalizations.of(context);
    final ok = await _confirm(l.newGameConfirmTitle, l.newGameConfirmBody, danger: true);
    if (!ok || !mounted) return;
    final nav = Navigator.of(context);
    await ref.read(gameProvider.notifier).newGame();
    nav.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final current = ref.watch(gameProvider).shop.difficulty;
    final settings = ref.watch(settingsProvider);
    final set = ref.read(settingsProvider.notifier);
    final options = [
      (ChangeDifficulty.auto, l.changeAuto, l.changeAutoInfo),
      (ChangeDifficulty.easy, l.changeEasy, l.changeEasyInfo),
      (ChangeDifficulty.normal, l.changeNormal, l.changeNormalInfo),
      (ChangeDifficulty.hard, l.changeHard, l.changeHardInfo),
    ];
    final heading = labelStyle.copyWith(fontSize: 21, color: Theme2.navy);
    final info = hintStyle.copyWith(fontStyle: FontStyle.normal);
    final shop = ref.watch(gameProvider).shop;
    final tutorialReady = shop.phase.name == 'closed' && shop.lastSummary == null;

    Widget slider(String key, String label, IconData icon, double value, ValueChanged<double> onChanged) => Row(children: [
          Icon(icon, color: Ui.ink),
          const SizedBox(width: 8),
          SizedBox(width: 96, child: Text(label, style: labelStyle)),
          Expanded(child: Slider(key: ValueKey(key), value: value, divisions: 10, label: '${(value * 100).round()}%', onChanged: onChanged)),
          SizedBox(width: 56, child: Text('${(value * 100).round()}%', textAlign: TextAlign.right, style: labelStyle)),
        ]);

    final left = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.settingsLanguage, style: heading),
        const SizedBox(height: 8),
        Wrap(spacing: 10, children: [
          for (final code in SettingsNotifier.languages)
            ChoiceChip(
              key: ValueKey('lang_$code'),
              label: Text(l.languageName(code), style: labelStyle),
              selected: settings.language == code,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              onSelected: (_) => set.setLanguage(code),
            ),
        ]),
        const Divider(height: 26),
        Text(l.settingsSound, style: heading),
        slider('musicVolume', l.musicVolume, Icons.music_note_rounded, settings.musicVolume, set.setMusicVolume),
        slider('sfxVolume', l.sfxVolume, Icons.volume_up_rounded, settings.sfxVolume, set.setSfxVolume),
        const Divider(height: 26),
        Text(l.settingsChange, style: heading),
        RadioGroup<ChangeDifficulty>(
          groupValue: current,
          onChanged: (d) {
            if (d != null) ref.read(gameProvider.notifier).setDifficulty(d);
          },
          child: Column(children: [
            for (final (d, name, text) in options)
              RadioListTile<ChangeDifficulty>(
                key: ValueKey('difficulty_${d.name}'),
                value: d,
                dense: true,
                title: Text(name, style: labelStyle),
                subtitle: Text(text, style: info),
              ),
          ]),
        ),
      ],
    );

    final right = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.settingsTutorial, style: heading),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: PillButton(
            key: const ValueKey('menuTutorial'),
            label: l.menuTutorial,
            icon: Icons.school_rounded,
            color: Theme2.navy,
            onPressed: tutorialReady
                ? () {
                    Navigator.of(context).pop();
                    ref.read(tutorialProvider.notifier).begin();
                  }
                : null,
          ),
        ),
        if (!tutorialReady) Padding(padding: const EdgeInsets.only(top: 6), child: Text(l.tutorialOnlyAtDayStart, style: info)),
        const Divider(height: 26),
        Text(l.settingsAccess, style: heading),
        SwitchListTile(
          key: const ValueKey('reduceMotion'),
          value: settings.reduceMotion,
          onChanged: set.setReduceMotion,
          contentPadding: EdgeInsets.zero,
          title: Text(l.reduceMotion, style: labelStyle),
          subtitle: Text(l.reduceMotionInfo, style: info),
        ),
        SwitchListTile(
          key: const ValueKey('untimed'),
          value: settings.untimed,
          onChanged: set.setUntimed,
          contentPadding: EdgeInsets.zero,
          title: Text(l.untimedMode, style: labelStyle),
          subtitle: Text(l.untimedModeInfo, style: info),
        ),
        const Divider(height: 26),
        Text(l.settingsSaveCode, style: heading),
        const SizedBox(height: 4),
        Text(l.saveCodeInfo, style: info),
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerLeft,
          child: PillButton(
            key: const ValueKey('menuCopyCode'),
            label: l.copyCode,
            icon: Icons.copy_rounded,
            color: Ui.inkSoft,
            onPressed: () => copySaveCode(context, ref.read(gameProvider.notifier).saveCode()),
          ),
        ),
        const SizedBox(height: 12),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: TextField(
              key: const ValueKey('codeField'),
              controller: _code,
              style: const TextStyle(fontSize: 18),
              maxLines: 2,
              decoration: InputDecoration(
                hintText: l.pasteCodeHint,
                errorText: _error,
                errorMaxLines: 3,
                filled: true,
                fillColor: Colors.white,
                border: const OutlineInputBorder(),
              ),
            ),
          ),
          const SizedBox(width: 10),
          PillButton(key: const ValueKey('loadCode'), label: l.loadCode, color: Theme2.navy, onPressed: _load),
        ]),
        const Divider(height: 26),
        Center(
          child: PillButton(key: const ValueKey('newGame'), label: l.newGame, icon: Icons.restart_alt_rounded, color: Theme2.bad, onPressed: _newGame),
        ),
      ],
    );

    return Dialog(
      backgroundColor: Theme2.cream,
      insetPadding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 670, maxWidth: 1080),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(26, 18, 26, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(children: [
                Expanded(child: Text(l.settingsTitle, style: labelStyle.copyWith(fontSize: 26, color: Theme2.navy))),
                PillButton(key: const ValueKey('settingsContinue'), label: l.settingsContinue, color: Theme2.good, onPressed: () => Navigator.of(context).pop()),
              ]),
              const SizedBox(height: 10),
              Flexible(
                child: SingleChildScrollView(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: left),
                      const SizedBox(width: 40),
                      Expanded(child: right),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
