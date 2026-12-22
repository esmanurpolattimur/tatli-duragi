import 'dart:io' as io;
import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:tatli_duragi/data/content_parser.dart';
import 'package:tatli_duragi/data/save_codec.dart';
import 'package:tatli_duragi/domain/boxing.dart';
import 'package:tatli_duragi/domain/models.dart';
import 'package:tatli_duragi/domain/order_generation.dart';
import 'package:tatli_duragi/domain/progression.dart';
import 'package:tatli_duragi/domain/save_data.dart';
import 'package:tatli_duragi/domain/shop.dart';

import '../helpers.dart';

/// Stage 6: six customers, tastes, dialogue, friendship scenes, gifts.
void main() {
  final content = loadContent();

  group('dialogue (section 11)', () {
    test('six customers; every line in Turkish and English; the counts asked for', () {
      expect(content.customers.keys, unorderedEquals(['nehir', 'tuna', 'safiye', 'aras', 'defne', 'kerem']));
      expect(content.dialogue.keys, unorderedEquals(content.customers.keys));
      for (final d in content.dialogue.values) {
        for (final t in OrderType.values) {
          expect(d.orderLines[t], hasLength(4), reason: 'order opening, 4 per type');
        }
        for (final r in OrderResult.values) {
          expect(d.reactions[r], hasLength(3), reason: '4 results x 3');
        }
        expect(d.scenes, hasLength(5));
        expect(d.info, hasLength(3));
        final all = [d.intro, ...d.orderLines.values.expand((x) => x), ...d.reactions.values.expand((x) => x), ...d.scenes.values, ...d.info, d.giftName, d.giftDescription];
        expect(all, hasLength(1 + 12 + 12 + 5 + 3 + 2));
        for (final line in all) {
          expect(line.byLanguage['tr'], isNotEmpty);
          expect(line.byLanguage['en'], isNotEmpty);
          expect(line.byLanguage['tr'], isNot(line.byLanguage['en']), reason: 'translated, not copied: ${line.byLanguage['tr']}');
        }
      }
    });

    test('a line missing a language is refused when loading', () {
      final raw = jsonDecode(io.File('assets/data/dialogue.json').readAsStringSync()) as Map<String, Object?>;
      ((raw['customers'] as Map)['tuna'] as Map)['intro'] = {'tr': 'Selam'};
      expect(() => parseDialogue(jsonEncode(raw)), throwsFormatException);
    });

    test('a new customer introduces themselves once; lines vary between orders', () {
      final s = Shop.fromSave(content, SaveData.fresh(content), rng: Random(2))..open();
      final o = s.nextCustomer(ownedIngredients: s.ownedIngredients, menu: s.menu);
      expect(s.introNow, isTrue);
      final first = s.lineVariant;
      s
        ..phase = ShopPhase.waiting
        ..customersServed += 1
        ..serve(o);
      expect(s.introNow, isFalse, reason: 'already met');
      expect(s.lineVariant, isNot(first));
    });
  });

  group('tastes steer orders (section 11)', () {
    test('in 3000 orders nobody is asked to make what they dislike', () {
      final rng = Random(11);
      final gen = OrderGenerator(content, rng);
      final owned = {for (final i in content.ingredients.values) i.id}; // everything, the hardest case
      var likedHits = 0, menuOrExact = 0;
      for (var i = 0; i < 3000; i++) {
        final ctx = GenerationContext(day: 10, level: 7, ownedIngredients: owned, ownedBoxes: content.startingBoxIds, menu: content.recipes);
        final o = gen.generate(ctx);
        final who = content.customers[o.customerId]!;
        for (final l in o.lines) {
          if (l.target != null) {
            final fams = content.familiesOf(l.target!);
            expect(fams.intersection(who.dislikes.toSet()), isEmpty, reason: '${who.id} got ${l.target!.usedIds}');
            menuOrExact++;
            if (fams.any(who.likes.contains)) likedHits++;
          } else {
            expect(l.wanted.toSet().intersection(who.dislikes.toSet()), isEmpty, reason: '${who.id} wants ${l.wanted}');
          }
        }
      }
      expect(likedHits / menuOrExact, greaterThan(.3), reason: 'liked flavours come up often');
    });
  });

  group('friendship milestones (section 10)', () {
    Shop servePerfectTo(String customer, {int friendship = 0}) {
      final s = Shop.fromSave(content, SaveData.fresh(content), rng: Random(1))..open();
      s.friendship[customer] = friendship;
      final target = content.recipes.first.dessert;
      s
        ..serve(Order(customerId: customer, type: OrderType.menu, lines: [OrderLine(type: target.type, quantity: 1, target: target, recipeId: 'classic_eclair')], boxColor: null, patienceSeconds: 120))
        ..accept()
        ..chooseBox('pink', boxSizeFor(2))
        ..putInBox(target)
        ..closeBox()
        ..handOver(forceMethod: PaymentMethod.card)
        ..tapCard();
      return s;
    }

    test('crossing 20 gives the info scene once', () {
      final s = servePerfectTo('tuna', friendship: 18);
      expect(s.friendship['tuna'], greaterThanOrEqualTo(20));
      expect(s.pendingScenes.map((x) => x.unlock), [FriendshipUnlock.info]);
      expect(s.infoUnlocked('tuna'), 1);
    });

    test('60 brings the gift, 100 the special recipe on the menu', () {
      var s = servePerfectTo('aras', friendship: 58);
      expect(s.gifts, {'aras'});
      expect(s.pendingScenes.map((x) => x.unlock), [FriendshipUnlock.info, FriendshipUnlock.taste, FriendshipUnlock.gift]);
      s = servePerfectTo('kerem', friendship: 97);
      expect(s.menu.map((r) => r.id), contains('special_kerem'));
      expect(s.friendship['kerem'], 100);
      final special = s.menu.firstWhere((r) => r.id == 'special_kerem');
      expect(content.familiesOf(special.dessert), contains('Nut'), reason: 'Kerem loves nuts');
    });

    test('a milestone is shown once even if friendship dips and climbs back', () {
      final s = servePerfectTo('defne', friendship: 18);
      s.pendingScenes.clear();
      s.friendship['defne'] = 10;
      s.farewell();
      final o = Order(customerId: 'defne', type: OrderType.menu, lines: [OrderLine(type: DessertType.eclair, quantity: 1, target: content.recipes.first.dessert, recipeId: 'classic_eclair')], boxColor: null, patienceSeconds: 120);
      s.friendship['defne'] = 19;
      s
        ..serve(o)
        ..accept()
        ..chooseBox('pink', 2)
        ..putInBox(content.recipes.first.dessert)
        ..closeBox()
        ..handOver(forceMethod: PaymentMethod.card)
        ..tapCard();
      expect(s.friendship['defne'], greaterThanOrEqualTo(20));
      expect(s.pendingScenes, isEmpty);
    });

    test('every special recipe uses only starting ingredients and the customer\'s liked flavour', () {
      for (final c in content.customers.values) {
        final r = c.specialRecipe!;
        expect(r.dessert.usedIds.every(content.startingIngredientIds.contains), isTrue, reason: c.id);
        expect(content.familiesOf(r.dessert).any(c.likes.contains), isTrue, reason: c.id);
        expect(content.familiesOf(r.dessert).any(c.dislikes.contains), isFalse, reason: c.id);
      }
    });

    test('gifts and scenes survive the save code; version 2 saves are upgraded', () {
      final s = servePerfectTo('aras', friendship: 58);
      final back = SaveCodec.decode(SaveCodec.encode(s.toSave()), content);
      expect(back.gifts, {'aras'});
      expect(back.scenesSeen['aras'], {20, 40, 60});

      final v2 = SaveData.fresh(content).toJson()
        ..['saveVersion'] = 2
        ..remove('gifts')
        ..remove('scenes')
        ..['friendship'] = {'nehir': 65, 'tuna': 25, 'safiye': 0, 'aras': 0, 'defne': 0, 'kerem': 0};
      final up = SaveData.fromJson(v2, content);
      expect(up.scenesSeen['nehir'], {20, 40, 60});
      expect(up.scenesSeen['tuna'], {20});
      expect(up.gifts, {'nehir'}, reason: 'no second gift later');
    });
  });
}
