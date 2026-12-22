import 'dart:convert';

import '../domain/content.dart';
import '../domain/dialogue.dart';
import '../domain/models.dart';
import '../domain/progression.dart';

/// Builds [Content] from the three JSON files in `assets/data/`.
/// Pure Dart; the Flutter side only has to load the strings from the bundle.
Content parseContent({required String ingredientsJson, required String recipesJson, required String customersJson, String? furnitureJson, String? dialogueJson}) {
  final ing = jsonDecode(ingredientsJson) as Map<String, Object?>;
  final rec = jsonDecode(recipesJson) as Map<String, Object?>;
  final cus = jsonDecode(customersJson) as Map<String, Object?>;

  List<String> strs(Object? v) => [for (final x in (v as List?) ?? const []) x as String];

  final ingredients = [
    for (final raw in ing['ingredients']! as List)
      () {
        final j = (raw as Map).cast<String, Object?>();
        final d = j['dessert']! as String;
        return Ingredient(
          id: j['id']! as String,
          dessert: d == 'any' ? null : dessertTypeFromId(d),
          slot: slotFromId(j['slot']! as String),
          cost: (j['cost']! as num).toInt(),
          price: (j['price']! as num).toInt(),
          level: (j['level']! as num).toInt(),
          flavor: strs(j['flavor']),
          family: strs(j['family']),
          color: strs(j['color']),
        );
      }(),
  ];

  final boxes = [
    for (final raw in ing['boxes']! as List)
      () {
        final j = (raw as Map).cast<String, Object?>();
        return BoxColor(id: j['id']! as String, price: (j['price']! as num).toInt(), level: (j['level']! as num).toInt());
      }(),
  ];

  final space = (ing['boxSpace']! as Map).cast<String, Object?>();

  final recipes = [
    for (final raw in rec['recipes']! as List)
      () {
        final j = (raw as Map).cast<String, Object?>();
        return Recipe(
          id: j['id']! as String,
          nameKey: j['nameKey'] as String?,
          name: j['name'] as String?,
          dessert: Dessert.fromJson((j['dessert']! as Map).cast()),
        );
      }(),
  ];

  final customers = [
    for (final raw in cus['customers']! as List)
      () {
        final j = (raw as Map).cast<String, Object?>();
        return Customer(
          id: j['id']! as String,
          nameKey: j['nameKey']! as String,
          roleKey: j['roleKey']! as String,
          likes: strs(j['likes']),
          dislikes: strs(j['dislikes']),
          tint: (j['tint'] as String?) ?? '#C08A6A',
          specialRecipe: switch (j['specialRecipe']) {
            final Map<String, Object?> r => Recipe(
                id: r['id']! as String,
                nameKey: r['nameKey'] as String?,
                dessert: Dessert.fromJson((r['dessert']! as Map).cast()),
              ),
            _ => null,
          },
        );
      }(),
  ];

  final fur = furnitureJson == null ? const <String, Object?>{} : jsonDecode(furnitureJson) as Map<String, Object?>;
  final categories = strs(fur['categories']);
  final furniture = [
    for (final raw in (fur['furniture'] as List?) ?? const [])
      () {
        final j = (raw as Map).cast<String, Object?>();
        final f = FurnitureItem(
          id: j['id']! as String,
          category: j['category']! as String,
          price: (j['price']! as num).toInt(),
          level: (j['level']! as num).toInt(),
          colors: strs(j['colors']),
          shape: j['shape'] as String?,
        );
        if (!categories.contains(f.category)) throw FormatException('furniture ${f.id} has unknown category ${f.category}');
        return f;
      }(),
  ];
  for (final c in categories) {
    if (!furniture.any((f) => f.category == c && f.ownedAtStart)) throw FormatException('category $c has no free starting piece');
  }

  final content = Content(
    startMoney: (ing['startMoney']! as num).toInt(),
    ingredients: ingredients,
    boxes: boxes,
    boxSpace: {for (final e in space.entries) dessertTypeFromId(e.key): (e.value! as num).toInt()},
    recipes: recipes,
    customers: customers,
    furniture: furniture,
    furnitureCategories: categories,
    dialogue: dialogueJson == null ? const {} : parseDialogue(dialogueJson),
  );
  for (final c in content.customers.values) {
    final r = c.specialRecipe;
    if (r != null && !content.isWellFormed(r.dessert)) throw FormatException('special recipe of ${c.id} is not well formed');
  }
  for (final r in content.recipes) {
    if (!content.isWellFormed(r.dessert)) {
      throw FormatException('recipe ${r.id} uses unknown or misplaced ingredients');
    }
  }
  return content;
}

/// Reads `dialogue.json`; every line must have Turkish and English.
Map<String, CustomerDialogue> parseDialogue(String source) {
  final root = (jsonDecode(source) as Map)['customers'] as Map;
  LocalizedText text(Object? v, String where) {
    if (v is! Map || v['tr'] is! String || v['en'] is! String || (v['tr'] as String).isEmpty || (v['en'] as String).isEmpty) {
      throw FormatException('dialogue $where needs tr and en');
    }
    return LocalizedText(v.cast<String, String>());
  }

  List<LocalizedText> list(Object? v, String where) => [for (final (i, x) in ((v as List?) ?? const []).indexed) text(x, '$where[$i]')];

  return {
    for (final e in root.entries)
      e.key as String: () {
        final j = (e.value as Map).cast<String, Object?>();
        final id = e.key as String;
        final order = (j['order']! as Map).cast<String, Object?>();
        final result = (j['result']! as Map).cast<String, Object?>();
        final scenes = (j['scenes']! as Map).cast<String, Object?>();
        return CustomerDialogue(
          intro: text(j['intro'], '$id.intro'),
          orderLines: {for (final t in OrderType.values) t: list(order[t.name], '$id.order.${t.name}')},
          reactions: {for (final r in OrderResult.values) r: list(result[r.name], '$id.result.${r.name}')},
          scenes: {for (final u in FriendshipUnlock.values) u: text(scenes[u.name], '$id.scenes.${u.name}')},
          info: list(j['info'], '$id.info'),
          giftName: text(j['giftName'], '$id.giftName'),
          giftDescription: text(j['giftDescription'], '$id.giftDescription'),
        );
      }(),
  };
}
