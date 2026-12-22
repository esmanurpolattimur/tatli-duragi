import 'content.dart';
import 'models.dart';
import 'money.dart';
import 'rules.dart';

/// Section 8.1 formulas. All values are cents.
class Pricing {
  const Pricing(this.content);
  final Content content;

  /// Sum of per-use costs: dough, cream, every decor placement, and each
  /// sprinkle or syrup once however much area it covers.
  int cost(Dessert d) => d.usedIds.fold(0, (a, id) => a + content.ingredient(id).cost);

  int price(Dessert d) => cost(d) * Rules.priceMultiplier;

  int qualityBonus(Dessert d) => percentOf(price(d), Rules.qualityBonusBp);

  /// "Kusursuz siparişteki kâr" shown in the recipe book.
  int bookProfit(Dessert d) => price(d) - cost(d) + qualityBonus(d);

  /// Customers only pay for what they received: a missing decor piece is
  /// taken off at its menu price (cost x 2).
  int missingDecorDeduction(String decorId, int count) => content.ingredient(decorId).cost * Rules.priceMultiplier * count;
}
