/// Core game models. Pure Dart: no Flutter imports in `domain/`.
library;

enum DessertType { eclair, cupcake }

enum OrderType { menu, exact, creative }

enum OrderResult { perfect, good, ok, spoiled }

enum Slot { dough, cream, decor, sprinkle, syrup }

enum PaymentMethod { cash, card }

DessertType dessertTypeFromId(String id) => DessertType.values.byName(id);
Slot slotFromId(String id) => Slot.values.byName(id);

/// An ingredient as defined in `assets/data/ingredients.json`.
/// [dessert] is null when the ingredient fits any dessert ("any").
class Ingredient {
  const Ingredient({
    required this.id,
    required this.dessert,
    required this.slot,
    required this.cost,
    required this.price,
    required this.level,
    required this.flavor,
    required this.family,
    required this.color,
  });

  final String id;
  final DessertType? dessert;
  final Slot slot;

  /// Cost per use, cents.
  final int cost;

  /// Shop price, cents. 0 means owned from the start.
  final int price;
  final int level;
  final List<String> flavor, family, color;

  bool fits(DessertType t) => dessert == null || dessert == t;
  bool get ownedAtStart => price == 0;
  bool get isStroke => slot == Slot.sprinkle || slot == Slot.syrup;
}

class BoxColor {
  const BoxColor({required this.id, required this.price, required this.level});
  final String id;
  final int price;
  final int level;
  bool get ownedAtStart => price == 0;
}

/// A piece of furniture from `assets/data/furniture.json` (section 3.5).
/// [colors] are `#RRGGBB` values the scene paints with.
class FurnitureItem {
  const FurnitureItem({required this.id, required this.category, required this.price, required this.level, required this.colors, this.shape});
  final String id, category;

  /// Optional drawing variant, e.g. "bulbs" for a garland of lights.
  final String? shape;
  final int price, level;
  final List<String> colors;
  bool get ownedAtStart => price == 0;
}

class Customer {
  const Customer({required this.id, required this.nameKey, required this.roleKey, required this.likes, required this.dislikes, this.tint = '#C08A6A', this.specialRecipe});
  final String id, nameKey, roleKey;

  /// Given at friendship 100 (section 10).
  final Recipe? specialRecipe;

  /// Placeholder body colour, `#RRGGBB`.
  final String tint;

  /// Liked and disliked ingredient families.
  final List<String> likes, dislikes;
}

/// A decoration piece placed on a dessert. Position and size are 0-1,
/// relative to the dessert image, so a saved dessert looks the same at any size.
class PlacedDecor {
  const PlacedDecor({required this.id, required this.x, required this.y, this.rotation = 0});
  final String id;
  final double x, y, rotation;

  Map<String, Object?> toJson() => {'id': id, 'x': x, 'y': y, 'r': rotation};
  factory PlacedDecor.fromJson(Map<String, Object?> j) => PlacedDecor(
        id: j['id']! as String,
        x: (j['x'] as num?)?.toDouble() ?? .5,
        y: (j['y'] as num?)?.toDouble() ?? .5,
        rotation: (j['r'] as num?)?.toDouble() ?? 0,
      );
}

/// A sprinkle or syrup stroke. [seed] keeps sprinkles identical on reload.
class Stroke {
  const Stroke({required this.id, this.points = const [], this.seed = 0});
  final String id;
  final List<(double, double)> points;
  final int seed;

  Map<String, Object?> toJson() => {
        'id': id,
        'p': [for (final (x, y) in points) [x, y]],
        's': seed,
      };
  factory Stroke.fromJson(Map<String, Object?> j) => Stroke(
        id: j['id']! as String,
        points: [
          for (final p in (j['p'] as List?) ?? const [])
            (((p as List)[0] as num).toDouble(), (p[1] as num).toDouble())
        ],
        seed: (j['s'] as num?)?.toInt() ?? 0,
      );
}

class Dessert {
  const Dessert({
    required this.type,
    required this.doughId,
    required this.creamId,
    this.decors = const [],
    this.strokes = const [],
  });

  final DessertType type;
  final String doughId, creamId;
  final List<PlacedDecor> decors;
  final List<Stroke> strokes;

  Dessert copyWith({String? doughId, String? creamId, List<PlacedDecor>? decors, List<Stroke>? strokes}) => Dessert(
        type: type,
        doughId: doughId ?? this.doughId,
        creamId: creamId ?? this.creamId,
        decors: decors ?? this.decors,
        strokes: strokes ?? this.strokes,
      );

  /// Every ingredient id used, decors once per placement.
  Iterable<String> get usedIds sync* {
    yield doughId;
    yield creamId;
    for (final d in decors) {
      yield d.id;
    }
    yield* strokeIds;
  }

  /// Distinct sprinkle/syrup ids: a product counts once however much area it covers.
  Set<String> get strokeIds => {for (final s in strokes) s.id};

  /// How many of each decor id were placed.
  Map<String, int> get decorCounts {
    final m = <String, int>{};
    for (final d in decors) {
      m[d.id] = (m[d.id] ?? 0) + 1;
    }
    return m;
  }

  Map<String, Object?> toJson() => {
        'type': type.name,
        'dough': doughId,
        'cream': creamId,
        'decors': [for (final d in decors) d.toJson()],
        'strokes': [for (final s in strokes) s.toJson()],
      };

  factory Dessert.fromJson(Map<String, Object?> j) => Dessert(
        type: dessertTypeFromId(j['type']! as String),
        doughId: j['dough']! as String,
        creamId: j['cream']! as String,
        decors: [for (final d in (j['decors'] as List?) ?? const []) PlacedDecor.fromJson((d as Map).cast())],
        strokes: [for (final s in (j['strokes'] as List?) ?? const []) Stroke.fromJson((s as Map).cast())],
      );
}

class Recipe {
  const Recipe({required this.id, required this.dessert, this.name, this.nameKey});
  final String id;

  /// A player-typed name, or null for a built-in recipe shown through [nameKey].
  final String? name;
  final String? nameKey;
  final Dessert dessert;
}

class OrderLine {
  const OrderLine({
    required this.type,
    required this.quantity,
    this.target,
    this.recipeId,
    this.wanted = const [],
    this.banned = const [],
  });

  final DessertType type;
  final int quantity;

  /// MENU and EXACT: the dessert to make.
  final Dessert? target;

  /// MENU: the menu recipe that was ordered.
  final String? recipeId;

  /// CREATIVE: families that must and must not appear.
  final List<String> wanted, banned;
}

class Order {
  const Order({
    required this.customerId,
    required this.type,
    required this.lines,
    required this.boxColor,
    required this.patienceSeconds,
  });

  final String customerId;
  final OrderType type;
  final List<OrderLine> lines;

  /// null: any colour ("Farketmez").
  final String? boxColor;
  final double patienceSeconds;

  int get dessertCount => lines.fold(0, (a, l) => a + l.quantity);
}
