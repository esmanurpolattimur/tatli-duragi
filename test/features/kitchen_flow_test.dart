import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tatli_duragi/app/app.dart';
import 'package:tatli_duragi/domain/content.dart';
import 'package:tatli_duragi/domain/models.dart';
import 'package:tatli_duragi/features/kitchen/dessert_painter.dart';
import 'package:tatli_duragi/features/kitchen/grill.dart';
import 'package:tatli_duragi/state/game_state.dart';
import 'package:tatli_duragi/state/kitchen_state.dart';
import 'package:tatli_duragi/state/providers.dart';

import '../helpers.dart';

/// Stage 2 acceptance:
///  - a dessert can be made from start to finish with the placeholders
///  - a stored dessert looks the same when it is opened again
void main() {
  final content = loadContent();

  Future<ProviderContainer> pumpGame(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer(overrides: [contentProvider.overrideWithValue(content)]);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const TatliDuragiApp()));
    await tester.pumpAndSettle();
    container.read(gameProvider.notifier).goTo(Room.kitchen);
    await tester.pumpAndSettle();
    return container;
  }

  /// Screen point of a normalised position on the dessert canvas.
  Offset onDessert(WidgetTester tester, double x, double y) {
    final c = tester.getCenter(find.byType(Grill));
    return c + Offset((x - .5) * Grill.canvas, (y - .5) * Grill.canvas);
  }

  Future<void> dragTo(WidgetTester tester, Offset from, List<Offset> path, {Duration hold = Duration.zero}) async {
    final g = await tester.startGesture(from);
    if (hold > Duration.zero) await tester.pump(hold);
    await g.moveBy(const Offset(0, 24));
    await tester.pump();
    for (final p in path) {
      await g.moveTo(p);
      await tester.pump(const Duration(milliseconds: 16));
    }
    await g.up();
    await tester.pumpAndSettle();
  }

  Future<Uint8List> render(Content c, Dessert d) async {
    final rec = ui.PictureRecorder();
    paintDessert(Canvas(rec), 360, c, d);
    final img = await rec.endRecording().toImage(360, 360);
    final bytes = await img.toByteData(format: ui.ImageByteFormat.rawRgba);
    return bytes!.buffer.asUint8List();
  }

  testWidgets('a cupcake is made from start to finish and reopens identical', (tester) async {
    final container = await pumpGame(tester);
    KitchenState st() => container.read(kitchenProvider);

    // 1. drag the cupcake base from the fridge to the grill; the cupboard opens
    await dragTo(tester, tester.getCenter(find.byKey(const ValueKey('base_cupcake'))), [onDessert(tester, .5, .5)]);
    expect(st().dessert?.type, DessertType.cupcake);
    expect(st().cupboardOpen, isTrue);

    // 2. tap the dough, pick chocolate
    await tester.tapAt(onDessert(tester, .5, .78));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('shelf_cupcake_cream_vanilla')), findsNothing, reason: 'only doughs are shown');
    await tester.tap(find.byKey(const ValueKey('shelf_cupcake_dough_chocolate')));
    await tester.pumpAndSettle();

    // 3. tap the cream, pick strawberry
    await tester.tapAt(onDessert(tester, .5, .4));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('shelf_cupcake_cream_strawberry')));
    await tester.pumpAndSettle();
    expect(st().dessert!.doughId, 'cupcake_dough_chocolate');
    expect(st().dessert!.creamId, 'cupcake_cream_strawberry');

    // 4. drag a cherry onto the dessert, and one off it (goes back)
    await tester.tap(find.byKey(const ValueKey('tab_decor')));
    await tester.pumpAndSettle();
    await dragTo(tester, tester.getCenter(find.byKey(const ValueKey('shelf_decor_cherry'))), [onDessert(tester, .5, .32)]);
    await dragTo(tester, tester.getCenter(find.byKey(const ValueKey('shelf_decor_banana'))), [onDessert(tester, .03, .03)]);
    expect(st().dessert!.decorCounts, {'decor_cherry': 1});

    // "pick, then tap" alternative to dragging
    await tester.tap(find.byKey(const ValueKey('shelf_decor_blueberry')));
    await tester.pump();
    await tester.tapAt(onDessert(tester, .4, .45));
    await tester.pumpAndSettle();
    expect(st().dessert!.decorCounts, {'decor_cherry': 1, 'decor_blueberry': 1});
    await tester.tap(find.byKey(const ValueKey('shelf_decor_blueberry'))); // put the selection down
    await tester.pump();

    // 5. sprinkles and syrup spread across the dessert
    await tester.tap(find.byKey(const ValueKey('tab_strokes')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('shelf_sprinkle_rainbow')));
    await tester.pump();
    await dragTo(tester, onDessert(tester, .25, .5), [for (var i = 1; i <= 10; i++) onDessert(tester, .25 + .05 * i, .5 + (i.isEven ? .02 : -.02))]);
    await tester.tap(find.byKey(const ValueKey('shelf_syrup_chocolate')));
    await tester.pump();
    await dragTo(tester, onDessert(tester, .35, .62), [for (var i = 1; i <= 8; i++) onDessert(tester, .35 + .04 * i, .62)]);
    expect(st().dessert!.strokeIds, {'sprinkle_rainbow', 'syrup_chocolate'});

    // 6. undo / redo through the buttons
    await tester.tap(find.byKey(const ValueKey('undo')));
    await tester.pump();
    expect(st().dessert!.strokeIds, {'sprinkle_rainbow'});
    await tester.tap(find.byKey(const ValueKey('redo')));
    await tester.pump();
    expect(st().dessert!.strokeIds, {'sprinkle_rainbow', 'syrup_chocolate'});

    // move the cherry by dragging it on the dessert
    final cherryBefore = st().dessert!.decors.first;
    await dragTo(tester, onDessert(tester, cherryBefore.x, cherryBefore.y), [onDessert(tester, .6, .38)]);
    final moved = st().dessert!.decors.last;
    expect(moved.id, 'decor_cherry');
    expect(moved.x, closeTo(.6, .01));

    // store it, then open it again
    final made = st().dessert!;
    final before = await tester.runAsync(() => render(content, made));
    await tester.tap(find.byKey(const ValueKey('toFridge')));
    await tester.pumpAndSettle();
    expect(st().dessert, isNull);
    expect(st().rack, hasLength(1));
    expect(find.byKey(const ValueKey('rack_0')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('rack_0')));
    await tester.pumpAndSettle();
    final reopened = st().dessert!;
    expect(reopened.toJson(), made.toJson());
    final after = await tester.runAsync(() => render(content, reopened));
    expect(after, before, reason: 'reopened dessert must render pixel-identical');

    // drag the whole dessert to the bin with a long press, then undo it
    await dragTo(tester, onDessert(tester, .5, .8), [tester.getCenter(find.text('Çöp'))], hold: const Duration(milliseconds: 700));
    expect(st().dessert, isNull);
    await tester.tap(find.byKey(const ValueKey('undo')));
    await tester.pump();
    expect(st().dessert!.toJson(), made.toJson());
  });

  testWidgets('every placeholder ingredient draws without errors', (tester) async {
    await tester.runAsync(() async {
      for (final t in DessertType.values) {
        final doughs = content.ingredients.values.where((i) => i.slot == Slot.dough && i.fits(t));
        final creams = content.ingredients.values.where((i) => i.slot == Slot.cream && i.fits(t));
        for (final dgh in doughs) {
          for (final cr in creams) {
            final d = Dessert(
              type: t,
              doughId: dgh.id,
              creamId: cr.id,
              decors: [
                for (final (k, i) in content.ingredients.values.where((i) => i.slot == Slot.decor).indexed)
                  PlacedDecor(id: i.id, x: .25 + .07 * (k % 8), y: .45, rotation: .2 * k),
              ],
              strokes: [
                for (final i in content.ingredients.values.where((i) => i.isStroke))
                  Stroke(id: i.id, points: const [(0.2, 0.5), (0.8, 0.52)], seed: i.id.length),
              ],
            );
            expect((await render(content, d)).length, 360 * 360 * 4);
          }
        }
      }
    });
  });

  testWidgets('English strings load too', (tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer(overrides: [contentProvider.overrideWithValue(content)]);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const TatliDuragiApp(locale: Locale('en'))));
    await tester.pumpAndSettle();
    expect(find.text('Start'), findsOneWidget);
    container.read(gameProvider.notifier).goTo(Room.kitchen);
    await tester.pumpAndSettle();
    expect(find.text('Desserts'), findsOneWidget);
    expect(find.text('Drag a base from the fridge'), findsOneWidget);
  });
}
