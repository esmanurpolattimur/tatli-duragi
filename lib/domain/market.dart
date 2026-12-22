import 'shop.dart';

/// Section 3.5: the shop street. Buying is only possible while the shop is
/// closed (the cargo bike is only there then); levels make items buyable,
/// they never hand them out (section 10).
enum ItemKind { ingredient, box, furniture }

/// The four card labels: owned, in use (furniture only), a price, "Svy N".
enum ItemStatus { owned, inUse, forSale, locked }

enum BuyResult { ok, alreadyOwned, levelLocked, notEnoughMoney, shopOpen, unknown }

class ShopItem {
  const ShopItem(this.kind, this.id, this.price, this.level);
  final ItemKind kind;
  final String id;
  final int price, level;
}

extension Market on Shop {
  ShopItem? item(ItemKind kind, String id) => switch (kind) {
        ItemKind.ingredient => content.ingredients[id] == null ? null : ShopItem(kind, id, content.ingredients[id]!.price, content.ingredients[id]!.level),
        ItemKind.box => content.boxes[id] == null ? null : ShopItem(kind, id, content.boxes[id]!.price, content.boxes[id]!.level),
        ItemKind.furniture => content.furniture[id] == null ? null : ShopItem(kind, id, content.furniture[id]!.price, content.furniture[id]!.level),
      };

  bool owns(ItemKind kind, String id) => switch (kind) {
        ItemKind.ingredient => ownedIngredients.contains(id),
        ItemKind.box => ownedBoxes.contains(id),
        ItemKind.furniture => ownedFurniture.contains(id),
      };

  ItemStatus statusOf(ItemKind kind, String id) {
    final it = item(kind, id);
    if (it == null) throw ArgumentError.value(id, 'id', 'unknown item');
    if (kind == ItemKind.furniture && furnitureInUse[content.furniture[id]!.category] == id) return ItemStatus.inUse;
    if (owns(kind, id)) return ItemStatus.owned;
    if (level < it.level) return ItemStatus.locked;
    return ItemStatus.forSale;
  }

  bool get canShop => phase == ShopPhase.closed;

  BuyResult buy(ItemKind kind, String id) {
    final it = item(kind, id);
    if (it == null) return BuyResult.unknown;
    if (!canShop) return BuyResult.shopOpen;
    if (owns(kind, id)) return BuyResult.alreadyOwned;
    if (level < it.level) return BuyResult.levelLocked;
    if (money < it.price) return BuyResult.notEnoughMoney;
    money -= it.price;
    switch (kind) {
      case ItemKind.ingredient:
        ownedIngredients = {...ownedIngredients, id};
      case ItemKind.box:
        ownedBoxes.add(id);
      case ItemKind.furniture:
        ownedFurniture = {...ownedFurniture, id};
    }
    return BuyResult.ok;
  }

  /// Puts an owned piece of furniture in place of the one in its category.
  bool useFurniture(String id) {
    final f = content.furniture[id];
    if (f == null || !ownedFurniture.contains(id)) return false;
    furnitureInUse = {...furnitureInUse, f.category: id};
    return true;
  }

  /// The colours of the furniture in use in [category].
  List<String> furnitureColors(String category) => content.furniture[furnitureInUse[category]]?.colors ?? const [];

  /// Everything that becomes buyable at exactly [newLevel] (the level-up window).
  List<ShopItem> unlocksAt(int newLevel) => [
        for (final i in content.ingredients.values)
          if (i.level == newLevel && i.price > 0) ShopItem(ItemKind.ingredient, i.id, i.price, i.level),
        for (final b in content.boxes.values)
          if (b.level == newLevel && b.price > 0) ShopItem(ItemKind.box, b.id, b.price, b.level),
        for (final f in content.furniture.values)
          if (f.level == newLevel && f.price > 0) ShopItem(ItemKind.furniture, f.id, f.price, f.level),
      ];
}
