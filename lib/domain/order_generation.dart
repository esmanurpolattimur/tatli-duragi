import 'dart:math';

import 'content.dart';
import 'models.dart';
import 'rules.dart';
import 'tuning.dart';

/// What the player owns and where they are; input to order generation.
class GenerationContext {
  const GenerationContext({
    required this.day,
    required this.level,
    required this.ownedIngredients,
    required this.ownedBoxes,
    required this.menu,
    this.lastCustomerId,
  });

  final int day, level;
  final Set<String> ownedIngredients;
  final Set<String> ownedBoxes;
  final List<Recipe> menu;
  final String? lastCustomerId;
}

/// Section 5.2 order generation.
class OrderGenerator {
  OrderGenerator(this.content, this.rng);
  final Content content;
  final Random rng;

  T _pick<T>(List<T> xs) => xs[rng.nextInt(xs.length)];

  /// The customer whose order is being made; their tastes steer the picks.
  Customer? _who;

  bool _disliked(Iterable<String> families) => _who != null && families.any(_who!.dislikes.contains);
  bool _liked(Iterable<String> families) => _who != null && families.any(_who!.likes.contains);

  /// Section 11: nobody orders what they dislike when there is another
  /// choice, and liked flavours come up more often (listed twice).
  List<T> _toTaste<T>(List<T> xs, Iterable<String> Function(T) families) {
    final ok = [for (final x in xs) if (!_disliked(families(x))) x];
    final base = ok.isEmpty ? xs : ok;
    return [...base, for (final x in base) if (_liked(families(x))) x];
  }

  List<Ingredient> _tasty(List<Ingredient> xs) => _toTaste(xs, (i) => i.family);

  List<Ingredient> _owned(GenerationContext c, DessertType t, Slot s) => [
        for (final i in content.ingredients.values)
          if (i.slot == s && i.fits(t) && c.ownedIngredients.contains(i.id)) i,
      ];

  /// Dessert types the player can make at all (an owned dough and cream).
  List<DessertType> makeableTypes(GenerationContext c) => [
        for (final t in DessertType.values)
          if (_owned(c, t, Slot.dough).isNotEmpty && _owned(c, t, Slot.cream).isNotEmpty) t,
      ];

  /// Menu recipes that only use owned ingredients.
  List<Recipe> usableMenu(GenerationContext c) => [
        for (final r in c.menu)
          if (r.dessert.usedIds.every(c.ownedIngredients.contains) && content.isWellFormed(r.dessert)) r,
      ];

  OrderType _pickType(GenerationContext c) {
    final roll = rng.nextInt(100);
    if (c.day <= Tuning.earlyDaysUntil) return roll < Tuning.earlyMenuPct ? OrderType.menu : OrderType.exact;
    if (roll < Tuning.lateMenuPct) return OrderType.menu;
    if (roll < Tuning.lateMenuPct + Tuning.lateExactPct) return OrderType.exact;
    return OrderType.creative;
  }

  /// Largest quantity of [t] that still fits [spaceLeft] and the level cap.
  int _maxQty(GenerationContext c, DessertType t, int spaceLeft) =>
      min(Tuning.maxQuantityForLevel(c.level), spaceLeft ~/ content.spaceOf(t));

