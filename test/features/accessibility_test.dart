import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tatli_duragi/app/app.dart';
import 'package:tatli_duragi/data/save_store.dart';
import 'package:tatli_duragi/domain/save_data.dart';
import 'package:tatli_duragi/features/tutorial/tutorial_state.dart';
import 'package:tatli_duragi/state/game_state.dart';
import 'package:tatli_duragi/state/providers.dart';

import '../helpers.dart';

/// Section 16 on every screen: text at least 18 px and touch targets at
/// least 48x48 on the 1280x720 stage.
void main() {
  final content = loadContent();

  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (_) async => null);
  });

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

  /// Smallest font size of every piece of text on screen.
  void checkText(WidgetTester tester, String where) {
    final small = <String>[];
    for (final p in tester.allRenderObjects.whereType<RenderParagraph>()) {
      final text = p.text.toPlainText().trim();
      if (text.isEmpty || !p.attached || !p.hasSize || p.size.isEmpty) continue;
      var min = double.infinity;
      p.text.visitChildren((span) {
        final size = span.style?.fontSize;
        if (size != null && size < min) min = size;
        return true;
      });
      if (min < 18) small.add('"$text" ${min.toStringAsFixed(0)}px');
    }
    expect(small, isEmpty, reason: 'text under 18 px on $where');
  }

  Future<void> check(WidgetTester tester, String where) async {
    checkText(tester, where);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline), reason: where);
  }

  for (final lang in ['tr', 'en']) {
    testWidgets('every screen meets section 16 ($lang)', (tester) async {
      tester.view.physicalSize = const Size(1280, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({'td.pref.tutorialAsked': true});
      final store = await SaveStore.open();
      final base = SaveData.fresh(content);
      await store.save(SaveData(
        day: 3, money: 50000, xp: 0, streak: 0,
        friendship: {for (final id in content.customers.keys) id: 100},
        ownedIngredients: base.ownedIngredients, ownedBoxes: base.ownedBoxes, menu: base.menu,
        ownedFurniture: base.ownedFurniture, furnitureInUse: base.furnitureInUse,
        metCustomers: content.customers.keys.toSet(),
      ));
      final c = ProviderContainer(overrides: [
        contentProvider.overrideWithValue(content),
        rngProvider.overrideWithValue(Random(4)),
        saveStoreProvider.overrideWithValue(store),
      ]);
      addTearDown(c.dispose);
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(UncontrolledProviderScope(container: c, child: TatliDuragiApp(locale: Locale(lang))));
      await frames(tester);
      await check(tester, 'counter (closed)');

      await tapKey(tester, 'menuButton');
      await check(tester, 'menu');
      await tapKey(tester, 'settingsContinue');

      await tapKey(tester, 'bookButton');
      for (final tab in ['book_menu', 'book_customers', 'book_gifts', 'book_info']) {
        await tapKey(tester, tab);
        await check(tester, tab);
      }
      await tapKey(tester, 'bookClose');

      await tapKey(tester, 'cargoBike');
      await tapKey(tester, 'store_pastry');
      await check(tester, 'pastry shop');
      await tapKey(tester, 'goCounter');

      await tapKey(tester, 'register');
      await check(tester, 'order');
      await tapKey(tester, 'acceptOrder');
      await tapKey(tester, 'goKitchen');
      await tapKey(tester, 'base_cupcake');
      for (final tab in ['tab_doughCream', 'tab_decor', 'tab_strokes']) {
        await tapKey(tester, tab);
        await check(tester, 'kitchen $tab');
      }
      await tapKey(tester, 'toFridge');
      await check(tester, 'boxing');
      await tapKey(tester, 'goCounter');

      c.read(tutorialProvider.notifier).skip();
      handle.dispose();
    });
  }
}
