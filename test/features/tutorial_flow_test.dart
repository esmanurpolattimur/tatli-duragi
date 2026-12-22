import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tatli_duragi/app/app.dart';
import 'package:tatli_duragi/app/audio.dart';
import 'package:tatli_duragi/data/save_store.dart';
import 'package:tatli_duragi/domain/models.dart';
import 'package:tatli_duragi/domain/shop.dart';
import 'package:tatli_duragi/features/tutorial/tutorial_state.dart';
import 'package:tatli_duragi/l10n/app_localizations.dart';
import 'package:tatli_duragi/state/game_state.dart';
import 'package:tatli_duragi/state/providers.dart';
import 'package:tatli_duragi/state/settings.dart';

import '../helpers.dart';

/// Stage 7 acceptance: "Oyunu hiç görmemiş biri yardım almadan ilk
/// siparişi bitiriyor". The test plays like a newcomer: it only ever
/// touches what the tutorial frames, or presses "İleri".
void main() {
  final content = loadContent();

  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (_) async => null);
  });

  Future<(ProviderContainer, SilentAudio)> launch(WidgetTester tester, {Map<String, Object> prefs = const {}, Locale? locale = const Locale('tr')}) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues(prefs);
    final store = await SaveStore.open();
    final audio = SilentAudio();
    final c = ProviderContainer(overrides: [
      contentProvider.overrideWithValue(content),
      rngProvider.overrideWithValue(Random(4)),
      saveStoreProvider.overrideWithValue(store),
      audioProvider.overrideWithValue(audio),
    ]);
    addTearDown(c.dispose);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(UncontrolledProviderScope(container: c, child: TatliDuragiApp(locale: locale)));
    await frames(tester);
    return (c, audio);
  }

  Finder byPrefix(String p) => find.byWidgetPredicate((w) => w.key is ValueKey && (w.key! as ValueKey).value is String && ((w.key! as ValueKey).value as String).startsWith(p));

  /// The widget the tutorial frames: the last of the step's targets on screen.
  Finder? framed(TutorialStep s) {
    Finder? f;
    for (final t in s.targets) {
      final x = t.endsWith('*') ? byPrefix(t.substring(0, t.length - 1)) : find.byKey(ValueKey(t));
      if (x.evaluate().isNotEmpty) f = x.first;
    }
    return f;
  }

  testWidgets('first launch: the tutorial is offered and a newcomer finishes the first order perfectly', (tester) async {
    final (c, audio) = await launch(tester);
    expect(find.byKey(const ValueKey('tutorialAskYes')), findsOneWidget, reason: 'asked on the very first launch');
    await tester.tap(find.byKey(const ValueKey('tutorialAskYes')));
    await frames(tester);

    final seen = <TutorialStep>[];
    for (var guard = 0; guard < 120; guard++) {
      final step = c.read(tutorialProvider);
      if (step == null) break;
      seen.add(step);
      expect(find.byKey(const ValueKey('tutorialText')), findsOneWidget);
      if (step.info) {
        await tester.tap(find.byKey(const ValueKey('tutorialNext')));
      } else {
        final f = framed(step);
        expect(f, isNotNull, reason: 'nothing framed at $step');
        final r = tester.getRect(f!);
        final at = step.spot?.withinRect(r) ?? r.center;
        await tester.tapAt(at);
      }
      await frames(tester);
    }
    expect(c.read(tutorialProvider), isNull, reason: 'stuck at ${seen.last}');
    expect(seen.toSet(), TutorialStep.values.toSet(), reason: 'every step was shown');

    final shop = c.read(gameProvider).shop;
    expect(shop.customersServed, 1);
    expect(shop.today.results[OrderResult.perfect], 1, reason: 'the first order, done right');
    expect(shop.menu.length, content.recipes.length + 1, reason: 'the recipe designed in steps 1-4 is on the menu');
    expect(shop.phase, ShopPhase.waiting);
    expect(audio.played, containsAll([Sfx.cupboard, Sfx.drop, Sfx.doorbell, Sfx.lid, Sfx.card]));
    expect(tester.takeException(), isNull);
  });

  testWidgets('outside the frame nothing reacts; skip ends it; the menu brings it back', (tester) async {
    final (c, _) = await launch(tester);
    await tester.tap(find.byKey(const ValueKey('tutorialAskYes')));
    await frames(tester);
    await tester.tap(find.byKey(const ValueKey('tutorialNext')));
    await frames(tester);
    expect(c.read(tutorialProvider), TutorialStep.board);
    // the till is darkened: pressing it does not open the shop
    await tester.tap(find.byKey(const ValueKey('register')), warnIfMissed: false);
    await frames(tester);
    expect(c.read(gameProvider).shop.phase, ShopPhase.closed);
    await tester.tap(find.byKey(const ValueKey('tutorialSkip')));
    await frames(tester);
    expect(c.read(tutorialProvider), isNull);
    await tester.tap(find.byKey(const ValueKey('menuButton')));
    await frames(tester);
    await tester.ensureVisible(find.byKey(const ValueKey('menuTutorial')));
    await tester.tap(find.byKey(const ValueKey('menuTutorial')));
    await frames(tester);
    expect(c.read(tutorialProvider), TutorialStep.welcome);
  });

  testWidgets('a returning player is not asked again', (tester) async {
    await launch(tester, prefs: {'td.pref.tutorialAsked': true});
    expect(find.byKey(const ValueKey('tutorialAskYes')), findsNothing);
  });

  test('every tutorial step has its text in Turkish and English', () async {
    for (final code in ['tr', 'en']) {
      final l = await AppLocalizations.delegate.load(Locale(code));
      for (final s in TutorialStep.values) {
        expect(l.tutorialText(s.name), isNot('?'), reason: '$code ${s.name}');
      }
    }
  });

  testWidgets('language, sound, reduce motion and untimed mode are kept on the device', (tester) async {
    final (c, audio) = await launch(tester, prefs: {'td.pref.tutorialAsked': true}, locale: null);
    expect(find.text('Başla'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('menuButton')));
    await frames(tester);
    await tester.tap(find.byKey(const ValueKey('lang_en')));
    await frames(tester);
    await tester.tap(find.byKey(const ValueKey('untimed')));
    await tester.tap(find.byKey(const ValueKey('reduceMotion')));
    await frames(tester);
    await tester.drag(find.byKey(const ValueKey('musicVolume')), const Offset(-400, 0));
    await frames(tester);
    expect(tester.takeException(), isNull);
    await tester.tap(find.byKey(const ValueKey('settingsContinue')));
    await frames(tester);
    expect(find.text('Start'), findsOneWidget, reason: 'English now');
    final s = c.read(settingsProvider);
    expect(s.untimed && s.reduceMotion, isTrue);
    expect(audio.music, 0);
    final store = c.read(saveStoreProvider)!;
    expect(store.language, 'en');
    expect(store.untimed, isTrue);
    expect(store.musicVolume, 0);

    // untimed: patience stays full while cooking
    c.read(gameProvider.notifier).register();
    c.read(gameProvider.notifier).accept();
    c.read(gameProvider.notifier).tick(90);
    expect(c.read(gameProvider).shop.patienceElapsed, 0);
  });
}

Future<void> frames(WidgetTester tester, [int n = 6]) async {
  for (var i = 0; i < n; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}
