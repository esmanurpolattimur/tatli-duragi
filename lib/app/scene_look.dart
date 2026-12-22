import 'package:flutter/painting.dart';

import '../domain/market.dart';
import '../domain/models.dart';
import '../domain/shop.dart';
import '../l10n/app_localizations.dart';
import 'palette.dart';

/// The colours of the furniture in use (section 3.5). Painters take one of
/// these, so a bought and used piece shows in the scene at once.
class SceneLook {
  SceneLook._(this._colors, this.signature, {this.garlandBulbs = false});

  factory SceneLook.of(Shop shop) {
    final cs = <String, List<Color>>{
      for (final c in shop.content.furnitureCategories) c: [for (final h in shop.furnitureColors(c)) hexColor(h)],
    };
    final sig = [for (final c in shop.content.furnitureCategories) shop.furnitureInUse[c] ?? '-'].join('|');
    return SceneLook._(cs, sig, garlandBulbs: shop.content.furniture[shop.furnitureInUse['garland']]?.shape == 'bulbs');
  }

  /// The free starting look (for widgets drawn outside a game).
  static final SceneLook plain = SceneLook._(const {}, '');

  final Map<String, List<Color>> _colors;

  /// The garland hangs bulbs (they glow at night) rather than flags.
  final bool garlandBulbs;

  /// Changes whenever any piece in use changes (for shouldRepaint).
  final String signature;

  Color _c(String cat, int i, Color fallback) {
    final l = _colors[cat];
    return l == null || l.length <= i ? fallback : l[i];
  }

  Color get wall => _c('wallpaper', 0, Theme2.mint);
  Color get wallAccent => _c('wallpaper', 1, const Color(0xFF8CC3A3));
  Color get tile => _c('kitchen_tile', 0, Ui.wall);
  Color get tileAccent => _c('kitchen_tile', 1, Ui.wallStripe);
  Color get table => _c('tables', 0, const Color(0xFFF4F1EA));
  Color get tableAccent => _c('tables', 1, const Color(0xFFC9C2B5));
  Color get awning => _c('awning', 0, Theme2.peach);
  Color get awningAccent => _c('awning', 1, Theme2.cream);
  Color get counter => _c('counter', 0, const Color(0xFFD9A77A));
  Color get counterAccent => _c('counter', 1, const Color(0xFFC98F60));
  Color get cloth => _c('cloth', 0, const Color(0xFFF2D2B0));
  Color get clothAccent => _c('cloth', 1, const Color(0xFFE0BC97));
  Color get reader => _c('card_reader', 0, const Color(0xFF3B4260));
  Color get readerAccent => _c('card_reader', 1, Theme2.navy);
  Color get till => _c('till', 0, const Color(0xFF5B6B8C));
  Color get tillAccent => _c('till', 1, const Color(0xFF46536F));
  List<Color> get garland => _colors['garland'] ?? const [];
  Color get stand => _c('menu_stand', 0, const Color(0xFF2F3A33));
  Color get standAccent => _c('menu_stand', 1, const Color(0xFF8A6A50));

  @override
  bool operator ==(Object other) => other is SceneLook && other.signature == signature;
  @override
  int get hashCode => signature.hashCode;
}

/// A recipe's shown name: the player's own, or the built-in one.
String recipeTitle(AppLocalizations l, Recipe r) => r.name ?? l.recipeName(r.id);

/// For an order line: looks the recipe up in [menu]; a recipe deleted since
/// falls back to the dessert type.
String recipeTitleById(AppLocalizations l, List<Recipe> menu, String? id, DessertType type) {
  for (final r in menu) {
    if (r.id == id) return recipeTitle(l, r);
  }
  return type == DessertType.eclair ? l.dessertEclair : l.dessertCupcake;
}
