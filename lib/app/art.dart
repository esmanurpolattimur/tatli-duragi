import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Section 15: drawn art replaces the placeholder shapes when its file is
/// there. Files live in assets/art (made for this game, see tools/art):
///   `dessert/<ingredient id>.png`: 800x800 dough and cream layers, aligned to
///                                the 0-1 dessert canvas
///   `decor/<ingredient id>.png`: 256x256 toppings, centred
/// A missing or broken file is skipped and the placeholder is drawn instead.
class ArtCatalog {
  ArtCatalog._();
  static final ArtCatalog instance = ArtCatalog._();

  final Map<String, ui.Image> _images = {};

  /// Bumped whenever an image arrives, so painters redraw with it.
  final ValueNotifier<int> revision = ValueNotifier(0);

  ui.Image? dessertLayer(String ingredientId) => _images['dessert/$ingredientId'];
  ui.Image? decor(String ingredientId) => _images['decor/$ingredientId'];

  /// `customer/<id>_<mood>.png`: 900x1100, framed like the placeholder.
  ui.Image? customer(String id, String mood) => _images['customer/${id}_$mood'];
  int get count => _images.length;

  /// Loads every image under assets/art in the background; never throws.
  Future<void> loadAll(AssetBundle bundle) async {
    List<String> keys;
    try {
      final manifest = await AssetManifest.loadFromAssetBundle(bundle);
      keys = manifest.listAssets().where((k) => k.startsWith('assets/art/') && k.endsWith('.png')).toList();
    } catch (_) {
      return;
    }
    for (final key in keys) {
      await load(bundle, key);
    }
  }

  /// One file; false when it is missing or cannot be decoded.
  Future<bool> load(AssetBundle bundle, String key) async {
    try {
      final data = await bundle.load(key);
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      final frame = await codec.getNextFrame();
      _images[key.substring('assets/art/'.length, key.length - '.png'.length)] = frame.image;
      revision.value++;
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Tests: back to placeholders.
  void clear() {
    _images.clear();
    revision.value++;
  }
}
