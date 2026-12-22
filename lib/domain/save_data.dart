import 'content.dart';
import 'models.dart';
import 'progression.dart';
import 'rules.dart';
import 'tuning.dart';

/// Everything that is progress (section 13). Language, sound and other
/// preferences are not part of it and never go into a save code.
class SaveData {
  const SaveData({
    required this.day,
    required this.money,
    required this.xp,
    required this.streak,
    required this.friendship,
    required this.ownedIngredients,
    required this.ownedBoxes,
    required this.menu,
    this.customersServed = 0,
    this.bestStreak = 0,
    this.ownedFurniture = const {},
    this.furnitureInUse = const {},
    this.metCustomers = const {},
    this.gifts = const {},
    this.scenesSeen = const {},
  });

  /// 1: stage 4. 2: furniture and the customers met (stage 5).
  /// 3: gifts and friendship scenes seen (stage 6).
  static const int currentVersion = 3;

  final int day, money, xp, streak;
  final Map<String, int> friendship;
  final Set<String> ownedIngredients, ownedBoxes;
  final List<Recipe> menu;
  final int customersServed, bestStreak;
  final Set<String> ownedFurniture;

  /// Furniture category -> the piece shown in the shop.
  final Map<String, String> furnitureInUse;

  /// Customers the player has met (the book shows the others as "???").
  final Set<String> metCustomers;

  /// Customers whose gift was received.
  final Set<String> gifts;

  /// Customer id -> friendship milestones (20, 40, ...) already shown.
  final Map<String, Set<int>> scenesSeen;

  /// A brand-new game.
  factory SaveData.fresh(Content c) => SaveData(
        day: 1,
        money: c.startMoney,
        xp: 0,
        streak: 0,
        friendship: {for (final id in c.customers.keys) id: 0},
        ownedIngredients: c.startingIngredientIds,
        ownedBoxes: c.startingBoxIds,
        menu: c.recipes,
        ownedFurniture: c.startingFurnitureIds,
        furnitureInUse: c.startingFurnitureInUse,
      );

  Map<String, Object?> toJson() => {
        'saveVersion': currentVersion,
        'day': day,
        'money': money,
        'xp': xp,
        'streak': streak,
        'friendship': friendship,
        'ingredients': (ownedIngredients.toList()..sort()),
        'boxes': (ownedBoxes.toList()..sort()),
        'menu': [
          for (final r in menu)
            {
              'id': r.id,
              if (r.name != null) 'name': r.name,
              if (r.nameKey != null) 'nameKey': r.nameKey,
              'dessert': r.dessert.toJson(),
            },
        ],
        'served': customersServed,
        'bestStreak': bestStreak,
        'furniture': (ownedFurniture.toList()..sort()),
        'inUse': furnitureInUse,
        'met': (metCustomers.toList()..sort()),
        'gifts': (gifts.toList()..sort()),
        'scenes': {for (final e in scenesSeen.entries) e.key: (e.value.toList()..sort())},
      };

  /// Reads any known save version, upgrading old ones. Throws
  /// [FormatException] when the data is not a valid save for [content].
  factory SaveData.fromJson(Map<String, Object?> raw, Content content) {
    final j = migrate(raw);
    int i(String k) {
      final v = j[k];
      if (v is! num || v != v.roundToDouble()) throw FormatException('bad $k');
      return v.toInt();
    }

    List<String> strs(String k) {
      final v = j[k];
      if (v is! List || v.any((e) => e is! String)) throw FormatException('bad $k');
      return v.cast<String>();
    }

    final fr = j['friendship'];
    if (fr is! Map) throw const FormatException('bad friendship');
    final menuRaw = j['menu'];
    if (menuRaw is! List) throw const FormatException('bad menu');

    final inUseRaw = j['inUse'];
    if (inUseRaw is! Map || inUseRaw.values.any((v) => v is! String)) throw const FormatException('bad inUse');
    final owned = {...content.startingFurnitureIds, ...strs('furniture')};
    final data = SaveData(
      day: i('day'),
      money: i('money'),
      xp: i('xp'),
      streak: i('streak'),
      friendship: {
        for (final e in fr.entries) e.key as String: (e.value is num ? e.value as num : throw const FormatException('bad friendship')).toInt(),
      },
      ownedIngredients: strs('ingredients').toSet(),
      ownedBoxes: strs('boxes').toSet(),
      menu: [
        for (final r in menuRaw)
          if (r is Map)
            Recipe(
              id: r['id'] as String,
              name: r['name'] as String?,
              nameKey: r['nameKey'] as String?,
              dessert: Dessert.fromJson((r['dessert'] as Map).cast<String, Object?>()),
            )
          else
            throw const FormatException('bad recipe'),
      ],
      customersServed: (j['served'] as num?)?.toInt() ?? 0,
      bestStreak: (j['bestStreak'] as num?)?.toInt() ?? 0,
      ownedFurniture: owned,
      // categories added to the game later start with their free piece
      furnitureInUse: {...content.startingFurnitureInUse, ...inUseRaw.cast<String, String>()},
      metCustomers: strs('met').toSet(),
      gifts: strs('gifts').toSet(),
      scenesSeen: switch (j['scenes']) {
        final Map<String, Object?> m => {
            for (final e in m.entries)
              e.key: {
                for (final v in (e.value is List ? e.value as List : throw const FormatException('bad scenes')))
                  v is num ? v.toInt() : throw const FormatException('bad scenes'),
              },
          },
        _ => throw const FormatException('bad scenes'),
      },
    );
    data.validate(content);
    return data;
  }

