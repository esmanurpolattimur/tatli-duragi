import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:tatli_duragi/domain/boxing.dart';
import 'package:tatli_duragi/domain/change.dart';
import 'package:tatli_duragi/domain/models.dart';
import 'package:tatli_duragi/domain/order_generation.dart';
import 'package:tatli_duragi/domain/shop.dart';

import '../helpers.dart';

void main() {
  final content = loadContent();

  // 2,00 + 2,00 + 0,50 = 4,50 -> price 9,00 (the 16,45 example)
  const target = Dessert(
    type: DessertType.eclair,
    doughId: 'eclair_dough_vanilla',
    creamId: 'eclair_glaze_white',
    decors: [PlacedDecor(id: 'decor_cherry', x: .5, y: .45)],
  );
  const exactOrder = Order(
    customerId: 'kerem',
    type: OrderType.exact,
    lines: [OrderLine(type: DessertType.eclair, quantity: 1, target: target)],
    boxColor: null,
    patienceSeconds: 120,
  );

  Shop ready({int seed = 1, ChangeDifficulty d = ChangeDifficulty.normal, Order order = exactOrder}) {
    final s = Shop(content, rng: Random(seed), money: 9000)
      ..difficulty = d
      ..open()
      ..serve(order)
      ..accept();
    return s;
  }

  void boxIt(Shop s, List<Dessert> ds, {String color = 'pink', int size = 2}) {
    expect(s.chooseBox(color, size), isTrue);
    for (final d in ds) {
      expect(s.putInBox(d), BoxResult.ok);
    }
    expect(s.closeBox(), BoxResult.ok);
  }

  group('boxing (section 6)', () {
    test('an eclair takes 2 spaces, a cupcake 1; what does not fit stays out', () {
      const cup = Dessert(type: DessertType.cupcake, doughId: 'cupcake_dough_vanilla', creamId: 'cupcake_cream_vanilla');
      var b = const GiftBox(color: 'pink', size: 3);
      BoxResult r;
      (b, r) = b.add(content, target);
      expect(r, BoxResult.ok);
      (b, r) = b.add(content, target);
      expect(r, BoxResult.noRoom);
      (b, r) = b.add(content, cup);
      expect(r, BoxResult.ok);
      expect(b.free(content), 0);
      expect(b.resize(content, 2).size, 3, reason: 'cannot shrink below contents');
    });

    test('closing with missing desserts warns once, then closes', () {
      var b = const GiftBox(color: 'blue', size: 2);
      BoxResult r;
      (b, r) = b.close(1);
      expect(r, BoxResult.missingWarned);
      expect(b.closed, isFalse);
      (b, r) = b.close(1);
      expect(r, BoxResult.ok);
      expect(b.closed, isTrue);
      expect(b.add(content, target).$2, BoxResult.closed);
    });

    test('only owned colours can be chosen', () {
      final s = ready();
      expect(s.chooseBox('lavender', 1), isFalse);
      expect(s.chooseBox('pink', 1), isTrue);
      expect(s.chooseBox('blue', 2), isTrue);
      expect(s.box!.color, 'blue');
    });

    test('smallest box for the space', () {
      expect(boxSizeFor(1), 1);
      expect(boxSizeFor(2), 2);
      expect(boxSizeFor(3), 3);
    });
  });

  group('order loop', () {
    test('patience runs only while cooking', () {
      final s = Shop(content, rng: Random(1))
        ..open()
        ..serve(exactOrder);
      s.tick(30);
      expect(s.patienceLeft, 1);
      s.accept();
      s.tick(30);
      expect(s.patienceLeft, closeTo(.75, 1e-9));
      s.tick(10, frozen: true);
      expect(s.patienceLeft, closeTo(.75, 1e-9));
    });

    test('perfect EXACT paid by card brings 16,45', () {
      final s = ready();
      boxIt(s, [target]);
      s.handOver(forceMethod: PaymentMethod.card);
      expect(s.phase, ShopPhase.paying);
      expect(s.tapCard(), isTrue);
      expect(s.settlement!.total, 1645);
      expect(s.money, 9000 + 1645);
      expect(s.xp, 100);
      expect(s.friendship['kerem'], 5);
      expect(s.streak, 1);
      expect(s.ingredientCostToday, 450);
      expect(s.phase, ShopPhase.feedback);
      s.farewell();
      expect(s.phase, ShopPhase.waiting);
      expect(s.endDay(), isNull, reason: 'the day ends only after 20:00');
      s.tick(10000); // to closing time
      expect(s.endDay()!.ingredientCost, 450);
      expect(s.money, 9000 + 1645 - 450);
      expect(s.day, 2);
    });

    test('cash with exact change keeps the tip', () {
      final s = ready();
      boxIt(s, [target]);
      s.handOver(forceMethod: PaymentMethod.cash);
      final change = s.cashPaid! - 900;
      expect(change % 50, 0);
      final a = s.giveChange(makeChange(change));
      expect(a.correct, isTrue);
      expect(s.settlement!.tip, 270);
      expect(s.money, 9000 + 1645);
    });

    test('cash over-paid: no tip and the extra leaves the till', () {
      final s = ready();
      boxIt(s, [target]);
      s.handOver(forceMethod: PaymentMethod.cash);
      final change = s.cashPaid! - 900;
      s.giveChange([...makeChange(change), 100]);
      expect(s.settlement!.changeCorrect, isFalse);
      expect(s.settlement!.tip, 0);
      expect(s.settlement!.lostToOverpay, 100);
      expect(s.money, 9000 + 900 - 100 + 225 + 250);
    });

    test('cash short: one warning, a fix keeps the tip', () {
      final s = ready();
      boxIt(s, [target]);
      s.handOver(forceMethod: PaymentMethod.cash);
      final change = s.cashPaid! - 900;
      expect(s.giveChange(const []).outcome, change == 0 ? ChangeOutcome.exact : ChangeOutcome.shortWarned);
      expect(s.phase, ShopPhase.paying);
      s.giveChange(makeChange(change));
      expect(s.settlement!.tip, 270);
    });

    test('cash short twice: no tip, till keeps only the price', () {
      final s = ready();
      boxIt(s, [target]);
      s.handOver(forceMethod: PaymentMethod.cash);
      s.giveChange(const []);
      s.giveChange(const []);
      expect(s.settlement!.tip, 0);
      expect(s.money, 9000 + 900 + 225 + 250);
    });

    test('"saymak istemiyorum": cash settles at once with the tip', () {
      final s = ready(d: ChangeDifficulty.auto);
      boxIt(s, [target]);
      s.handOver(forceMethod: PaymentMethod.cash);
      expect(s.phase, ShopPhase.feedback);
      expect(s.settlement!.tip, 270);
    });

    test('each difficulty asks for change in its own step', () {
      for (final (d, step) in [(ChangeDifficulty.easy, 100), (ChangeDifficulty.normal, 50), (ChangeDifficulty.hard, 5)]) {
        for (var seed = 0; seed < 200; seed++) {
          final s = ready(seed: seed, d: d);
          boxIt(s, [target]);
          s.handOver(forceMethod: PaymentMethod.cash);
          expect((s.cashPaid! - 900) % step, 0);
          expect(s.giveChange(makeChange(s.cashPaid! - 900)).correct, isTrue);
        }
      }
    });

    test('wrong box colour and missing piece make a good order', () {
      const order = Order(
        customerId: 'nehir',
        type: OrderType.exact,
        lines: [OrderLine(type: DessertType.eclair, quantity: 1, target: target)],
        boxColor: 'blue',
        patienceSeconds: 120,
      );
      final s = ready(order: order);
      boxIt(s, [target], color: 'pink');
      final e = s.handOver(forceMethod: PaymentMethod.card);
      expect(e.result, OrderResult.good);
      s.tapCard();
      expect(s.streak, 0);
    });

    test('slow service is not perfect', () {
      final s = ready();
      s.tick(70); // 120 s patience -> 42 % left
      boxIt(s, [target]);
      expect(s.handOver(forceMethod: PaymentMethod.card).result, OrderResult.good);
    });

    test('an empty box is spoiled and costs nothing to pay', () {
      final s = ready();
      expect(s.chooseBox('pink', 2), isTrue);
      expect(s.closeBox(), BoxResult.missingWarned);
      expect(s.closeBox(), BoxResult.ok);
      final e = s.handOver();
      expect(e.result, OrderResult.spoiled);
      expect(s.phase, ShopPhase.feedback);
      expect(s.money, 9000);
    });

    test('100 random customers can all be served perfectly with their own targets', () {
      final rng = Random(9);
      final s = Shop(content, rng: rng, money: 9000, day: 5)..open();
      final gen = OrderGenerator(content, Random(0));
      for (var i = 0; i < 100; i++) {
        final o = s.nextCustomer(ownedIngredients: content.startingIngredientIds, menu: content.recipes);
        s.accept();
        final ds = <Dessert>[
          for (final l in o.lines)
            for (var q = 0; q < l.quantity; q++)
              l.target ?? gen.creativeSolution(content.startingIngredientIds, l)!, // creative: any valid answer
        ];
        final space = ds.fold(0, (a, d) => a + content.spaceOf(d.type));
        expect(s.chooseBox(o.boxColor ?? 'pink', boxSizeFor(space)), isTrue);
        for (final d in ds) {
          expect(s.putInBox(d), BoxResult.ok);
        }
        expect(s.closeBox(), BoxResult.ok);
        expect(s.handOver(forceMethod: PaymentMethod.card).result, OrderResult.perfect, reason: '${o.type}');
        s.tapCard();
        s.farewell();
      }
      expect(s.streak, 100);
    });
  });
}