  Order generate(GenerationContext c) {
    final customers = [for (final id in content.customers.keys) if (id != c.lastCustomerId || content.customers.length == 1) id];
    final customerId = _pick(customers);
    _who = content.customers[customerId];

    var type = _pickType(c);
    final menu = usableMenu(c);
    if (type == OrderType.menu && menu.isEmpty) type = OrderType.exact;

    final lines = <OrderLine>[];
    var space = min(Tuning.maxBoxSpace, Rules.largestBox);
    final usedTypes = <DessertType>{};

    // One line, sometimes a second line of the other dessert type if space allows.
    for (var lineNo = 0; lineNo < 2; lineNo++) {
      if (lineNo == 1 && (c.level < 3 || rng.nextDouble() > .25)) break;
      final line = switch (type) {
        OrderType.menu => _menuLine(c, menu, space, usedTypes),
        OrderType.exact => _exactLine(c, space, usedTypes),
        OrderType.creative => _creativeLine(c, space, usedTypes),
      };
      if (line == null) break;
      lines.add(line);
      usedTypes.add(line.type);
      space -= content.spaceOf(line.type) * line.quantity;
    }
    if (lines.isEmpty) {
      // Always possible: every content set starts with a makeable dessert.
      final fallback = _exactLine(c, min(Tuning.maxBoxSpace, Rules.largestBox), const {});
      if (fallback == null) throw StateError('no dessert can be made with the owned ingredients');
      lines.add(fallback);
      type = OrderType.exact;
    }

    final boxes = c.ownedBoxes.toList()..sort();
    final boxColor = boxes.isNotEmpty && rng.nextDouble() < Tuning.boxColorRequestChance ? _pick(boxes) : null;
    final count = lines.fold(0, (a, l) => a + l.quantity);

    return Order(
      customerId: customerId,
      type: type,
      lines: lines,
      boxColor: boxColor,
      patienceSeconds: (Tuning.patienceBaseSeconds + Tuning.patiencePerExtraDessertSeconds * (count - 1)).toDouble(),
    );
  }

  int _qty(GenerationContext c, DessertType t, int space) {
    final m = _maxQty(c, t, space);
    return m <= 0 ? 0 : 1 + rng.nextInt(m);
  }

  OrderLine? _menuLine(GenerationContext c, List<Recipe> menu, int space, Set<DessertType> used) {
    // A menu recipe the customer dislikes is never ordered: with nothing
    // else on the menu, the order becomes an exact one instead.
    final options = [
      for (final r in menu)
        if (!used.contains(r.dessert.type) && _maxQty(c, r.dessert.type, space) > 0 && !_disliked(content.familiesOf(r.dessert))) r,
    ];
    if (options.isEmpty) return null;
    final r = _pick(_toTaste(options, (r) => content.familiesOf(r.dessert)));
    return OrderLine(type: r.dessert.type, quantity: _qty(c, r.dessert.type, space), target: r.dessert, recipeId: r.id);
  }

  OrderLine? _exactLine(GenerationContext c, int space, Set<DessertType> used) {
    final types = [for (final t in makeableTypes(c)) if (!used.contains(t) && _maxQty(c, t, space) > 0) t];
    if (types.isEmpty) return null;
    final t = _pick(types);
    final decorsOwned = [for (final i in _owned(c, t, Slot.decor)) if (!_disliked(i.family)) i];
    final decors = <PlacedDecor>[];
    if (decorsOwned.isNotEmpty) {
      final kinds = rng.nextInt(min(Tuning.exactMaxDecorKinds, decorsOwned.length) + 1);
      final chosen = (_tasty(decorsOwned)..shuffle(rng)).toSet().take(kinds);
      for (final d in chosen) {
        final n = 1 + rng.nextInt(Tuning.exactMaxDecorEach);
        for (var k = 0; k < n; k++) {
          decors.add(PlacedDecor(id: d.id, x: .2 + .6 * rng.nextDouble(), y: .2 + .4 * rng.nextDouble()));
        }
      }
    }
    final strokes = <Stroke>[];
    for (final s in const [Slot.sprinkle, Slot.syrup]) {
      final owned = [for (final i in _owned(c, t, s)) if (!_disliked(i.family)) i];
      if (owned.isNotEmpty && rng.nextDouble() < Tuning.exactStrokeChance) strokes.add(Stroke(id: _pick(_tasty(owned)).id, seed: rng.nextInt(1 << 30)));
    }
    final target = Dessert(
      type: t,
      doughId: _pick(_tasty(_owned(c, t, Slot.dough))).id,
      creamId: _pick(_tasty(_owned(c, t, Slot.cream))).id,
      decors: decors,
      strokes: strokes,
    );
    return OrderLine(type: t, quantity: _qty(c, t, space), target: target);
  }

