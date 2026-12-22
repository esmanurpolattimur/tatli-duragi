import 'package:flutter_test/flutter_test.dart';
import 'package:tatli_duragi/domain/models.dart';
import 'package:tatli_duragi/domain/scoring.dart';

import '../helpers.dart';

void main() {
  final content = loadContent();
  final scoring = Scoring(content);

  const target = Dessert(
    type: DessertType.cupcake,
    doughId: 'cupcake_dough_chocolate',
    creamId: 'cupcake_cream_strawberry',
    decors: [PlacedDecor(id: 'decor_cherry', x: .5, y: .2), PlacedDecor(id: 'decor_cherry', x: .3, y: .3)],
    strokes: [Stroke(id: 'sprinkle_rainbow')],
  );

  Order order({OrderType type = OrderType.exact, String? box, int qty = 1, String customer = 'safiye'}) => Order(
        customerId: customer,
        type: type,
        lines: [OrderLine(type: DessertType.cupcake, quantity: qty, target: target)],
        boxColor: box,
        patienceSeconds: 120,
      );

  OrderEvaluation eval(List<Dessert> made, {Order? o, String? box = 'pink', double patience = .9, int streak = 0}) =>
      scoring.evaluate(order: o ?? order(), delivered: made, boxColor: box, patienceLeft: patience, streakBefore: streak);

  group('per-dessert penalties', () {
    test('wrong dough and cream cost 30 each', () {
      const d = Dessert(
        type: DessertType.cupcake,
        doughId: 'cupcake_dough_vanilla',
        creamId: 'cupcake_cream_vanilla',
        decors: [PlacedDecor(id: 'decor_cherry', x: 0, y: 0), PlacedDecor(id: 'decor_cherry', x: 0, y: 0)],
        strokes: [Stroke(id: 'sprinkle_rainbow')],
      );
      expect(scoring.scoreAgainstTarget(d, target).score, 40);
    });

    test('each missing or extra decor costs 10; strokes 15', () {
      const d = Dessert(
        type: DessertType.cupcake,
        doughId: 'cupcake_dough_chocolate',
        creamId: 'cupcake_cream_strawberry',
        decors: [PlacedDecor(id: 'decor_cherry', x: 0, y: 0), PlacedDecor(id: 'decor_banana', x: 0, y: 0)],
        strokes: [Stroke(id: 'syrup_chocolate')],
      );
      // cherry -1, banana +1 => -20; rainbow missing, syrup extra => -30
      final s = scoring.scoreAgainstTarget(d, target);
      expect(s.score, 50);
      expect(s.missingDecors, {'decor_cherry': 1});
    });

    test('wrong dessert type scores 0', () {
      const d = Dessert(type: DessertType.eclair, doughId: 'eclair_dough_vanilla', creamId: 'eclair_glaze_dark');
      expect(scoring.scoreAgainstTarget(d, target).score, 0);
    });

    test('creative: missing wanted -40, banned present -50', () {
      const line = OrderLine(type: DessertType.cupcake, quantity: 1, wanted: ['Chocolate'], banned: ['Nut']);
      const good = Dessert(type: DessertType.cupcake, doughId: 'cupcake_dough_chocolate', creamId: 'cupcake_cream_vanilla');
      const noChoc = Dessert(type: DessertType.cupcake, doughId: 'cupcake_dough_vanilla', creamId: 'cupcake_cream_vanilla');
      const nutty = Dessert(
        type: DessertType.cupcake,
        doughId: 'cupcake_dough_vanilla',
        creamId: 'cupcake_cream_vanilla',
        decors: [PlacedDecor(id: 'decor_hazelnut', x: .5, y: .5)],
      );
      expect(scoring.scoreCreative(good, line).score, 100);
      expect(scoring.scoreCreative(noChoc, line).score, 60);
      expect(scoring.scoreCreative(nutty, line).score, 10);
    });
  });

  group('result table', () {
    test('perfect needs 100 and patience over 50 %', () {
      expect(eval([target]).result, OrderResult.perfect);
      expect(eval([target], patience: .5).result, OrderResult.good);
      expect(eval([target], patience: .3).result, OrderResult.ok);
      expect(eval([target], patience: 0).result, OrderResult.spoiled);
    });

    test('good: missing decor is not paid for, 10 % tip, 60 xp, +2 friendship', () {
      const oneCherry = Dessert(
        type: DessertType.cupcake,
        doughId: 'cupcake_dough_chocolate',
        creamId: 'cupcake_cream_strawberry',
        decors: [PlacedDecor(id: 'decor_cherry', x: .5, y: .2)],
        strokes: [Stroke(id: 'sprinkle_rainbow')],
      );
      final e = eval([oneCherry]);
      expect(e.score, 90);
      expect(e.result, OrderResult.good);
      // target price: (200+200+50+50+40) x 2 = 1080; one cherry missing = 100
      expect(e.due, 980);
      expect(e.qualityBonus, 0);
      expect(e.tip(changeCorrect: true), 98);
      expect(e.xp, 60);
      // safiye likes Vanilla (absent), dislikes Citrus (absent)
      expect(e.friendshipDelta, 2);
    });

    test('spoiled pays only ingredient cost', () {
      const bad = Dessert(type: DessertType.cupcake, doughId: 'cupcake_dough_vanilla', creamId: 'cupcake_cream_vanilla');
      final e = eval([bad]);
      expect(e.result, OrderResult.spoiled);
      expect(e.due, 300);
      expect(e.tip(changeCorrect: true), 0);
      expect(e.xp, 10);
      expect(e.friendshipDelta, -3 + 2); // Vanilla liked
    });

    test('wrong box colour costs 10 on the whole order', () {
      final e = eval([target], o: order(box: 'blue'), box: 'pink');
      expect(e.score, 90);
      expect(e.result, OrderResult.good);
    });

    test('missing dessert in a 2-piece order scores 0 for that piece', () {
      final e = eval([target], o: order(qty: 2));
      expect(e.score, 50);
      expect(e.result, OrderResult.ok);
      expect(e.due, 1080);
    });

    test('wrong change removes the tip', () {
      final e = eval([target]);
      expect(e.tip(changeCorrect: false), 0);
      expect(e.income(changeCorrect: false), e.due + e.qualityBonus + e.exactBonus);
    });

    test('streak: +2 % per perfect after the first, capped at +10 %', () {
      expect(eval([target], streak: 0).tipIfChangeCorrect, 324); // 30 % of 1080
      expect(eval([target], streak: 1).tipIfChangeCorrect, 346); // 32 %
      expect(eval([target], streak: 5).tipIfChangeCorrect, 432); // 40 %
      expect(eval([target], streak: 9).tipIfChangeCorrect, 432); // capped
      expect(eval([target], streak: 3).streakAfter, 4);
      expect(eval([target], patience: .4, streak: 3).streakAfter, 0);
    });

    test('liked and disliked families move friendship by 2', () {
      // nehir likes Berry (strawberry cream, cherry) -> +5 +2
      expect(eval([target], o: order(customer: 'nehir')).friendshipDelta, 7);
      // tuna likes Chocolate (dough) but dislikes Candy (rainbow sprinkles) -> +5 +2 -2
      expect(eval([target], o: order(customer: 'tuna')).friendshipDelta, 5);
    });

    test('exact bonus only for perfect EXACT orders', () {
      expect(eval([target]).exactBonus, 250);
      expect(eval([target], o: order(type: OrderType.menu)).exactBonus, 0);
    });
  });
}
