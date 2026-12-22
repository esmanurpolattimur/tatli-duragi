import 'package:flutter/painting.dart';

import '../domain/models.dart';

/// Placeholder colours, derived from the `color` tags in ingredients.json so
/// new content gets a sensible look without code changes.
const Map<String, Color> tagColors = {
  'Red': Color(0xFFE0474C),
  'Orange': Color(0xFFF29B38),
  'Yellow': Color(0xFFF7D154),
  'Green': Color(0xFF8DBF6A),
  'Blue': Color(0xFF4F6FD0),
  'Purple': Color(0xFF8E6BC4),
  'Pink': Color(0xFFF4A3B8),
  'Brown': Color(0xFF7A4A2E),
  'White': Color(0xFFFBF5EC),
};

const List<Color> rainbow = [
  Color(0xFFE0474C),
  Color(0xFFF29B38),
  Color(0xFFF7D154),
  Color(0xFF6CC17A),
  Color(0xFF4F9CE0),
  Color(0xFFB57BE0),
];

abstract final class Ui {
  static const wall = Color(0xFFFFF3E0);
  static const wallStripe = Color(0xFFFCE3CF);
  static const counter = Color(0xFFE9C9A5);
  static const counterEdge = Color(0xFFC99A6E);
  static const panel = Color(0xFFF7FBFF);
  static const fridge = Color(0xFFDDEEF4);
  static const fridgeEdge = Color(0xFF9EC3D1);
  static const cupboard = Color(0xFFF2D7B6);
  static const cupboardEdge = Color(0xFFB98757);
  static const shelf = Color(0xFFFFF9F0);
  static const ink = Color(0xFF4A3326);
  static const inkSoft = Color(0xFF8A6A55);
  static const accent = Color(0xFFE0607E);
  static const selected = Color(0xFFFFC94D);
  static const grill = Color(0xFF9AA3A8);
}

/// Main colour of an ingredient: the mix of its colour tags.
Color ingredientColor(Ingredient i) {
  final cs = [for (final t in i.color) tagColors[t] ?? const Color(0xFFBBBBBB)];
  if (cs.isEmpty) return const Color(0xFFF4A3B8);
  double r = 0, g = 0, b = 0;
  for (final c in cs) {
    r += c.r;
    g += c.g;
    b += c.b;
  }
  return Color.from(alpha: 1, red: r / cs.length, green: g / cs.length, blue: b / cs.length);
}

/// Six colours for sprinkle grains.
List<Color> sprinklePalette(Ingredient i) {
  if (i.color.isEmpty) return rainbow;
  final base = ingredientColor(i);
  return [
    for (var k = 0; k < 6; k++) Color.lerp(base, k.isEven ? const Color(0xFF2A1A10) : const Color(0xFFFFFFFF), .08 + .06 * (k ~/ 2))!,
  ];
}

Color darker(Color c, [double t = .25]) => Color.lerp(c, const Color(0xFF2A1A10), t)!;
Color lighter(Color c, [double t = .35]) => Color.lerp(c, const Color(0xFFFFFFFF), t)!;

/// Placeholder box colours by box id.
const Map<String, Color> boxColors = {
  'pink': Color(0xFFF6A9BE),
  'blue': Color(0xFF8DB8E8),
  'white': Color(0xFFF7F4EE),
  'yellow': Color(0xFFF6D36B),
  'green': Color(0xFFA8D5BA),
  'teal': Color(0xFF5DB7B0),
  'lavender': Color(0xFFC3B1E1),
};

Color boxColor(String id) => boxColors[id] ?? const Color(0xFFE0D6CC);

/// `#RRGGBB` from the content files.
Color hexColor(String hex) => Color(0xFF000000 | int.parse(hex.replaceFirst('#', ''), radix: 16));

abstract final class Theme2 {
  // Section 0 palette.
  static const cream = Color(0xFFFFF6E5);
  static const mint = Color(0xFFA8D5BA);
  static const peach = Color(0xFFFFB994);
  static const cherry = Color(0xFFB23A48);
  static const navy = Color(0xFF2E3250);
  static const good = Color(0xFF3E8E5A);
  static const bad = Color(0xFFB23A48);
}
