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
import 'package:tatli_duragi/domain/money.dart';
import 'package:tatli_duragi/domain/order_generation.dart';
import 'package:tatli_duragi/domain/save_data.dart';
import 'package:tatli_duragi/domain/shop.dart';
import 'package:tatli_duragi/features/counter/counter_screen.dart';
import 'package:tatli_duragi/state/game_state.dart';
import 'package:tatli_duragi/state/kitchen_state.dart';
import 'package:tatli_duragi/state/providers.dart';

import '../helpers.dart';

/// Stage 5 acceptance: "Satın alınan malzeme dolaba, mobilya sahneye hemen
/// yansıyor", plus recipe saving, the book and the level-up window.
void main() {
  final content = loadContent();

  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (_) async => null);
  });

  /// Starts a game from a save with [money] and [xp].
  Future<ProviderContainer> start(WidgetTester tester, {int money = 50000, int xp = 0, Locale locale = const Locale('tr')}) async {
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
      friendship: base.friendship,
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

  String statusText(WidgetTester tester, String id) =>
      tester.widget<Text>(find.descendant(of: find.byKey(ValueKey('status_$id')), matching: find.byType(Text))).data!;

  OutsidePainter outside(WidgetTester tester) =>
      tester.widgetList<CustomPaint>(find.byType(CustomPaint)).map((p) => p.painter).whereType<OutsidePainter>().single;

  testWidgets('a bought ingredient is in the cupboard at once', (tester) async {
    final c = await start(tester);
    await tapKey(tester, 'cargoBike');
    expect(c.read(gameProvider).room, Room.street);

    await tapKey(tester, 'pastry_strokes');
    expect(statusText(tester, 'syrup_caramel'), '100,00', reason: 'the card shows the price');
    expect(statusText(tester, 'syrup_chocolate'), 'Sahip');
    expect(statusText(tester, 'syrup_strawberry'), 'Svy 3');
    await tapKey(tester, 'item_syrup_caramel');
    expect(find.text('Kullanım başı maliyet: 0,60'), findsOneWidget);
    expect(find.text('Karamel'), findsNWidgets(2), reason: 'flavour and family tags');
    await tapKey(tester, 'buyItem');
    expect(statusText(tester, 'syrup_caramel'), 'Sahip');
    expect(tester.widget<Text>(find.byKey(const ValueKey('money'))).data, formatCents(40000));

    // straight to the kitchen through the chalkboard: the syrup is on the shelf
    await tapKey(tester, 'goCounter');
    await tapKey(tester, 'chalkboard');
    expect(c.read(gameProvider).designing, isTrue);
    c.read(kitchenProvider.notifier).placeBase(DessertType.eclair);
    c.read(kitchenProvider.notifier).setCupboardTab(CupboardTab.strokes);
    await frames(tester);
    expect(find.byKey(const ValueKey('shelf_syrup_caramel')), findsOneWidget);
    expect(find.byKey(const ValueKey('shelf_syrup_lemon')), findsNothing, reason: 'not bought');
  });

  testWidgets('bought furniture shows in the scene at once', (tester) async {
    final c = await start(tester);
    expect(outside(tester).look.awning, const Color(0xFFFFB994));
    await tapKey(tester, 'cargoBike');
    await tapKey(tester, 'store_furniture');
    await tapKey(tester, 'cat_awning');
    expect(statusText(tester, 'awning_peach'), 'Kullanımda');
    await tapKey(tester, 'item_awning_mint');
    await tapKey(tester, 'buyItem');
    expect(statusText(tester, 'awning_mint'), 'Kullanımda', reason: 'a bought piece goes up straight away');
    expect(statusText(tester, 'awning_peach'), 'Sahip');

    await tapKey(tester, 'goCounter');
    expect(outside(tester).look.awning, const Color(0xFF7FC8A9));

    // and back to the old one
    await tapKey(tester, 'cargoBike');
    await tapKey(tester, 'store_furniture');
    await tapKey(tester, 'cat_awning');
    await tapKey(tester, 'item_awning_peach');
    await tapKey(tester, 'useItem');
    await tapKey(tester, 'goCounter');
    expect(outside(tester).look.awning, const Color(0xFFFFB994));
    expect(c.read(gameProvider).shop.furnitureInUse['awning'], 'awning_peach');
  });

  testWidgets('the bike only goes shopping while the shop is closed', (tester) async {
    final c = await start(tester);
    await tapKey(tester, 'register'); // Başla
    await tapKey(tester, 'cargoBike');
    expect(c.read(gameProvider).room, Room.counter);
    expect(find.text('Mağaza sokağına yalnızca dükkân kapalıyken gidebilirsin.'), findsOneWidget);
  });

  testWidgets('design a recipe, save it with a name, find it in the book; rename and delete', (tester) async {
    final c = await start(tester);
    await tapKey(tester, 'chalkboard');
    expect(find.byKey(const ValueKey('designTips')), findsOneWidget, reason: 'the tips note takes the slip\'s place');
    expect(find.byKey(const ValueKey('exitDesign')), findsOneWidget);
    expect(find.byKey(const ValueKey('toFridge')), findsNothing);

    final k = c.read(kitchenProvider.notifier);
    k.placeBase(DessertType.eclair);
    k.pickCream('eclair_cream_blueberry');
    k.dropDecor('decor_cherry', .5, .45);
    await frames(tester);
    await tapKey(tester, 'saveRecipe');
    final field = tester.widget<TextField>(find.byKey(const ValueKey('recipeNameField')));
    expect(field.controller!.text, 'Ekler 2', reason: 'default name');
    expect(field.maxLength, 40);
    await tester.enterText(find.byKey(const ValueKey('recipeNameField')), 'Gece Mavisi');
    await tapKey(tester, 'recipeNameSave');
    expect(find.text('"Gece Mavisi" menüye eklendi.'), findsOneWidget);
    expect(c.read(kitchenProvider).dessert, isNull, reason: 'the grill is clear for the next one');
    final menu = c.read(gameProvider).shop.menu;
    expect(menu.last.name, 'Gece Mavisi');

    await tapKey(tester, 'exitDesign');
    expect(c.read(gameProvider).room, Room.counter);
    await tester.pump(const Duration(seconds: 3));

    await tapKey(tester, 'bookButton');
    await tapKey(tester, 'recipe_custom_1');
    expect(tester.widget<Text>(find.byKey(const ValueKey('bookRecipeTitle'))).data, 'Gece Mavisi');
    // 200 + 240 + 50 = 490 cost, 980 price, profit 980 - 490 + 245
    expect(tester.widget<Text>(find.byKey(const ValueKey('bookPrice'))).data, '9,80');
    expect(tester.widget<Text>(find.byKey(const ValueKey('bookProfit'))).data, '7,35');
    expect(tester.widget<Text>(find.byKey(const ValueKey('bookCost'))).data, '4,90');
    expect(find.text('2 yer'), findsOneWidget);

    await tapKey(tester, 'renameRecipe');
    await tester.enterText(find.byKey(const ValueKey('recipeNameField')), 'Mavi Gece');
    await tapKey(tester, 'recipeNameSave');
    expect(tester.widget<Text>(find.byKey(const ValueKey('bookRecipeTitle'))).data, 'Mavi Gece');

    await tapKey(tester, 'bookFilter_cupcake');
    expect(find.byKey(const ValueKey('recipe_custom_1')), findsNothing);
    await tapKey(tester, 'bookFilter_all');
    await tapKey(tester, 'recipe_custom_1');
    await tapKey(tester, 'deleteRecipe');
    await tapKey(tester, 'confirmYes');
    expect(find.byKey(const ValueKey('recipe_custom_1')), findsNothing);
    expect(c.read(gameProvider).shop.menu.length, 2);
  });

  testWidgets('the book stops the clock and shows met customers only', (tester) async {
    final c = await start(tester);
    await tapKey(tester, 'register'); // Başla: the first customer
    final met = c.read(gameProvider).shop.order!.customerId;
    final clock = c.read(gameProvider).shop.clock.minute;
    await tapKey(tester, 'bookButton');
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(seconds: 8));
    }
    expect(c.read(gameProvider).shop.clock.minute, clock, reason: 'time stands still in the book');
    await tapKey(tester, 'book_customers');
    expect(find.text('???'), findsNWidgets(5));
    expect(find.descendant(of: find.byKey(ValueKey('customer_$met')), matching: find.text('Dostluk 0/100')), findsOneWidget);
    await tapKey(tester, 'book_gifts');
    expect(find.text('Henüz hediye yok'), findsOneWidget);
    await tapKey(tester, 'book_info');
    expect(find.text('Bahşiş'), findsOneWidget);
    await tapKey(tester, 'bookClose');
  });

  testWidgets('a level up says what can now be bought', (tester) async {
    final c = await start(tester, xp: 450);
    await tapKey(tester, 'register');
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
    expect(s.phase, ShopPhase.waiting);
    expect(find.byKey(const ValueKey('levelUp')), findsOneWidget);
    expect(find.text('Seviye 2!'), findsOneWidget);
    expect(find.text('Bu ürünleri artık mağazadan satın alabilirsin:'), findsOneWidget);
    expect(find.text('Kareli örtü'), findsOneWidget);
    expect(s.ownedFurniture, isNot(contains('cloth_gingham')), reason: 'buyable, not given');
    await tapKey(tester, 'levelUpOk');
    expect(find.byKey(const ValueKey('levelUp')), findsNothing);
  });

  for (final locale in const [Locale('tr'), Locale('en')]) {
    testWidgets('every shop tab and book page fits (${locale.languageCode})', (tester) async {
      final c = await start(tester, xp: 9500, locale: locale);
      await tapKey(tester, 'cargoBike');
      for (final t in ['pastry_ingredients', 'pastry_decor', 'pastry_strokes', 'pastry_boxes']) {
        await tapKey(tester, t);
      }
      await tapKey(tester, 'pastry_ingredients');
      for (final f in ['filter_cupcake', 'filter_dough', 'filter_cream']) {
        await tapKey(tester, f);
      }
      await tapKey(tester, 'item_cupcake_cream_strawberry');
      await tapKey(tester, 'store_furniture');
      for (final cat in content.furnitureCategories) {
        await tapKey(tester, 'cat_$cat');
        await tapKey(tester, 'item_${content.furniture.values.lastWhere((f) => f.category == cat).id}');
      }
      await tapKey(tester, 'goCounter');
      c.read(gameProvider).shop.metCustomers.addAll(content.customers.keys);
      c.read(gameProvider).shop.friendship.updateAll((_, _) => 60);
      await tapKey(tester, 'bookButton');
      for (final t in ['book_menu', 'book_customers', 'book_gifts', 'book_info']) {
        await tapKey(tester, t);
      }
      expect(tester.takeException(), isNull);
    });
  }
}
