import 'content.dart';
import 'models.dart';
import 'pricing.dart';
import 'rules.dart';
import 'shop.dart';
import 'tuning.dart';

/// What the recipe book shows for a dessert (section 3.4).
class RecipeInfo {
  const RecipeInfo({required this.cost, required this.price, required this.profit, required this.space, required this.effort, required this.ingredients});
  final int cost, price, profit, space;

  /// 1..[Tuning.effortDots].
  final int effort;

  /// Ingredient id -> uses, in the order they are added.
  final Map<String, int> ingredients;
}

int effortOf(Dessert d) {
  final dots = 1 + (d.decors.length + Tuning.effortDecorsPerDot - 1) ~/ Tuning.effortDecorsPerDot + d.strokes.length;
  return dots.clamp(1, Tuning.effortDots);
}

RecipeInfo recipeInfo(Content c, Dessert d) {
  final p = Pricing(c);
  final uses = <String, int>{};
  for (final id in d.usedIds) {
    uses[id] = (uses[id] ?? 0) + 1;
  }
  return RecipeInfo(cost: p.cost(d), price: p.price(d), profit: p.bookProfit(d), space: c.spaceOf(d.type), effort: effortOf(d), ingredients: uses);
}

enum RecipeResult { ok, emptyName, nameTooLong, notWellFormed, notOwned, lastRecipe, unknown }

/// Section 4.3: saving, renaming and deleting recipes.
extension RecipeBook on Shop {
  /// The number in the default name: "Ekler 2" after "Klasik Ekler".
  int nextRecipeNumber(DessertType t) => menu.where((r) => r.dessert.type == t).length + 1;

  RecipeResult _checkName(String name) {
    final n = name.trim();
    if (n.isEmpty) return RecipeResult.emptyName;
    if (n.length > Rules.recipeNameMax) return RecipeResult.nameTooLong;
    return RecipeResult.ok;
  }

  (RecipeResult, Recipe?) addRecipe(Dessert d, String name) {
    final nameCheck = _checkName(name);
    if (nameCheck != RecipeResult.ok) return (nameCheck, null);
    if (!content.isWellFormed(d)) return (RecipeResult.notWellFormed, null);
    if (!d.usedIds.every(ownedIngredients.contains)) return (RecipeResult.notOwned, null);
    var n = 1;
    while (menu.any((r) => r.id == 'custom_$n')) {
      n++;
    }
    final r = Recipe(id: 'custom_$n', name: name.trim(), dessert: d);
    menu = [...menu, r];
    return (RecipeResult.ok, r);
  }

  RecipeResult renameRecipe(String id, String name) {
    final i = menu.indexWhere((r) => r.id == id);
    if (i < 0) return RecipeResult.unknown;
    final nameCheck = _checkName(name);
    if (nameCheck != RecipeResult.ok) return nameCheck;
    final old = menu[i];
    menu = [...menu]..[i] = Recipe(id: old.id, name: name.trim(), dessert: old.dessert);
    return RecipeResult.ok;
  }

  /// The menu keeps at least one recipe.
  RecipeResult deleteRecipe(String id) {
    if (!menu.any((r) => r.id == id)) return RecipeResult.unknown;
    if (menu.length <= 1) return RecipeResult.lastRecipe;
    menu = menu.where((r) => r.id != id).toList();
    return RecipeResult.ok;
  }
}
