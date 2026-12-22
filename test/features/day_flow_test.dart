import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tatli_duragi/app/app.dart';
import 'package:tatli_duragi/data/save_codec.dart';
import 'package:tatli_duragi/data/save_store.dart';
import 'package:tatli_duragi/domain/boxing.dart';
import 'package:tatli_duragi/domain/change.dart';
import 'package:tatli_duragi/domain/models.dart';
import 'package:tatli_duragi/domain/money.dart';
import 'package:tatli_duragi/domain/order_generation.dart';
import 'package:tatli_duragi/domain/save_data.dart';
import 'package:tatli_duragi/domain/shop.dart';
import 'package:tatli_duragi/domain/tuning.dart';
import 'package:tatli_duragi/state/game_state.dart';
import 'package:tatli_duragi/state/providers.dart';

import '../helpers.dart';

/// Stage 4 acceptance through the UI:
///  - the day runs 08:00-20:00, then "Günü bitir" shows the summary and saves
///  - the code opens the same progress elsewhere
///  - a broken code does not touch the current save
///  - leaving mid-day restarts that day
void main() {
  final content = loadContent();
  String? clipboard;

  setUp(() {
    clipboard = null;
    TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') clipboard = (call.arguments as Map)['text'] as String;
      if (call.method == 'Clipboard.getData') return {'text': clipboard};
      return null;
    });
  });

  Future<ProviderContainer> start(WidgetTester tester, SaveStore store, {int seed = 1}) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final c = ProviderContainer(overrides: [
      contentProvider.overrideWithValue(content),
      rngProvider.overrideWithValue(Random(seed)),
      saveStoreProvider.overrideWithValue(store),
    ]);
    addTearDown(c.dispose);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(UncontrolledProviderScope(container: c, child: const TatliDuragiApp()));
    await tester.pump(const Duration(milliseconds: 600));
    return c;
  }

  Future<void> frames(WidgetTester tester, [int n = 6]) async {
    for (var i = 0; i < n; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> tapKey(WidgetTester tester, String key) async {
    final f = find.byKey(ValueKey(key));
    expect(f, findsOneWidget, reason: key);
    await tester.ensureVisible(f);
    await tester.tap(f);
    await frames(tester);
  }

  /// Serves the customer at the counter perfectly (the order loop's UI is
  /// covered by the stage 3 tests) and says goodbye through the game.
  Future<void> serve(WidgetTester tester, ProviderContainer c) async {
    final game = c.read(gameProvider.notifier);
    final s = game.shop;
    final o = s.order!;
    game.accept();
    final gen = OrderGenerator(content, Random(0));
    final ds = [
      for (final l in o.lines)
        for (var q = 0; q < l.quantity; q++) l.target ?? gen.creativeSolution(s.ownedIngredients, l)!,
    ];
    s.chooseBox(o.boxColor ?? 'pink', boxSizeFor(ds.fold(0, (a, d) => a + content.spaceOf(d.type))));
    ds.forEach(s.putInBox);
    s.closeBox();
    s.handOver(forceMethod: PaymentMethod.card);
    s.tapCard();
    game.farewell();
    await frames(tester);
  }

  String hudMoney(WidgetTester tester) => tester.widget<Text>(find.byKey(const ValueKey('money'))).data!;
  String hudClock(WidgetTester tester) => tester.widget<Text>(find.byKey(const ValueKey('clock'))).data!;

  testWidgets('a full day: clock, closing, summary, save, copy code, new day', (tester) async {
    SharedPreferences.setMockInitialValues({'td.pref.tutorialAsked': true});
    final store = await SaveStore.open();
    final c = await start(tester, store);
    final shop = c.read(gameProvider).shop;
    expect(hudClock(tester), '08:00');

    await tapKey(tester, 'register'); // Başla: the first customer comes
    await serve(tester, c);
    await tapKey(tester, 'register'); // next customer
    await serve(tester, c);

    // time runs while the shop is open: one 10-minute step every 8 seconds
    await tester.pump(const Duration(seconds: 8));
    await tester.pump(const Duration(milliseconds: 16));
    expect(hudClock(tester), '08:10');
    expect(find.text('Günü bitir'), findsNothing, reason: 'the day cannot end before 20:00');

    for (var i = 0; i < 80; i++) {
      await tester.pump(Duration(seconds: Tuning.secondsPerClockStep));
    }
    expect(hudClock(tester), '20:00');
    expect(shop.acceptsCustomers, isFalse);
    expect(find.text('Günü bitir'), findsOneWidget);
    expect(find.text('Dükkân kapandı. Günü bitirebilirsin.'), findsOneWidget);
    expect(store.load(content), isNull, reason: 'nothing is saved during the day');

    final cost = shop.ingredientCostToday;
    await tapKey(tester, 'register'); // Günü bitir
    expect(find.byKey(const ValueKey('summaryTitle')), findsOneWidget);
    expect(find.text('1. günün özeti'), findsOneWidget);
    expect(find.text('Kusursuz: 2'), findsOneWidget);
    expect(find.text('−${formatCents(cost)}'), findsOneWidget);
    expect(find.text('İlerleme kaydedildi.'), findsOneWidget);

    final saved = store.load(content)!;
    expect(saved.day, 2);
    expect(saved.money, shop.money);
    expect(saved.customersServed, 2);
    expect(hudClock(tester), '08:00');

    await tapKey(tester, 'copyCode');
    expect(clipboard, startsWith('TD1.'));
    expect(SaveCodec.decode(clipboard!, content).day, 2);
    expect(find.text('Kayıt kodu kopyalandı'), findsOneWidget);

    await tapKey(tester, 'newDay');
    expect(find.byKey(const ValueKey('summaryTitle')), findsNothing);
    expect(find.text('Başla'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5)); // let the snackbar go
  });

  testWidgets('the code opens the same progress in another browser', (tester) async {
    // browser A: one day played
    SharedPreferences.setMockInitialValues({'td.pref.tutorialAsked': true});
    final a = Shop.fromSave(content, SaveData.fresh(content), rng: Random(5))..open();
    a.money += 4321;
    a.xp = 340;
    a.friendship['tuna'] = 12;
    a.tick(10000);
    a.endDay();
    final code = SaveCodec.encode(a.toSave());

    // browser B: a fresh game, different storage
    final storeB = await SaveStore.open();
    final c = await start(tester, storeB);
    expect(c.read(gameProvider).shop.day, 1);

    await tapKey(tester, 'menuButton');
    await tester.enterText(find.byKey(const ValueKey('codeField')), code);
    await tapKey(tester, 'loadCode');
    expect(find.text('Kayıt yüklensin mi?'), findsOneWidget, reason: 'asks before replacing');
    expect(find.textContaining('Gün 2, ${formatCents(a.money)}'), findsOneWidget);
    await tapKey(tester, 'confirmYes');
    await frames(tester, 10);

    final shop = c.read(gameProvider).shop;
    expect(shop.day, 2);
    expect(shop.money, a.money);
    expect(shop.xp, 340);
    expect(shop.friendship['tuna'], 12);
    expect(hudMoney(tester), formatCents(a.money));
    expect(jsonEncode(storeB.load(content)!.toJson()), jsonEncode(a.toSave().toJson()), reason: 'it becomes the saved game');
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('a broken code shows an error and leaves the save alone', (tester) async {
    SharedPreferences.setMockInitialValues({'td.pref.tutorialAsked': true});
    final store = await SaveStore.open();
    final existing = Shop.fromSave(content, SaveData.fresh(content), rng: Random(1))
      ..money = 55500
      ..day = 4;
    await store.save(existing.toSave());
    final before = jsonEncode(store.load(content)!.toJson());

    final c = await start(tester, store);
    expect(c.read(gameProvider).shop.money, 55500);
    final good = SaveCodec.encode(SaveData.fresh(content));

    await tapKey(tester, 'menuButton');
    for (final broken in ['merhaba', 'TD1.abc.12345678', '${good.substring(0, good.length - 1)}${good.endsWith('0') ? '1' : '0'}']) {
      await tester.enterText(find.byKey(const ValueKey('codeField')), broken);
      await tapKey(tester, 'loadCode');
      expect(find.textContaining('Bu kod okunamadı'), findsOneWidget, reason: broken);
      expect(find.text('Kayıt yüklensin mi?'), findsNothing);
      expect(jsonEncode(store.load(content)!.toJson()), before);
      expect(c.read(gameProvider).shop.money, 55500);
    }

    // a good code, but the player says no
    await tester.enterText(find.byKey(const ValueKey('codeField')), good);
    await tapKey(tester, 'loadCode');
    await tapKey(tester, 'confirmNo');
    expect(jsonEncode(store.load(content)!.toJson()), before);
    expect(c.read(gameProvider).shop.day, 4);
  });

  testWidgets('leaving in the middle of a day starts that day again', (tester) async {
    SharedPreferences.setMockInitialValues({'td.pref.tutorialAsked': true});
    final store = await SaveStore.open();
    var c = await start(tester, store);
    final startMoney = c.read(gameProvider).shop.money;

    await tapKey(tester, 'register');
    await serve(tester, c);
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(seconds: 8));
    }
    expect(c.read(gameProvider).shop.money, greaterThan(startMoney));
    expect(hudClock(tester), isNot('08:00'));

    // the tab is closed and opened again
    c = await start(tester, store, seed: 2);
    final shop = c.read(gameProvider).shop;
    expect(shop.day, 1);
    expect(shop.money, startMoney);
    expect(shop.phase, ShopPhase.closed);
    expect(hudClock(tester), '08:00');
  });

  testWidgets('the change setting is remembered, but is not progress', (tester) async {
    SharedPreferences.setMockInitialValues({'td.pref.tutorialAsked': true});
    final store = await SaveStore.open();
    var c = await start(tester, store);
    await tapKey(tester, 'menuButton');
    await tapKey(tester, 'difficulty_hard');
    expect(store.changeDifficulty, ChangeDifficulty.hard);
    await tapKey(tester, 'settingsContinue');

    c = await start(tester, store);
    expect(c.read(gameProvider).shop.difficulty, ChangeDifficulty.hard);
    expect(c.read(gameProvider.notifier).savedProgress.toJson().containsKey('difficulty'), isFalse);
  });

  testWidgets('new game asks first, then starts over', (tester) async {
    SharedPreferences.setMockInitialValues({'td.pref.tutorialAsked': true});
    final store = await SaveStore.open();
    final old = Shop.fromSave(content, SaveData.fresh(content), rng: Random(1))..day = 9;
    await store.save(old.toSave());
    final c = await start(tester, store);
    expect(c.read(gameProvider).shop.day, 9);

    await tapKey(tester, 'menuButton');
    await tapKey(tester, 'newGame');
    expect(find.text('Yeni oyuna başlansın mı?'), findsOneWidget);
    await tapKey(tester, 'confirmYes');
    await frames(tester, 10);
    expect(c.read(gameProvider).shop.day, 1);
    expect(c.read(gameProvider).shop.money, content.startMoney);
    expect(store.load(content)!.day, 1);
  });
}
