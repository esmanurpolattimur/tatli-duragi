import 'dart:math' as math;

import 'content.dart';
import 'models.dart';
import 'money.dart';
import 'pricing.dart';
import 'rules.dart';
import 'tuning.dart';

/// Score of one delivered dessert, plus what it lacks (for the price cut).
class DessertScore {
  const DessertScore(this.score, {this.missingDecors = const {}});
  final int score;
  final Map<String, int> missingDecors;
}

/// Everything an order earns. Money is cents.
class OrderEvaluation {
  const OrderEvaluation({
    required this.result,
    required this.score,
    required this.due,
    required this.qualityBonus,
    required this.tipIfChangeCorrect,
    required this.exactBonus,
    required this.xp,
    required this.friendshipDelta,
    required this.streakAfter,
  });

  final OrderResult result;

  /// 0-100, averaged over every dessert ordered.
  final int score;

  /// Amount the customer pays at the till.
  final int due;
  final int qualityBonus;
  final int tipIfChangeCorrect;
  final int exactBonus;
  final int xp;
  final int friendshipDelta;

  /// Consecutive perfect orders including this one (0 if not perfect).
  final int streakAfter;

  /// No tip when the change was wrong. Card payments always count as correct.
  int tip({required bool changeCorrect}) => changeCorrect ? tipIfChangeCorrect : 0;

  int income({required bool changeCorrect}) => due + qualityBonus + tip(changeCorrect: changeCorrect) + exactBonus;
}

/// Section 8.3 / 8.4: per-dessert scoring and the order result table.
class Scoring {
  Scoring(this.content) : pricing = Pricing(content);
  final Content content;
  final Pricing pricing;

  /// MENU and EXACT: compare with the target. Decor position does not matter.
  DessertScore scoreAgainstTarget(Dessert made, Dessert target) {
    if (made.type != target.type) return const DessertScore(0);
    var s = Tuning.scoreStart;
    if (made.doughId != target.doughId) s -= Tuning.penaltyWrongDough;
    if (made.creamId != target.creamId) s -= Tuning.penaltyWrongCream;

    final want = target.decorCounts, got = made.decorCounts;
    final missing = <String, int>{};
    for (final id in {...want.keys, ...got.keys}) {
      final w = want[id] ?? 0, g = got[id] ?? 0;
      s -= Tuning.penaltyDecorEach * (w - g).abs();
      if (g < w) missing[id] = w - g;
    }

    final ws = target.strokeIds, gs = made.strokeIds;
    s -= Tuning.penaltyStroke * (ws.difference(gs).length + gs.difference(ws).length);
    return DessertScore(math.max(0, s), missingDecors: missing);
  }

  /// CREATIVE: wanted families must appear, banned families must not.
  DessertScore scoreCreative(Dessert made, OrderLine line) {
    if (made.type != line.type) return const DessertScore(0);
    final fam = content.familiesOf(made);
    var s = Tuning.scoreStart;
    for (final w in line.wanted) {
      if (!fam.contains(w)) s -= Tuning.penaltyCreativeMissingWanted;
    }
    for (final b in line.banned) {
      if (fam.contains(b)) s -= Tuning.penaltyCreativeBanned;
    }
    return DessertScore(math.max(0, s));
  }

  /// Scores a whole order.
  ///
  /// [delivered] are the desserts in the box; [boxColor] the box used;
  /// [patienceLeft] 0-1 at hand-over; [streakBefore] consecutive perfect
  /// orders before this one.
  OrderEvaluation evaluate({
    required Order order,
    required List<Dessert> delivered,
    required String? boxColor,
    required double patienceLeft,
    required int streakBefore,
  }) {
    final pool = [...delivered];
    final unitScores = <int>[];
    var fullPrice = 0, cutPrice = 0, costOnly = 0;
    final servedDesserts = <Dessert>[];

    for (final line in order.lines) {
      for (var u = 0; u < line.quantity; u++) {
        // Best matching dessert of the right type still in the box.
        Dessert? best;
        DessertScore? bestScore;
        for (final d in pool) {
          if (d.type != line.type) continue;
          final sc = line.target != null ? scoreAgainstTarget(d, line.target!) : scoreCreative(d, line);
          if (bestScore == null || sc.score > bestScore.score) {
            best = d;
            bestScore = sc;
          }
        }
        if (best == null) {
          unitScores.add(0); // missing dessert
          continue;
        }
        pool.remove(best);
        servedDesserts.add(best);
        unitScores.add(bestScore!.score);
        costOnly += pricing.cost(best);
        final unitPrice = line.target != null ? pricing.price(line.target!) : pricing.price(best);
        fullPrice += unitPrice;
        var cut = unitPrice;
        bestScore.missingDecors.forEach((id, n) => cut -= pricing.missingDecorDeduction(id, n));
        cutPrice += math.max(0, cut);
      }
    }

    final n = unitScores.length;
    var score = n == 0 ? 0 : (unitScores.fold(0, (a, b) => a + b) + n ~/ 2) ~/ n;
    if (order.boxColor != null && boxColor != order.boxColor) score -= Tuning.penaltyWrongBoxColor;
    score = score.clamp(0, Tuning.scoreStart);

    final OrderResult result;
    if (patienceLeft <= 0 || score < Tuning.okScore) {
      result = OrderResult.spoiled;
    } else if (score >= Tuning.perfectScore && patienceLeft > Tuning.perfectPatience) {
      result = OrderResult.perfect;
    } else if (score >= Tuning.goodScore && patienceLeft > Tuning.goodPatience) {
      result = OrderResult.good;
    } else {
      result = OrderResult.ok;
    }

    final perfect = result == OrderResult.perfect;
    final due = switch (result) {
      OrderResult.perfect => fullPrice,
      OrderResult.good || OrderResult.ok => cutPrice,
      OrderResult.spoiled => costOnly,
    };
    final streakBonus = perfect ? math.min(streakBefore * Tuning.streakStepBp, Tuning.streakMaxBp) : 0;
    final tipBp = switch (result) {
      OrderResult.perfect => Tuning.tipPerfectBp + streakBonus,
      OrderResult.good => Tuning.tipGoodBp,
      _ => 0,
    };

    var friendship = switch (result) {
      OrderResult.perfect => Tuning.friendshipPerfect,
      OrderResult.good => Tuning.friendshipGood,
      OrderResult.ok => Tuning.friendshipOk,
      OrderResult.spoiled => Tuning.friendshipSpoiled,
    };
    final customer = content.customers[order.customerId];
    if (customer != null && servedDesserts.isNotEmpty) {
      final fam = {for (final d in servedDesserts) ...content.familiesOf(d)};
      if (customer.likes.any(fam.contains)) friendship += Tuning.friendshipLiked;
      if (customer.dislikes.any(fam.contains)) friendship += Tuning.friendshipDisliked;
    }

    return OrderEvaluation(
      result: result,
      score: score,
      due: due,
      qualityBonus: perfect ? percentOf(due, Rules.qualityBonusBp) : 0,
      tipIfChangeCorrect: percentOf(due, tipBp),
      exactBonus: perfect && order.type == OrderType.exact ? Tuning.exactBonusCents : 0,
      xp: switch (result) {
        OrderResult.perfect => Tuning.xpPerfect,
        OrderResult.good => Tuning.xpGood,
        OrderResult.ok => Tuning.xpOk,
        OrderResult.spoiled => Tuning.xpSpoiled,
      },
      friendshipDelta: friendship,
      streakAfter: perfect ? streakBefore + 1 : 0,
    );
  }
}