  OrderLine? _creativeLine(GenerationContext c, int space, Set<DessertType> used) {
    final types = [for (final t in makeableTypes(c)) if (!used.contains(t) && _maxQty(c, t, space) > 0) t];
    if (types.isEmpty) return null;
    final t = _pick(types);
    final families = <String>{
      for (final i in content.ingredients.values)
        if (i.fits(t) && c.ownedIngredients.contains(i.id)) ...i.family,
    }.toList()
      ..sort();
    final wantable = _toTaste(families, (f) => [f]);
    final dislikedHere = [for (final f in families) if (_disliked([f])) f];
    for (var attempt = 0; attempt < Tuning.creativeMaxAttempts; attempt++) {
      final wanted = [_pick(wantable)];
      final banned = <String>[];
      if (rng.nextBool()) {
        // a customer who dislikes something often says so
        final b = dislikedHere.isNotEmpty && rng.nextBool() ? _pick(dislikedHere) : _pick(families);
        if (!wanted.contains(b)) banned.add(b);
      }
      final line = OrderLine(type: t, quantity: _qty(c, t, space), wanted: wanted, banned: banned);
      if (creativeSolution(c.ownedIngredients, line) != null) return line;
    }
    return null;
  }

  /// A dessert that satisfies a CREATIVE line using only [owned]
  /// ingredients, or null when none exists.
  Dessert? creativeSolution(Set<String> owned, OrderLine line) {
    bool clean(Ingredient i) => !i.family.any(line.banned.contains);
    List<Ingredient> ok(Slot s) => [
          for (final i in content.ingredients.values)
            if (i.slot == s && i.fits(line.type) && owned.contains(i.id) && clean(i)) i,
        ];
    final doughs = ok(Slot.dough), creams = ok(Slot.cream);
    final extras = [...ok(Slot.decor), ...ok(Slot.sprinkle), ...ok(Slot.syrup)];
    for (final d in doughs) {
      for (final cr in creams) {
        final have = {...d.family, ...cr.family};
        final need = [for (final w in line.wanted) if (!have.contains(w)) w];
        final decors = <PlacedDecor>[];
        final strokes = <Stroke>[];
        var solved = true;
        for (final w in need) {
          final x = extras.where((e) => e.family.contains(w)).firstOrNull;
          if (x == null) {
            solved = false;
            break;
          }
          if (x.slot == Slot.decor) {
            decors.add(PlacedDecor(id: x.id, x: .5, y: .3));
          } else {
            strokes.add(Stroke(id: x.id));
          }
        }
        if (solved) return Dessert(type: line.type, doughId: d.id, creamId: cr.id, decors: decors, strokes: strokes);
      }
    }
    return null;
  }

  /// Section 17 acceptance: an order can be made with what the player owns
  /// and fits in the largest box.
  bool isFeasible(Order o, GenerationContext c) {
    var space = 0;
    for (final l in o.lines) {
      if (l.quantity < 1) return false;
      space += content.spaceOf(l.type) * l.quantity;
      if (l.target != null) {
        if (l.target!.type != l.type || !content.isWellFormed(l.target!)) return false;
        if (!l.target!.usedIds.every(c.ownedIngredients.contains)) return false;
      } else {
        if (l.wanted.isEmpty || creativeSolution(c.ownedIngredients, l) == null) return false;
      }
    }
    if (space > Rules.largestBox || space > Tuning.maxBoxSpace) return false;
    if (o.boxColor != null && !c.ownedBoxes.contains(o.boxColor)) return false;
    if (o.customerId == c.lastCustomerId && content.customers.length > 1) return false;
    return true;
  }
}