  /// Turns older save versions into the current one.
  static Map<String, Object?> migrate(Map<String, Object?> j) {
    final v = j['saveVersion'];
    if (v is! num) throw const FormatException('no saveVersion');
    if (v > currentVersion) throw const FormatException('save from a newer version');
    if (v < 1) throw const FormatException('unknown save version');
    var m = j;
    if (v < 2) {
      // Stage 5: furniture starts with the free pieces (filled in by
      // fromJson); everyone with friendship has been met.
      final fr = m['friendship'];
      m = {
        ...m,
        'saveVersion': 2,
        'furniture': <String>[],
        'inUse': <String, String>{},
        'met': [if (fr is Map) for (final e in fr.entries) if (e.value is num && e.value != 0) e.key],
      };
    }
    if ((m['saveVersion'] as num) < 3) {
      // Stage 6: milestones already passed count as seen, and their gifts
      // as given, so nobody hands out a gift twice.
      final fr = m['friendship'];
      final scenes = <String, List<int>>{};
      final gifts = <String>[];
      if (fr is Map) {
        for (final e in fr.entries) {
          final f = e.value is num ? (e.value as num).toInt() : 0;
          final seen = [for (final t in friendshipThresholds.values) if (f >= t) t];
          if (seen.isNotEmpty) scenes[e.key as String] = seen;
          if (f >= Tuning.friendshipGift) gifts.add(e.key as String);
        }
      }
      m = {...m, 'saveVersion': 3, 'gifts': gifts, 'scenes': scenes};
    }
    return m;
  }

  /// Rejects saves that refer to unknown content or hold impossible values.
  void validate(Content c) {
    if (day < 1) throw const FormatException('day');
    if (xp < 0 || streak < 0 || customersServed < 0 || bestStreak < 0) throw const FormatException('negative counter');
    for (final id in ownedIngredients) {
      if (!c.ingredients.containsKey(id)) throw FormatException('unknown ingredient $id');
    }
    for (final id in ownedBoxes) {
      if (!c.boxes.containsKey(id)) throw FormatException('unknown box $id');
    }
    for (final e in friendship.entries) {
      if (!c.customers.containsKey(e.key)) throw FormatException('unknown customer ${e.key}');
      if (e.value < 0 || e.value > Rules.friendshipMax) throw const FormatException('friendship range');
    }
    for (final id in ownedFurniture) {
      if (!c.furniture.containsKey(id)) throw FormatException('unknown furniture $id');
    }
    for (final e in furnitureInUse.entries) {
      final f = c.furniture[e.value];
      if (f == null || f.category != e.key || !ownedFurniture.contains(e.value)) throw FormatException('bad furniture in use ${e.key}');
    }
    for (final id in {...metCustomers, ...gifts, ...scenesSeen.keys}) {
      if (!c.customers.containsKey(id)) throw FormatException('unknown customer $id');
    }
    for (final s in scenesSeen.values) {
      if (!s.every(friendshipThresholds.values.contains)) throw const FormatException('unknown milestone');
    }
    if (menu.isEmpty) throw const FormatException('empty menu');
    if (menu.map((r) => r.id).toSet().length != menu.length) throw const FormatException('duplicate recipe id');
    for (final r in menu) {
      if ((r.name == null) == (r.nameKey == null)) throw FormatException('recipe ${r.id} needs a name');
      if (r.name != null && (r.name!.trim().isEmpty || r.name!.length > Rules.recipeNameMax)) throw FormatException('recipe ${r.id} name');
    }
    for (final r in menu) {
      if (!c.isWellFormed(r.dessert)) throw FormatException('bad recipe ${r.id}');
    }
  }
}
