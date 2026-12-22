import 'package:flutter_test/flutter_test.dart';
import 'package:tatli_duragi/domain/calendar.dart';
import 'package:tatli_duragi/domain/models.dart';
import 'package:tatli_duragi/domain/money.dart';
import 'package:tatli_duragi/domain/progression.dart';

import '../helpers.dart';

void main() {
  final content = loadContent();

  group('content', () {
    test('reads ingredients, boxes, recipes and customers from JSON', () {
      expect(content.startMoney, 9000);
      expect(content.ingredients.length, 28);
      expect(content.boxes.keys, containsAll(['pink', 'blue', 'lavender']));
      expect(content.spaceOf(DessertType.eclair), 2);
      expect(content.spaceOf(DessertType.cupcake), 1);
      expect(content.recipes.map((r) => r.id), ['classic_eclair', 'classic_cupcake']);
      expect(content.customers.keys, ['nehir', 'tuna', 'safiye', 'aras', 'defne', 'kerem']);
      expect(content.ingredient('syrup_caramel').price, 10000);
    });

    test('dessert JSON round-trips', () {
      const d = Dessert(
        type: DessertType.cupcake,
        doughId: 'cupcake_dough_matcha',
        creamId: 'cupcake_cream_vanilla',
        decors: [PlacedDecor(id: 'decor_mint', x: .25, y: .4, rotation: .3)],
        strokes: [Stroke(id: 'sprinkle_rainbow', points: [(1, 2), (3, 4.5)], seed: 99)],
      );
      final back = Dessert.fromJson(d.toJson());
      expect(back.toJson(), d.toJson());
    });
  });

  group('money', () {
    test('percent rounds each item to the nearest cent', () {
      expect(percentOf(980, 2500), 245);
      expect(percentOf(1080, 3200), 346); // 345,6
      expect(percentOf(5, 5000), 3); // 2,5 rounds up
    });
    test('formats as 16,45', () => expect(formatCents(1645), '16,45'));
  });

  group('calendar', () {
    test('08:00 to 20:00 in 10 minute steps', () {
      var c = const GameClock(day: 1);
      expect(c.hhmm, '08:00');
      for (var i = 0; i < GameClock.stepsPerDay; i++) {
        c = c.step();
      }
      expect(c.hhmm, '20:00');
      expect(c.acceptsCustomers, isFalse);
      expect(GameClock.stepsPerDay, 72);
    });
    test('7-day seasons, 28-day years', () {
      expect(const GameClock(day: 7).season, 0);
      expect(const GameClock(day: 8).season, 1);
      expect(const GameClock(day: 28).season, 3);
      expect(const GameClock(day: 29).year, 2);
      expect(const GameClock(day: 29).season, 0);
    });
  });

  group('progression', () {
    test('levels from XP thresholds', () {
      expect(levelForXp(0), 1);
      expect(levelForXp(499), 1);
      expect(levelForXp(500), 2);
      expect(levelForXp(9500), 7);
      expect(levelForXp(99999), 7);
      expect(xpToNextLevel(1200), 100);
      expect(xpToNextLevel(9500), isNull);
    });
    test('friendship stays in 0-100 and reports unlocks', () {
      expect(applyFriendship(98, 5), 100);
      expect(applyFriendship(2, -3), 0);
      expect(newUnlocks(18, 41), [FriendshipUnlock.info, FriendshipUnlock.taste]);
    });
  });
}
