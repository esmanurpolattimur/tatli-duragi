import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:tatli_duragi/data/save_codec.dart';
import 'package:tatli_duragi/domain/boxing.dart';
import 'package:tatli_duragi/domain/kitchen_editor.dart';
import 'package:tatli_duragi/domain/market.dart';
import 'package:tatli_duragi/domain/models.dart';
import 'package:tatli_duragi/domain/order_generation.dart';
import 'package:tatli_duragi/domain/recipe_book.dart';
import 'package:tatli_duragi/domain/save_data.dart';
import 'package:tatli_duragi/domain/shop.dart';

import '../helpers.dart';

/// Stage 5: recipes, book, shop street, levels, furniture.
void main() {
  final content = loadContent();
  Shop fresh({int money = 9000, int xp = 0}) => Shop.fromSave(content, SaveData.fresh(content), rng: Random(1))
    ..money = money
    ..xp = xp;

  const fancyEclair = Dessert(
    type: DessertType.eclair,
    doughId: 'eclair_dough_vanilla',
    creamId: 'eclair_cream_blueberry',
    decors: [PlacedDecor(id: 'decor_cherry', x: .3, y: .45), PlacedDecor(id: 'decor_cherry', x: .5, y: .45), PlacedDecor(id: 'decor_orange', x: .7, y: .45)],
    strokes: [Stroke(id: 'syrup_chocolate', points: [(.2, .5), (.8, .5)], seed: 1)],
  );

  group('furniture content', () {
    test('ten categories in shop order, each with a free starting piece', () {
      expect(content.furnitureCategories, ['wallpaper', 'kitchen_tile', 'tables', 'awning', 'counter', 'cloth', 'card_reader', 'till', 'garland', 'menu_stand']);
      expect(content.startingFurnitureInUse.length, 10);
      for (final f in content.furniture.values.where((f) => f.category == 'wallpaper' && f.price > 0)) {
        expect(f.price, 15000, reason: 'wallpapers cost 150,00 [G]');
      }
      for (final f in content.furniture.values.where((f) => f.category != 'wallpaper' && f.price > 0)) {
        expect(f.price, inInclusiveRange(15000, 40000), reason: f.id);
      }
    });
  });

  group('shop street (section 3.5)', () {
    test('a level 1 player buys caramel syrup: money goes, the cupboard has it at once', () {
      final s = fresh(money: 20000);
      expect(s.statusOf(ItemKind.ingredient, 'syrup_caramel'), ItemStatus.forSale);
      expect(s.buy(ItemKind.ingredient, 'syrup_caramel'), BuyResult.ok);
      expect(s.money, 10000, reason: 'caramel syrup costs 100,00 [G]');
      expect(s.statusOf(ItemKind.ingredient, 'syrup_caramel'), ItemStatus.owned);
      final editor = DessertEditor(content, owned: s.ownedIngredients);
      expect(editor.ownedFor(DessertType.eclair, Slot.syrup).map((i) => i.id), contains('syrup_caramel'));
    });

    test('levels make things buyable, they do not hand them out', () {
      final s = fresh(money: 100000);
      expect(s.statusOf(ItemKind.ingredient, 'decor_strawberry'), ItemStatus.locked);
      expect(s.buy(ItemKind.ingredient, 'decor_strawberry'), BuyResult.levelLocked);
      s.xp = 500; // level 2
      expect(s.ownedIngredients, isNot(contains('decor_strawberry')));
      expect(s.statusOf(ItemKind.ingredient, 'decor_strawberry'), ItemStatus.forSale);
      expect(s.buy(ItemKind.ingredient, 'decor_strawberry'), BuyResult.ok);
    });

    test('refusals change nothing', () {
      final s = fresh(money: 5000);
      expect(s.buy(ItemKind.ingredient, 'syrup_caramel'), BuyResult.notEnoughMoney);
      expect(s.buy(ItemKind.ingredient, 'eclair_dough_vanilla'), BuyResult.alreadyOwned);
      expect(s.buy(ItemKind.box, 'nope'), BuyResult.unknown);
      expect(s.money, 5000);
      s
        ..money = 50000
        ..open();
      expect(s.buy(ItemKind.ingredient, 'syrup_caramel'), BuyResult.shopOpen, reason: 'the bike is only there while the shop is closed');
      expect(s.money, 50000);
    });

    test('a bought box colour can be used in the next order', () {
      final s = fresh(money: 100000, xp: 4200); // level 5
      expect(s.buy(ItemKind.box, 'white'), BuyResult.ok);
      s
        ..open()
        ..serve(const Order(customerId: 'tuna', type: OrderType.menu, lines: [OrderLine(type: DessertType.cupcake, quantity: 1, target: Dessert(type: DessertType.cupcake, doughId: 'cupcake_dough_vanilla', creamId: 'cupcake_cream_vanilla'))], boxColor: null, patienceSeconds: 120))
        ..accept();
      expect(s.chooseBox('white', 1), isTrue);
    });

    test('furniture: bought pieces are owned, used ones are "in use"', () {
      final s = fresh(money: 50000);
      expect(s.statusOf(ItemKind.furniture, 'awning_peach'), ItemStatus.inUse);
      expect(s.statusOf(ItemKind.furniture, 'awning_mint'), ItemStatus.forSale);
      expect(s.useFurniture('awning_mint'), isFalse, reason: 'not owned yet');
      expect(s.buy(ItemKind.furniture, 'awning_mint'), BuyResult.ok);
      expect(s.statusOf(ItemKind.furniture, 'awning_mint'), ItemStatus.owned);
      expect(s.useFurniture('awning_mint'), isTrue);
      expect(s.statusOf(ItemKind.furniture, 'awning_mint'), ItemStatus.inUse);
      expect(s.statusOf(ItemKind.furniture, 'awning_peach'), ItemStatus.owned);
      expect(s.furnitureColors('awning'), ['#7FC8A9', '#FFFFFF']);
    });

    test('the level-up window lists what is now buyable', () {
      final s = fresh();
      final ids = s.unlocksAt(2).map((i) => i.id).toSet();
      expect(ids, containsAll(['decor_strawberry', 'sprinkle_chocolate', 'tile_checker']));
      expect(ids, isNot(contains('syrup_caramel')), reason: 'level 1');
      expect(s.unlocksAt(5).map((i) => i.id), containsAll(['white', 'yellow']));
    });

    test('an order that crosses a level threshold raises the level-up once', () {
      final s = fresh(xp: 450)..open();
      final gen = OrderGenerator(content, Random(0));
      final o = s.nextCustomer(ownedIngredients: s.ownedIngredients, menu: s.menu);
      s.accept();
      final ds = [
        for (final l in o.lines)
          for (var q = 0; q < l.quantity; q++) l.target ?? gen.creativeSolution(s.ownedIngredients, l)!,
      ];
      s.chooseBox(o.boxColor ?? 'pink', boxSizeFor(ds.fold(0, (a, d) => a + content.spaceOf(d.type))));
      ds.forEach(s.putInBox);
      s.closeBox();
      s.handOver(forceMethod: PaymentMethod.card);
      s.tapCard();
      expect(s.pendingLevelUp, isNull);
      s.farewell();
      expect(s.level, 2);
      expect(s.pendingLevelUp, 2);
      expect(s.metCustomers, contains(o.customerId));
    });
  });

  group('recipes (sections 3.4, 4.3)', () {
    test('book numbers: price, profit at a perfect order, space, effort, ingredients', () {
      final info = recipeInfo(content, fancyEclair);
      // 200 + 240 + 50 + 50 + 50 + 60
      expect(info.cost, 650);
      expect(info.price, 1300);
      expect(info.profit, 1300 - 650 + 325);
      expect(info.space, 2);
      expect(info.effort, 1 + 2 + 1);
      expect(info.ingredients, {'eclair_dough_vanilla': 1, 'eclair_cream_blueberry': 1, 'decor_cherry': 2, 'decor_orange': 1, 'syrup_chocolate': 1});
      expect(effortOf(content.recipes.first.dessert), 1);
      final busy = Dessert(type: DessertType.cupcake, doughId: 'x', creamId: 'y', decors: [for (var i = 0; i < 12; i++) const PlacedDecor(id: 'decor_cherry', x: .5, y: .5)]);
      expect(effortOf(busy), 6, reason: 'the gauge has six dots');
    });

    test('saving: default number, name rules, ownership', () {
      final s = fresh();
      expect(s.nextRecipeNumber(DessertType.eclair), 2, reason: '"Ekler 2" after Klasik Ekler');
      expect(s.addRecipe(fancyEclair, '   ').$1, RecipeResult.emptyName);
      expect(s.addRecipe(fancyEclair, 'a' * 41).$1, RecipeResult.nameTooLong);
      final (r, recipe) = s.addRecipe(fancyEclair, '  Gece Mavisi  ');
      expect(r, RecipeResult.ok);
      expect(recipe!.name, 'Gece Mavisi');
      expect(s.menu.last.id, 'custom_1');
      expect(s.nextRecipeNumber(DessertType.eclair), 3);
      expect(s.addRecipe(fancyEclair, 'a' * 40).$2!.id, 'custom_2');

      const caramel = Dessert(type: DessertType.cupcake, doughId: 'cupcake_dough_vanilla', creamId: 'cupcake_cream_vanilla', strokes: [Stroke(id: 'syrup_caramel', points: [(.2, .5), (.8, .5)], seed: 1)]);
      expect(s.addRecipe(caramel, 'Karamel').$1, RecipeResult.notOwned);
    });

    test('rename and delete; the menu keeps at least one recipe', () {
      final s = fresh();
      s.addRecipe(fancyEclair, 'Bir');
      expect(s.renameRecipe('custom_1', 'İki'), RecipeResult.ok);
      expect(s.menu.firstWhere((r) => r.id == 'custom_1').name, 'İki');
      expect(s.renameRecipe('custom_1', ''), RecipeResult.emptyName);
      expect(s.renameRecipe('classic_eclair', 'Benim Eklerim'), RecipeResult.ok, reason: 'built-in recipes can be renamed too');
      expect(s.deleteRecipe('custom_1'), RecipeResult.ok);
      expect(s.deleteRecipe('classic_eclair'), RecipeResult.ok);
      expect(s.deleteRecipe('classic_cupcake'), RecipeResult.lastRecipe);
      expect(s.menu.length, 1);
    });

    test('customers order saved recipes from the menu', () {
      final s = fresh()..open();
      s.addRecipe(fancyEclair, 'Gece Mavisi');
      s.deleteRecipe('classic_eclair');
      s.deleteRecipe('classic_cupcake');
      var seen = false;
      for (var i = 0; i < 60 && !seen; i++) {
        final o = s.nextCustomer(ownedIngredients: s.ownedIngredients, menu: s.menu);
        if (o.type == OrderType.menu) {
          expect(o.lines.single.recipeId, 'custom_1');
          expect(jsonEncode(o.lines.single.target!.toJson()), jsonEncode(fancyEclair.toJson()));
          seen = true;
        }
        s
          ..phase = ShopPhase.waiting
          ..order = null;
      }
      expect(seen, isTrue);
    });
  });

  group('save version 2', () {
    test('recipes, furniture and customers met survive the save code', () {
      final s = fresh(money: 60000);
      s.buy(ItemKind.furniture, 'awning_mint');
      s.useFurniture('awning_mint');
      s.buy(ItemKind.ingredient, 'syrup_caramel');
      s.addRecipe(fancyEclair, 'Gece Mavisi');
      s.metCustomers.add('nehir');
      final back = Shop.fromSave(content, SaveCodec.decode(SaveCodec.encode(s.toSave()), content), rng: Random(1));
      expect(back.furnitureInUse['awning'], 'awning_mint');
      expect(back.ownedFurniture, contains('awning_peach'));
      expect(back.ownedIngredients, contains('syrup_caramel'));
      expect(back.menu.last.name, 'Gece Mavisi');
      expect(back.metCustomers, {'nehir'});
      expect(s.toSave().toJson()['saveVersion'], SaveData.currentVersion);
    });

    test('a version 1 save is upgraded: free furniture, met = everyone with friendship', () {
      final v1 = SaveData.fresh(content).toJson()
        ..['saveVersion'] = 1
        ..remove('furniture')
        ..remove('inUse')
        ..remove('met')
        ..['friendship'] = {'nehir': 0, 'tuna': 7, 'safiye': 0, 'aras': 3, 'defne': 0, 'kerem': 0};
      final s = SaveData.fromJson(v1, content);
      expect(s.furnitureInUse, content.startingFurnitureInUse);
      expect(s.ownedFurniture, content.startingFurnitureIds);
      expect(s.metCustomers, {'tuna', 'aras'});
    });

    test('impossible furniture or recipe data is refused', () {
      final good = SaveData.fresh(content).toJson();
      for (final bad in [
        {...good, 'furniture': ['golden_throne']},
        {...good, 'inUse': {'awning': 'awning_mint'}}, // not owned
        {...good, 'inUse': {'awning': 'wall_mint'}}, // wrong category
        {...good, 'met': ['stranger']},
        {
          ...good,
          'menu': [
            {'id': 'x', 'name': 'a' * 41, 'dessert': fancyEclair.toJson()},
          ],
        },
      ]) {
        expect(() => SaveData.fromJson(bad, content), throwsFormatException, reason: '$bad');
      }
    });
  });
}
