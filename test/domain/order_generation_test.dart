import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:tatli_duragi/domain/models.dart';
import 'package:tatli_duragi/domain/order_generation.dart';
import 'package:tatli_duragi/domain/rules.dart';
import 'package:tatli_duragi/domain/tuning.dart';

import '../helpers.dart';

void main() {
  final content = loadContent();

  /// A random but plausible save: day, level, and shop purchases allowed by level.
  GenerationContext randomContext(Random rng, {String? last}) {
    final level = 1 + rng.nextInt(Rules.maxLevel);
    final owned = {...content.startingIngredientIds};
    for (final i in content.ingredients.values) {
      if (!i.ownedAtStart && i.level <= level && rng.nextBool()) owned.add(i.id);
    }
    final boxes = {...content.startingBoxIds};
    for (final b in content.boxes.values) {
      if (!b.ownedAtStart && b.level <= level && rng.nextBool()) boxes.add(b.id);
    }
    return GenerationContext(
      day: 1 + rng.nextInt(40),
      level: level,
      ownedIngredients: owned,
      ownedBoxes: boxes,
      menu: content.recipes,
      lastCustomerId: last,
    );
  }

  test('10.000 random orders are all makeable and fit the largest box', () {
    final rng = Random(2026);
    final gen = OrderGenerator(content, rng);
    String? last;
    final types = <OrderType, int>{};
    for (var i = 0; i < 10000; i++) {
      final c = randomContext(rng, last: last);
      final o = gen.generate(c);
      expect(gen.isFeasible(o, c), isTrue, reason: 'order $i infeasible');
      final space = o.lines.fold(0, (a, l) => a + content.spaceOf(l.type) * l.quantity);
      expect(space, lessThanOrEqualTo(Rules.largestBox));
      expect(o.dessertCount, lessThanOrEqualTo(Tuning.maxQuantityForLevel(c.level) * o.lines.length));
      for (final l in o.lines) {
        expect(l.quantity, lessThanOrEqualTo(Tuning.maxQuantityForLevel(c.level)));
      }
      expect(o.customerId, isNot(last));
      expect(o.patienceSeconds, Tuning.patienceBaseSeconds + Tuning.patiencePerExtraDessertSeconds * (o.dessertCount - 1));
      types[o.type] = (types[o.type] ?? 0) + 1;
      last = o.customerId;
    }
    expect(types.keys, containsAll(OrderType.values));
  });

  test('days 1-2 give only MENU and EXACT, about 60/40', () {
    final rng = Random(3);
    final gen = OrderGenerator(content, rng);
    final c = GenerationContext(
      day: 1,
      level: 1,
      ownedIngredients: content.startingIngredientIds,
      ownedBoxes: content.startingBoxIds,
      menu: content.recipes,
    );
    var menu = 0;
    for (var i = 0; i < 5000; i++) {
      final o = gen.generate(c);
      expect(o.type, isNot(OrderType.creative));
      expect(o.dessertCount, 1, reason: 'level 1 orders hold one dessert');
      if (o.type == OrderType.menu) menu++;
    }
    expect(menu / 5000, closeTo(.60, .03));
  });

  test('from day 3 the mix is about 45/25/30', () {
    final rng = Random(4);
    final gen = OrderGenerator(content, rng);
    final c = GenerationContext(
      day: 3,
      level: 3,
      ownedIngredients: content.startingIngredientIds,
      ownedBoxes: content.startingBoxIds,
      menu: content.recipes,
    );
    final n = <OrderType, int>{};
    for (var i = 0; i < 10000; i++) {
      final t = gen.generate(c).type;
      n[t] = (n[t] ?? 0) + 1;
    }
    expect(n[OrderType.menu]! / 10000, closeTo(.45, .03));
    expect(n[OrderType.exact]! / 10000, closeTo(.25, .03));
    expect(n[OrderType.creative]! / 10000, closeTo(.30, .03));
  });

  test('box colour asked about 30 % of the time, always an owned colour', () {
    final rng = Random(5);
    final gen = OrderGenerator(content, rng);
    final c = GenerationContext(
      day: 5,
      level: 5,
      ownedIngredients: content.startingIngredientIds,
      ownedBoxes: content.startingBoxIds,
      menu: content.recipes,
    );
    var asked = 0;
    for (var i = 0; i < 5000; i++) {
      final o = gen.generate(c);
      if (o.boxColor != null) {
        asked++;
        expect(content.startingBoxIds, contains(o.boxColor));
      }
    }
    expect(asked / 5000, closeTo(.30, .03));
  });

  test('creative example: cupcake, something chocolate, no nuts is solvable', () {
    final gen = OrderGenerator(content, Random(1));
    const line = OrderLine(type: DessertType.cupcake, quantity: 3, wanted: ['Chocolate'], banned: ['Nut']);
    final d = gen.creativeSolution(content.startingIngredientIds, line);
    expect(d, isNotNull);
    expect(content.familiesOf(d!), contains('Chocolate'));
    expect(content.familiesOf(d), isNot(contains('Nut')));
  });
}
