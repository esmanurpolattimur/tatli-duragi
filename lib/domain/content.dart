import 'dialogue.dart';
import 'models.dart';

/// All game content, read from JSON (see `data/content_parser.dart`).
class Content {
  Content({
    required this.startMoney,
    required List<Ingredient> ingredients,
    required List<BoxColor> boxes,
    required this.boxSpace,
    required this.recipes,
    required List<Customer> customers,
    List<FurnitureItem> furniture = const [],
    this.furnitureCategories = const [],
    this.dialogue = const {},
  })  : furniture = {for (final f in furniture) f.id: f},
        ingredients = {for (final i in ingredients) i.id: i},
        boxes = {for (final b in boxes) b.id: b},
        customers = {for (final c in customers) c.id: c};

  final int startMoney;
  final Map<String, Ingredient> ingredients;
  final Map<String, BoxColor> boxes;
  final Map<DessertType, int> boxSpace;
  final List<Recipe> recipes;
  final Map<String, Customer> customers;
  final Map<String, FurnitureItem> furniture;

  /// Customer id -> what they say.
  final Map<String, CustomerDialogue> dialogue;

  /// Furniture categories in shop order.
  final List<String> furnitureCategories;

  Ingredient ingredient(String id) {
    final i = ingredients[id];
    if (i == null) throw ArgumentError.value(id, 'id', 'unknown ingredient');
    return i;
  }

  int spaceOf(DessertType t) => boxSpace[t] ?? 1;

  Set<String> get startingIngredientIds => {for (final i in ingredients.values) if (i.ownedAtStart) i.id};
  Set<String> get startingBoxIds => {for (final b in boxes.values) if (b.ownedAtStart) b.id};
  Set<String> get startingFurnitureIds => {for (final f in furniture.values) if (f.ownedAtStart) f.id};

  /// The first free piece of each category is in use in a new game.
  Map<String, String> get startingFurnitureInUse => {
        for (final c in furnitureCategories)
          if (furniture.values.where((f) => f.category == c && f.ownedAtStart).firstOrNull case final f?) c: f.id,
      };

  /// All families of the ingredients in [d].
  Set<String> familiesOf(Dessert d) => {for (final id in d.usedIds) ...ingredient(id).family};

  /// Checks that [d] only uses known ingredients in the right slots for its type.
  bool isWellFormed(Dessert d) {
    final dough = ingredients[d.doughId], cream = ingredients[d.creamId];
    if (dough == null || dough.slot != Slot.dough || !dough.fits(d.type)) return false;
    if (cream == null || cream.slot != Slot.cream || !cream.fits(d.type)) return false;
    for (final p in d.decors) {
      final i = ingredients[p.id];
      if (i == null || i.slot != Slot.decor || !i.fits(d.type)) return false;
    }
    for (final s in d.strokes) {
      final i = ingredients[s.id];
      if (i == null || !i.isStroke || !i.fits(d.type)) return false;
    }
    return true;
  }
}
