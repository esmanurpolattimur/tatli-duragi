import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tatli_duragi/app/app.dart';
import 'package:tatli_duragi/domain/change.dart';
import 'package:tatli_duragi/domain/models.dart';
import 'package:tatli_duragi/domain/order_generation.dart';
import 'package:tatli_duragi/domain/shop.dart';
import 'package:tatli_duragi/state/game_state.dart';
import 'package:tatli_duragi/state/kitchen_state.dart';
import 'package:tatli_duragi/state/providers.dart';

import '../helpers.dart';

/// Stage 3 acceptance:
///  - all three order types can be played through
///  - all four change settings work
void main() {
  final content = loadContent();

  Future<ProviderContainer> start(WidgetTester tester, {int seed = 1}) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final c = ProviderContainer(overrides: [
      contentProvider.overrideWithValue(content),
      rngProvider.overrideWithValue(Random(seed)),
    ]);
    addTearDown(c.dispose);
    await tester.pumpWidget(const SizedBox()); // drop any previous game
    await tester.pumpWidget(UncontrolledProviderScope(container: c, child: const TatliDuragiApp()));
    await tester.pumpAndSettle();
    return c;
  }

  /// Pumps frames without waiting for the (running) patience ticker to stop.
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

  /// Builds [d] on the grill through the kitchen controls, then puts it on the rack.
  void make(ProviderContainer c, Dessert d) {
    final k = c.read(kitchenProvider.notifier);
    k.placeBase(d.type);
    k.pickDough(d.doughId);
    k.pickCream(d.creamId);
    for (final p in d.decors) {
      // EXACT ignores where decors sit: put them on the cream.
      k.dropDecor(p.id, .5, d.type == DessertType.eclair ? .45 : .4);
    }
    for (final id in d.strokeIds) {
      k.toggleStrokeTool(id);
      k.addStroke(const [(0.3, 0.5), (0.5, 0.52), (0.7, 0.5)]);
    }
    k.storeToRack();
  }

  /// Plays one order through the UI from "Hemen hazırlıyorum!" to "Hoşça kal".
  /// Returns the settlement.
  Future<Settlement> playOrder(WidgetTester tester, ProviderContainer c, {bool wrongChangeFirst = false}) async {
    final shop = c.read(gameProvider).shop;
    final order = shop.order!;
    expect(find.byKey(const ValueKey('acceptOrder')), findsOneWidget);
    await tapKey(tester, 'acceptOrder');
    expect(shop.phase, ShopPhase.cooking);

    await tapKey(tester, 'goKitchen');
    expect(find.byKey(const ValueKey('orderSlip')), findsOneWidget);
    expect(c.read(kitchenProvider).fridgeTab, FridgeTab.desserts, reason: 'each order starts at the bases');

    final gen = OrderGenerator(content, Random(0));
    for (final line in order.lines) {
      for (var q = 0; q < line.quantity; q++) {
        make(c, line.target ?? gen.creativeSolution(c.read(ownedIngredientsProvider), line)!);
      }
    }
    await frames(tester);
    expect(c.read(kitchenProvider).fridgeTab, FridgeTab.boxing);

    // box: right colour, size chosen for the order
    await tapKey(tester, 'tab_boxes');
    await tapKey(tester, 'box_${order.boxColor ?? 'pink'}');
    expect(shop.box, isNotNull);
    for (var guard = 0; c.read(kitchenProvider).rack.isNotEmpty; guard++) {
      expect(guard, lessThan(6), reason: 'rack never emptied');
      await tapKey(tester, 'rack_0');
    }
    expect(shop.box!.items.length, order.dessertCount);
    await tapKey(tester, 'closeLid');
    expect(shop.box!.closed, isTrue);

    await tapKey(tester, 'goCounter');
    await tapKey(tester, 'register'); // Ödeme
    expect(shop.phase, anyOf(ShopPhase.paying, ShopPhase.feedback));

    if (shop.phase == ShopPhase.paying && shop.method == PaymentMethod.card) {
      await tapKey(tester, 'cardReader');
    } else if (shop.phase == ShopPhase.paying) {
      final change = shop.changeSession!.change;
      if (wrongChangeFirst) {
        await tapKey(tester, 'cashConfirm'); // nothing given: the customer warns once
        expect(shop.phase, ShopPhase.paying);
        expect(find.textContaining('eksik'), findsOneWidget);
        // the missing amount is only told on the easy setting
        expect(find.textContaining('eksik! ('), shop.difficulty == ChangeDifficulty.easy ? findsOneWidget : findsNothing);
      }
      for (final piece in makeChange(change)) {
        await tapKey(tester, 'cash_$piece');
      }
      await tapKey(tester, 'cashConfirm');
    }
    expect(shop.phase, ShopPhase.feedback);
    expect(find.byKey(const ValueKey('resultTitle')), findsOneWidget);
    final s = shop.settlement!;
    await tapKey(tester, 'farewell');
    await frames(tester);
    expect(shop.phase, ShopPhase.waiting);
    return s;
  }

  Order fixed(OrderType type) => switch (type) {
        OrderType.menu => Order(
            customerId: 'safiye',
            type: OrderType.menu,
            lines: [OrderLine(type: DessertType.cupcake, quantity: 2, target: content.recipes[1].dessert, recipeId: 'classic_cupcake')],
            boxColor: 'blue',
            patienceSeconds: 165,
          ),
        OrderType.exact => const Order(
            customerId: 'kerem',
            type: OrderType.exact,
            lines: [
              OrderLine(
                type: DessertType.eclair,
                quantity: 1,
                target: Dessert(
                  type: DessertType.eclair,
                  doughId: 'eclair_dough_vanilla',
                  creamId: 'eclair_glaze_white',
                  decors: [PlacedDecor(id: 'decor_cherry', x: .3, y: .45)],
                  strokes: [Stroke(id: 'syrup_chocolate')],
                ),
              ),
            ],
            boxColor: null,
            patienceSeconds: 120,
          ),
        OrderType.creative => const Order(
            customerId: 'tuna',
            type: OrderType.creative,
            lines: [OrderLine(type: DessertType.cupcake, quantity: 3, wanted: ['Chocolate'], banned: ['Nut'])],
            boxColor: null,
            patienceSeconds: 210,
          ),
      };

  for (final type in OrderType.values) {
    testWidgets('${type.name} order is played from greeting to farewell', (tester) async {
      final c = await start(tester);
      expect(find.text('Başla'), findsOneWidget);
      c.read(gameProvider.notifier).serve(fixed(type));
      await frames(tester);
      final money = c.read(gameProvider).shop.money;
      final s = await playOrder(tester, c);
      expect(s.evaluation.result, OrderResult.perfect);
      expect(s.changeCorrect, isTrue);
      expect(c.read(gameProvider).shop.money, money + s.total);
      if (type == OrderType.exact) expect(s.evaluation.exactBonus, 250);
    });
  }

  testWidgets('a shift of generated orders from day 3 covers all three types', (tester) async {
    final c = await start(tester, seed: 11);
    final shop = c.read(gameProvider).shop..day = 3;
    final seen = <OrderType>{};
    await tapKey(tester, 'register'); // Başla
    for (var i = 0; i < 12 && seen.length < 3; i++) {
      if (i > 0) await tapKey(tester, 'register'); // Sıradaki müşteri
      seen.add(shop.order!.type);
      final s = await playOrder(tester, c);
      expect(s.evaluation.result, OrderResult.perfect, reason: '${shop.lastCustomerId}');
    }
    expect(seen, OrderType.values.toSet());
    expect(shop.streak, greaterThanOrEqualTo(3));
  });

  for (final d in ChangeDifficulty.values) {
    testWidgets('change setting "${d.name}" pays correctly in cash', (tester) async {
      // Try seeds until the customer pays cash (60 % of the time).
      for (var seed = 0; seed < 20; seed++) {
        final c = await start(tester, seed: seed);
        await tapKey(tester, 'menuButton');
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.byKey(ValueKey('difficulty_${d.name}')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(ValueKey('difficulty_${d.name}')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('settingsContinue')));
        await tester.pumpAndSettle();
        final shop = c.read(gameProvider).shop;
        expect(shop.difficulty, d);

        c.read(gameProvider.notifier).serve(fixed(OrderType.exact));
        await frames(tester);
        final before = shop.money;
        final s = await playOrder(tester, c, wrongChangeFirst: d != ChangeDifficulty.auto);
        if (s.method != PaymentMethod.cash) continue;

        expect(s.changeCorrect, isTrue);
        // price 10,20 (2,00 + 2,00 + 0,50 + 0,60, x2): 10,20 + 2,55 + 3,06 + 2,50
        expect(s.tip, 306, reason: 'tip kept after a corrected short change');
        expect(shop.money, before + 1831);
        final paid = shop.changeSession!.paid;
        expect((paid - 1020) % changeStep(d), 0, reason: 'change step for $d');
        return;
      }
      fail('no cash customer in 20 seeds');
    });
  }

  testWidgets('easy shows the change to give, normal and hard hide it', (tester) async {
    for (final (d, shown) in [(ChangeDifficulty.easy, true), (ChangeDifficulty.normal, false), (ChangeDifficulty.hard, false)]) {
      for (var seed = 0; seed < 20; seed++) {
        final c = await start(tester, seed: seed);
        final game = c.read(gameProvider.notifier)..setDifficulty(d);
        game.serve(fixed(OrderType.exact));
        game.accept();
        make(c, fixed(OrderType.exact).lines.first.target!);
        game.chooseBox('pink', 2);
        game.rackToBox(0);
        game.closeBox();
        game.register();
        await frames(tester);
        if (c.read(gameProvider).shop.method != PaymentMethod.cash) continue;
        expect(find.text('Verilecek para üstü'), shown ? findsOneWidget : findsNothing, reason: '$d');
        expect(find.text('Tutarı kendin hesapla'), shown ? findsNothing : findsOneWidget, reason: '$d');
        break;
      }
    }
  });

  testWidgets('over-paid change loses the tip and the extra', (tester) async {
    for (var seed = 0; seed < 20; seed++) {
      final c = await start(tester, seed: seed);
      final game = c.read(gameProvider.notifier);
      final shop = c.read(gameProvider).shop;
      game.serve(fixed(OrderType.exact));
      game.accept();
      make(c, fixed(OrderType.exact).lines.first.target!);
      game.chooseBox('pink', 2);
      game.rackToBox(0);
      game.closeBox();
      game.register();
      await frames(tester);
      if (shop.method != PaymentMethod.cash) continue;
      final before = shop.money;
      for (final piece in [...makeChange(shop.changeSession!.change), 100]) {
        await tapKey(tester, 'cash_$piece');
      }
      await tapKey(tester, 'cashConfirm');
      expect(shop.settlement!.changeCorrect, isFalse);
      expect(shop.settlement!.tip, 0);
      expect(shop.money, before + 1020 - 100 + 255 + 250);
      expect(find.text('Para üstü yanlış olduğu için bahşiş yok'), findsOneWidget);
      return;
    }
    fail('no cash customer in 20 seeds');
  });

  testWidgets('patience runs down while cooking and freezes in the menu', (tester) async {
    final c = await start(tester);
    final game = c.read(gameProvider.notifier);
    final shop = c.read(gameProvider).shop;
    game.serve(fixed(OrderType.exact));
    await frames(tester);
    await tapKey(tester, 'acceptOrder');
    await tester.pump(const Duration(seconds: 30));
    await tester.pump(const Duration(milliseconds: 16));
    expect(shop.patienceLeft, lessThan(.99));
    final left = shop.patienceLeft;
    await tapKey(tester, 'menuButton');
    await tester.pump(const Duration(seconds: 20));
    await tester.pump(const Duration(milliseconds: 16));
    expect(shop.patienceLeft, closeTo(left, .02));
  });
}
