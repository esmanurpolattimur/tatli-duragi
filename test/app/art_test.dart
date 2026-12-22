import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tatli_duragi/app/art.dart';
import 'package:tatli_duragi/domain/dessert_shape.dart';
import 'package:tatli_duragi/domain/models.dart';
import 'package:tatli_duragi/features/kitchen/dessert_painter.dart';

import '../helpers.dart';

/// Section 15: drawn art for every dough, cream and topping, in the sizes
/// asked for, lying on the shapes the rules use; a missing or broken file
/// falls back to the placeholder without a crash.
void main() {
  final content = loadContent();

  (int, int) pngSize(String path) {
    final d = ByteData.sublistView(File(path).readAsBytesSync());
    return (d.getUint32(16), d.getUint32(20));
  }

  test('every dough, cream and topping has its picture in the right size', () {
    for (final i in content.ingredients.values) {
      switch (i.slot) {
        case Slot.dough || Slot.cream:
          expect(pngSize('assets/art/dessert/${i.id}.png'), (800, 800), reason: i.id);
        case Slot.decor:
          expect(pngSize('assets/art/decor/${i.id}.png'), (256, 256), reason: i.id);
        default:
          break; // sprinkles and syrups are drawn by code (section 15)
      }
    }
  });

  test('every customer has a 900x1100 picture for each mood', () {
    for (final id in content.customers.keys) {
      for (final mood in ['neutral', 'happy', 'sad']) {
        expect(pngSize('assets/art/customer/${id}_$mood.png'), (900, 1100), reason: '$id $mood');
      }
    }
  });

  testWidgets('each layer covers its part of the mask and stays inside it', (tester) async {
    await tester.runAsync(() async {
      const n = 200;
      for (final i in content.ingredients.values.where((i) => i.slot == Slot.dough || i.slot == Slot.cream)) {
        final codec = await ui.instantiateImageCodec(File('assets/art/dessert/${i.id}.png').readAsBytesSync(), targetWidth: n, targetHeight: n);
        final img = (await codec.getNextFrame()).image;
        final px = (await img.toByteData())!;
        final type = i.id.startsWith('eclair') ? DessertType.eclair : DessertType.cupcake;
        final mine = i.slot == Slot.dough ? DessertPart.dough : DessertPart.cream;
        var inside = 0, outside = 0, hit = 0, all = 0;
        for (var y = 0; y < n; y++) {
          for (var x = 0; x < n; x++) {
            final nx = (x + .5) / n, ny = (y + .5) / n;
            final part = partAt(type, nx, ny);
            // near an edge either answer is fine
            const e = .015;
            final edge = [partAt(type, nx - e, ny), partAt(type, nx + e, ny), partAt(type, nx, ny - e), partAt(type, nx, ny + e)].any((p) => p != part);
            if (edge) continue;
            final opaque = px.getUint8((y * n + x) * 4 + 3) > 128;
            if (opaque) part == null ? outside++ : inside++;
            if (part == mine) {
              all++;
              if (opaque) hit++;
            }
          }
        }
        expect(outside / (inside + outside), lessThan(.03), reason: '${i.id} spills outside the mask');
        expect(hit / all, greaterThan(.85), reason: '${i.id} leaves its part empty');
      }
    });
  });

  testWidgets('the catalog loads the bundled art, skips missing or broken files, and paints with it', (tester) async {
    await tester.runAsync(() async {
      final art = ArtCatalog.instance..clear();
      expect(await art.load(rootBundle, 'assets/art/dessert/does_not_exist.png'), isFalse);
      expect(await art.load(_Broken(), 'assets/art/dessert/cupcake_dough_vanilla.png'), isFalse);
      expect(art.dessertLayer('cupcake_dough_vanilla'), isNull);
      await art.loadAll(rootBundle);
      expect(art.dessertLayer('cupcake_dough_chocolate'), isNotNull);
      expect(art.decor('decor_cherry'), isNotNull);
      expect(art.customer('nehir', 'happy'), isNotNull);
      final rec = ui.PictureRecorder();
      paintDessert(ui.Canvas(rec), 360, content, content.recipes.first.dessert.copyWith(decors: const [PlacedDecor(id: 'decor_cherry', x: .5, y: .3)]));
      rec.endRecording();
      art.clear();
    });
  });
}

class _Broken extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async => ByteData.sublistView(Uint8List.fromList([1, 2, 3, 4]));
}
