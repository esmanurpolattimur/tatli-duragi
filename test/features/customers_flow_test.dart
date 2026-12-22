import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tatli_duragi/app/app.dart';
import 'package:tatli_duragi/data/save_store.dart';
import 'package:tatli_duragi/domain/boxing.dart';
import 'package:tatli_duragi/domain/models.dart';
import 'package:tatli_duragi/domain/order_generation.dart';
import 'package:tatli_duragi/domain/progression.dart';
import 'package:tatli_duragi/domain/save_data.dart';
import 'package:tatli_duragi/domain/shop.dart';
import 'package:tatli_duragi/state/game_state.dart';
import 'package:tatli_duragi/state/providers.dart';

import '../helpers.dart';

/// Stage 6 acceptance: "Altı müşteri, tüm diyaloglar Türkçe ve İngilizce":
/// customers speak their own lines, milestones show a scene and fill the book.
void main() {
  final content = loadContent();

  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (_) async => null);
  });

  /// Starts a game from a save with [money] and [xp].
  Future<ProviderContainer> start(WidgetTester tester, {int money = 50000, int xp = 0, Locale locale = const Locale('tr'), Map<String, int>? friendship, Set<String> met = const {}}) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final store = await SaveStore.open();
    final base = SaveData.fresh(content);
    await store.save(SaveData(
      day: 3,
      money: money,
      xp: xp,
      streak: 0,
      friendship: {...base.friendship, ...?friendship},
      metCustomers: met,
      ownedIngredients: base.ownedIngredients,
      ownedBoxes: base.ownedBoxes,
      menu: base.menu,
      ownedFurniture: base.ownedFurniture,
      furnitureInUse: base.furnitureInUse,
    ));
    final c = ProviderContainer(overrides: [
      contentProvider.overrideWithValue(content),
      rngProvider.overrideWithValue(Random(4)),
      saveStoreProvider.overrideWithValue(store),
    ]);
    addTearDown(c.dispose);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(UncontrolledProviderScope(container: c, child: TatliDuragiApp(locale: locale)));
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


  /// Serves the current order perfectly by card and says goodbye.
  Future<void> servePerfect(WidgetTester tester, ProviderContainer c) async {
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
    await frames(tester);
  }

  String textOf(WidgetTester tester, String key) => tester.widget<Text>(find.byKey(ValueKey(key))).data!;

  for (final lang in ['tr', 'en']) {
    testWidgets('a new customer introduces themselves and orders in their own words ($lang)', (tester) async {
      final c = await start(tester, locale: Locale(lang));
      await tapKey(tester, 'register');
      final s = c.read(gameProvider).shop;
      final talk = content.dialogue[s.order!.customerId]!;
      expect(textOf(tester, 'introLine'), talk.intro.of(lang));
      expect(textOf(tester, 'orderLine'), talk.orderLine(s.order!.type, s.lineVariant).of(lang));
      await servePerfect(tester, c);
      final result = s.settlement!.evaluation.result;
      expect(textOf(tester, 'reactionLine'), talk.reaction(result, s.lineVariant).of(lang));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('crossing 60 shows the scenes one after another, then the gift is in the book', (tester) async {
    final c = await start(tester, friendship: {for (final id in content.customers.keys) id: 58}, met: content.customers.keys.toSet());
    await tapKey(tester, 'register');
    final s = c.read(gameProvider).shop;
    final who = s.order!.customerId;
    expect(find.byKey(const ValueKey('introLine')), findsNothing, reason: 'already met');
    await servePerfect(tester, c);
    expect(find.byKey(const ValueKey('friendshipScene')), findsNothing, reason: 'not while they are still talking');
    c.read(gameProvider.notifier).farewell();
    await frames(tester);
    final talk = content.dialogue[who]!;
    for (final u in ['info', 'taste', 'gift']) {
      expect(find.byKey(const ValueKey('friendshipScene')), findsOneWidget, reason: u);
      expect(textOf(tester, 'sceneText'), talk.scenes.entries.firstWhere((e) => e.key.name == u).value.of('tr'));
      await tapKey(tester, 'sceneOk');
    }
    expect(find.byKey(const ValueKey('friendshipScene')), findsNothing);
    await tapKey(tester, 'bookButton');
    await tapKey(tester, 'book_gifts');
    expect(find.byKey(ValueKey('gift_$who')), findsOneWidget);
    expect(find.text(talk.giftName.of('tr')), findsOneWidget);
    await tapKey(tester, 'book_customers');
    await tapKey(tester, 'customer_$who');
    expect(find.byKey(const ValueKey('likes')), findsOneWidget);
    expect(find.byKey(const ValueKey('dislikes')), findsOneWidget);
    expect(find.byKey(const ValueKey('fact_0')), findsOneWidget);
    expect(find.byKey(const ValueKey('fact_1')), findsOneWidget);
    expect(find.byKey(const ValueKey('fact_2')), findsNothing, reason: 'opens at 70');
    expect(tester.takeException(), isNull);
  });

  for (final lang in ['tr', 'en']) {
    testWidgets('every scene and every customer page fits ($lang)', (tester) async {
      final c = await start(tester, locale: Locale(lang), friendship: {for (final id in content.customers.keys) id: 100}, met: content.customers.keys.toSet());
      final s = c.read(gameProvider).shop;
      for (final id in content.customers.keys) {
        for (final u in FriendshipUnlock.values) {
          s.pendingScenes.add(FriendshipScene(id, u));
        }
        s.gifts.add(id);
      }
      c.read(gameProvider.notifier).dismissLevelUp(); // emit
      await frames(tester);
      while (s.pendingScenes.isNotEmpty) {
        expect(find.byKey(const ValueKey('friendshipScene')), findsOneWidget);
        expect(tester.takeException(), isNull, reason: '${s.pendingScenes.first.customerId} ${s.pendingScenes.first.unlock}');
        await tapKey(tester, 'sceneOk');
      }
      await tapKey(tester, 'bookButton');
      await tapKey(tester, 'book_customers');
      for (final id in content.customers.keys) {
        await tapKey(tester, 'customer_$id');
        expect(find.byKey(const ValueKey('fact_2')), findsOneWidget);
        expect(tester.takeException(), isNull, reason: id);
      }
      await tapKey(tester, 'book_gifts');
      expect(find.byKey(const ValueKey('gift_kerem')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
