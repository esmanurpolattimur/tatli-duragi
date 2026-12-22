import 'package:flutter_test/flutter_test.dart';
import 'package:tatli_duragi/domain/decorating.dart';
import 'package:tatli_duragi/domain/dessert_shape.dart';
import 'package:tatli_duragi/domain/kitchen_editor.dart';
import 'package:tatli_duragi/domain/models.dart';
import 'package:tatli_duragi/domain/pricing.dart';

import '../helpers.dart';

void main() {
  final content = loadContent();
  DessertEditor editor() => DessertEditor(content, owned: content.startingIngredientIds);

  // A line across the middle of the cupcake, 0.4 x 360 = 144 px long.
  const across = [(0.3, 0.5), (0.5, 0.5), (0.7, 0.5)];

  group('steps (4.1)', () {
    test('base -> dough -> cream -> decor -> sprinkle -> syrup', () {
      final e = editor();
      expect(e.placeBase(DessertType.cupcake), EditResult.ok);
      expect(e.placeBase(DessertType.eclair), EditResult.grillBusy);
      expect(e.setDough('cupcake_dough_chocolate'), EditResult.ok);
      expect(e.setCream('cupcake_cream_strawberry'), EditResult.ok);
      expect(e.addDecor('decor_cherry', .5, .3), EditResult.ok);
      expect(e.addStroke(const Stroke(id: 'sprinkle_rainbow', points: across, seed: 4)), EditResult.ok);
      expect(e.addStroke(const Stroke(id: 'syrup_chocolate', points: across, seed: 5)), EditResult.ok);
      final d = e.dessert!;
      expect(d.doughId, 'cupcake_dough_chocolate');
      expect(d.creamId, 'cupcake_cream_strawberry');
      expect(d.decorCounts, {'decor_cherry': 1});
      expect(d.strokeIds, {'sprinkle_rainbow', 'syrup_chocolate'});
      // 2,00 + 2,00 + 0,50 + 0,40 + 0,60, each stroke once
      expect(Pricing(content).cost(d), 550);
    });

    test('wrong slot, wrong dessert type and unowned items are refused', () {
      final e = editor()..placeBase(DessertType.cupcake);
      expect(e.setDough('eclair_dough_vanilla'), EditResult.notAllowed);
      expect(e.setCream('cupcake_dough_vanilla'), EditResult.notAllowed);
      expect(e.addDecor('decor_strawberry', .5, .3), EditResult.notAllowed); // shop item
      expect(e.addDecor('syrup_chocolate', .5, .3), EditResult.notAllowed);
    });

    test('nothing can be added without a base', () {
      final e = editor();
      expect(e.setCream('cupcake_cream_vanilla'), EditResult.noDessert);
      expect(e.addDecor('decor_cherry', .5, .3), EditResult.noDessert);
    });
  });

  group('details (4.2)', () {
    test('a decor can be placed at most 12 times', () {
      final e = editor()..placeBase(DessertType.cupcake);
      for (var i = 0; i < 12; i++) {
        expect(e.addDecor('decor_cherry', .5, .4), EditResult.ok);
      }
      expect(e.addDecor('decor_cherry', .5, .4), EditResult.decorLimit);
      expect(e.addDecor('decor_banana', .5, .4), EditResult.ok);
    });

    test('dropped outside the mask, a decor goes back to the shelf', () {
      final e = editor()..placeBase(DessertType.eclair);
      expect(e.addDecor('decor_cherry', .02, .02), EditResult.outsideMask);
      expect(e.dessert!.decors, isEmpty);
      expect(e.canUndo, isTrue); // only the base
    });

    test('a placed decor can be moved, and is removed when dragged off', () {
      final e = editor()..placeBase(DessertType.eclair);
      e.addDecor('decor_cherry', .3, .45);
      e.addDecor('decor_banana', .6, .45);
      expect(e.moveDecor(0, .7, .5), EditResult.ok);
      expect(e.dessert!.decors.last.id, 'decor_cherry');
      expect((e.dessert!.decors.last.x, e.dessert!.decors.last.y), (.7, .5));
      expect(e.decorAt(.7, .5), 1);
      expect(e.moveDecor(1, .5, .95), EditResult.decorRemoved);
      expect(e.dessert!.decorCounts, {'decor_banana': 1});
    });

    test('a stroke shorter than 40 px does not count', () {
      final e = editor()..placeBase(DessertType.cupcake);
      // 0.1 x 360 = 36 px
      expect(e.addStroke(const Stroke(id: 'sprinkle_rainbow', points: [(0.45, 0.5), (0.55, 0.5)])), EditResult.strokeTooShort);
      expect(e.addStroke(const Stroke(id: 'sprinkle_rainbow', points: [(0.44, 0.5), (0.56, 0.5)])), EditResult.ok);
    });

    test('undo keeps at least 30 steps, redo replays them', () {
      final e = editor()..placeBase(DessertType.cupcake);
      for (var i = 0; i < 6; i++) {
        e.addDecor('decor_cherry', .5, .4);
        e.addDecor('decor_banana', .5, .4);
        e.addDecor('decor_orange', .5, .4);
        e.addDecor('decor_blueberry', .5, .4);
        e.addDecor('decor_gummy', .5, .4);
      }
      expect(e.dessert!.decors.length, 30);
      for (var i = 0; i < 30; i++) {
        expect(e.undo(), EditResult.ok);
      }
      expect(e.dessert!.decors, isEmpty);
      for (var i = 0; i < 30; i++) {
        expect(e.redo(), EditResult.ok);
      }
      expect(e.dessert!.decors.length, 30);
      expect(e.redo(), EditResult.nothingToUndo);
    });

    test('a new edit clears redo', () {
      final e = editor()..placeBase(DessertType.cupcake);
      e.addDecor('decor_cherry', .5, .4);
      e.undo();
      expect(e.canRedo, isTrue);
      e.addDecor('decor_banana', .5, .4);
      expect(e.canRedo, isFalse);
    });

    test('the bin can be undone', () {
      final e = editor()..placeBase(DessertType.eclair);
      e.addDecor('decor_cherry', .5, .45);
      expect(e.trash(), EditResult.ok);
      expect(e.dessert, isNull);
      e.undo();
      expect(e.dessert!.decorCounts, {'decor_cherry': 1});
    });
  });

  group('sprinkles and syrup geometry', () {
    test('one grain every 8 px within +-10 px, same seed gives the same grains', () {
      const s = Stroke(id: 'sprinkle_rainbow', points: [(0.1, 0.5), (0.9, 0.5)], seed: 123);
      final a = sprinklePieces(s), b = sprinklePieces(s);
      // 0.8 x 360 = 288 px -> 36 steps of 8 px (+1 for the first grain, minus float rounding)
      expect(a.length, inInclusiveRange(36, 37));
      for (var i = 0; i < a.length; i++) {
        expect((a[i].x, a[i].y, a[i].angle, a[i].variant), (b[i].x, b[i].y, b[i].angle, b[i].variant));
        expect((a[i].y - .5).abs() * DessertGeometry.canvasPx, lessThanOrEqualTo(10.0001));
      }
      const other = Stroke(id: 'sprinkle_rainbow', points: [(0.1, 0.5), (0.9, 0.5)], seed: 124);
      expect(sprinklePieces(other).first.x, isNot(a.first.x));
    });

    test('smoothing keeps the end points', () {
      final p = smoothPath(const [(0, 0), (1, 0), (1, 1)]);
      expect(p.first, (0, 0));
      expect(p.last, (1, 1));
      expect(p.length, greaterThan(3));
    });

    test('mask: cupcake cream and wrapper are inside, corners are not', () {
      expect(partAt(DessertType.cupcake, .5, .3), DessertPart.cream);
      expect(partAt(DessertType.cupcake, .5, .8), DessertPart.dough);
      expect(partAt(DessertType.cupcake, .05, .05), isNull);
      expect(partAt(DessertType.eclair, .5, .45), DessertPart.cream);
      expect(partAt(DessertType.eclair, .5, .65), DessertPart.dough);
    });
  });
}
