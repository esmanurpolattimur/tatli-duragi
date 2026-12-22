import 'dart:math';

import 'boxing.dart';
import 'calendar.dart';
import 'change.dart';
import 'content.dart';
import 'models.dart';
import 'order_generation.dart';
import 'pricing.dart';
import 'progression.dart';
import 'save_data.dart';
import 'scoring.dart';
import 'tuning.dart';

/// Where the shop is in the order loop (section 1, main loop).
enum ShopPhase {
  /// Before "Başla".
  closed,

  /// Between customers: the till offers the next customer.
  waiting,

  /// A customer is at the counter telling the order.
  ordering,

  /// Order accepted: patience runs while the player cooks and boxes.
  cooking,

  /// Box handed over; cash or card payment in progress.
  paying,

  /// The customer reacts; the earnings are shown.
  feedback,
}

/// The money an order brought in, line by line (all cents).
class Settlement {
  const Settlement({
    required this.evaluation,
    required this.method,
    required this.changeCorrect,
    required this.received,
    required this.tip,
    required this.lostToOverpay,
    required this.friendshipBefore,
    required this.levelBefore,
  });

  final OrderEvaluation evaluation;
  final PaymentMethod method;
  final bool changeCorrect;

  /// Net cash the till got for the desserts (due, or less when change was overpaid).
  final int received;
  final int tip;
  final int lostToOverpay;
  final int friendshipBefore;
  final int levelBefore;

  int get total => received + evaluation.qualityBonus + evaluation.exactBonus + tip;
}

/// A friendship milestone reached (section 10): shown as a scene after the
/// customer leaves. Rewards (gift, recipe) are given when it is reached.
class FriendshipScene {
  const FriendshipScene(this.customerId, this.unlock);
  final String customerId;
  final FriendshipUnlock unlock;
}

/// Section 9 day summary.
class DaySummary {
  DaySummary(this.day);
  final int day;
  int customers = 0;
  final Map<OrderResult, int> results = {for (final r in OrderResult.values) r: 0};
  int sales = 0;
  int tipsAndBonuses = 0;
  int ingredientCost = 0;
  int xp = 0;
  int longestStreak = 0;
  int levelBefore = 1, levelAfter = 1;

  int get net => sales + tipsAndBonuses - ingredientCost;
}

/// The order loop: customer, order, patience, box, payment, feedback.
/// Pure Dart and mutable, like [DessertEditor]; the UI copies it into state.
class Shop {
  Shop(this.content, {required this.rng, this.money = 0, this.xp = 0, this.day = 1, Map<String, int>? friendship, Set<String>? ownedBoxes})
      : friendship = friendship ?? {for (final id in content.customers.keys) id: 0},
        ownedBoxes = ownedBoxes ?? content.startingBoxIds,
        _gen = OrderGenerator(content, rng),
        _scoring = Scoring(content);

  final Content content;
  final Random rng;
  final OrderGenerator _gen;
  final Scoring _scoring;

  int money, xp, day;
  final Map<String, int> friendship;
  final Set<String> ownedBoxes;

  /// Owned ingredients and the menu travel with the save; the shop in
  /// stage 5 will add to them.
  Set<String> ownedIngredients = {};
  List<Recipe> menu = const [];
  int customersServed = 0, bestStreak = 0;

  /// Stage 5: furniture owned and in use (category -> id), customers met.
  Set<String> ownedFurniture = {};
  Map<String, String> furnitureInUse = {};
  final Set<String> metCustomers = {};

  /// Set when an order lifts the player to a new level; the screen shows
  /// what can now be bought and clears it.
  int? pendingLevelUp;
  int _levelAtOrderStart = 1;

  /// Stage 6: gifts received (by customer id), friendship milestones
  /// already seen, scenes waiting to be shown.
  final Set<String> gifts = {};
  final Map<String, Set<int>> scenesSeen = {};
  final List<FriendshipScene> pendingScenes = [];

  /// Which of a customer's lines to use for this order (no randomness, so
  /// orders generated from a seed stay the same).
  int lineVariant = 0;

  /// The current customer is new: they introduce themselves first.
  bool introNow = false;

  /// The shop clock (08:00-20:00). Runs from "Başla" to "Günü bitir".
  late GameClock clock = GameClock(day: day);
  double _stepSeconds = 0;

  /// Today's numbers for the day summary.
  late DaySummary today = DaySummary(day)..levelBefore = level;

  /// Set by [endDay]; shown until the next day starts.
  DaySummary? lastSummary;
  ChangeDifficulty difficulty = ChangeDifficulty.normal;

  ShopPhase phase = ShopPhase.closed;
  int streak = 0;
  String? lastCustomerId;

  /// Ingredient costs of desserts sold today; paid in one go at day end (8.1).
  int ingredientCostToday = 0;

  Order? order;
  double patienceElapsed = 0;
  GiftBox? box;
  OrderEvaluation? evaluation;
  PaymentMethod? method;

  /// Cash payment: what the customer hands over and the change session.
  int? cashPaid;
  ChangeSession? changeSession;
  Settlement? settlement;

  int get level => levelForXp(xp);

  double get patienceLeft {
    final o = order;
    if (o == null) return 1;
    return (1 - patienceElapsed / o.patienceSeconds).clamp(0.0, 1.0);
  }

  bool get canHandOver => phase == ShopPhase.cooking && (box?.closed ?? false);

  /// After 20:00 no new customer comes (section 9).
  bool get acceptsCustomers => clock.acceptsCustomers;

  /// "Günü bitir" appears once the shop is closed for customers and the
  /// last order is done.
  bool get canEndDay => phase == ShopPhase.waiting && !acceptsCustomers;

  /// Builds a shop from a save, at 08:00 of the saved day.
  factory Shop.fromSave(Content content, SaveData s, {required Random rng}) => Shop(
        content,
        rng: rng,
        money: s.money,
        xp: s.xp,
        day: s.day,
        friendship: {for (final id in content.customers.keys) id: s.friendship[id] ?? 0},
        ownedBoxes: {...s.ownedBoxes},
      )
        ..streak = s.streak
        ..ownedIngredients = {...s.ownedIngredients}
        ..menu = [...s.menu]
        ..customersServed = s.customersServed
        ..bestStreak = s.bestStreak
        ..ownedFurniture = {...s.ownedFurniture}
        ..furnitureInUse = {...s.furnitureInUse}
        ..metCustomers.addAll(s.metCustomers)
        ..gifts.addAll(s.gifts)
        ..scenesSeen.addAll({for (final e in s.scenesSeen.entries) e.key: {...e.value}})
        ..clock = GameClock(day: s.day)
        ..today = (DaySummary(s.day)..levelBefore = levelForXp(s.xp));

  SaveData toSave() => SaveData(
        day: day,
        money: money,
        xp: xp,
        streak: streak,
        friendship: Map.of(friendship),
        ownedIngredients: {...ownedIngredients},
        ownedBoxes: {...ownedBoxes},
        menu: [...menu],
        customersServed: customersServed,
        bestStreak: bestStreak,
        ownedFurniture: {...ownedFurniture},
        furnitureInUse: {...furnitureInUse},
        metCustomers: {...metCustomers},
        gifts: {...gifts},
        scenesSeen: {for (final e in scenesSeen.entries) e.key: {...e.value}},
      );

  void open() {
    if (phase == ShopPhase.closed) phase = ShopPhase.waiting;
  }

  /// Moves the clock: one 10-minute step every [Tuning.secondsPerClockStep]
  /// seconds while the shop is open.
  void _advanceClock(double seconds) {
    if (phase == ShopPhase.closed || !clock.acceptsCustomers) return;
    _stepSeconds += seconds;
    while (_stepSeconds >= Tuning.secondsPerClockStep && clock.acceptsCustomers) {
      _stepSeconds -= Tuning.secondsPerClockStep;
      clock = clock.step();
    }
  }

  /// A new customer steps up and says the order.
  Order nextCustomer({required Set<String> ownedIngredients, required List<Recipe> menu}) {
    if (phase != ShopPhase.waiting) throw StateError('no room for a customer in $phase');
    if (!acceptsCustomers) throw StateError('the shop is closed for customers');
    final o = _gen.generate(GenerationContext(
      day: day,
      level: level,
      ownedIngredients: ownedIngredients,
      ownedBoxes: ownedBoxes,
      menu: menu,
      lastCustomerId: lastCustomerId,
    ));
    _startOrder(o);
    return o;
  }

  /// Used by tests and the tutorial's fixed first order.
  void serve(Order o) {
    if (phase != ShopPhase.waiting) throw StateError('no room for a customer in $phase');
    _startOrder(o);
  }

  void _startOrder(Order o) {
    order = o;
    lastCustomerId = o.customerId;
    introNow = metCustomers.add(o.customerId);
    lineVariant = customersServed + day * 7;
    _levelAtOrderStart = level;
    patienceElapsed = 0;
    box = null;
    evaluation = null;
    settlement = null;
    method = null;
    cashPaid = null;
    changeSession = null;
    phase = ShopPhase.ordering;
  }

  /// Patience starts when the order is accepted (section 9).
  void accept() {
    if (phase == ShopPhase.ordering) phase = ShopPhase.cooking;
  }

  /// Advances patience; frozen outside cooking or when [frozen] (book open,
  /// tutorial, untimed mode).
  /// Section 16 "süresiz mod": patience never runs down, all else the same.
  bool untimed = false;

  void tick(double seconds, {bool frozen = false}) {
    if (frozen) return;
    _advanceClock(seconds);
    if (phase == ShopPhase.cooking && !untimed) patienceElapsed += seconds;
  }

  // ---- boxing ----

  bool chooseBox(String color, int size) {
    if (phase != ShopPhase.cooking || !ownedBoxes.contains(color) || !GiftBox.validSize(size)) return false;
    final b = box;
    if (b == null) {
      box = GiftBox(color: color, size: size);
      return true;
    }
    if (b.closed) return false;
    final resized = b.recolor(color).resize(content, size);
    if (resized.size != size) return false;
    box = resized;
    return true;
  }

  BoxResult putInBox(Dessert d) {
    final b = box;
    if (b == null) return BoxResult.noRoom;
    final (nb, r) = b.add(content, d);
    box = nb;
    return r;
  }

  Dessert? takeFromBox(int i) {
    final b = box;
    if (b == null) return null;
    final (nb, d) = b.removeAt(i);
    box = nb;
    return d;
  }

  BoxResult closeBox() {
    final b = box, o = order;
    if (b == null || o == null) return BoxResult.noRoom;
    final (nb, r) = b.close(o.dessertCount);
    box = nb;
    return r;
  }

  // ---- payment ----

  /// "Ödeme": the box is handed over and scored; the customer picks cash or card.
  OrderEvaluation handOver({PaymentMethod? forceMethod}) {
    if (!canHandOver) throw StateError('box not ready');
    final e = _scoring.evaluate(
      order: order!,
      delivered: box!.items,
      boxColor: box!.color,
      patienceLeft: patienceLeft,
      streakBefore: streak,
    );
    evaluation = e;
    phase = ShopPhase.paying;
    method = forceMethod ?? pickPaymentMethod(rng);
    if (e.due <= 0) {
      // Nothing to pay (nothing was delivered).
      method = PaymentMethod.card;
      _settle(changeCorrect: true, received: 0);
      return e;
    }
    if (method == PaymentMethod.cash) {
      cashPaid = customerPayment(e.due, difficulty, rng);
      changeSession = ChangeSession(due: e.due, paid: cashPaid!);
      if (difficulty == ChangeDifficulty.auto) _settle(changeCorrect: true, received: e.due);
    }
    return e;
  }

  /// Card: tap the card reader. Always counts as correct change.
  bool tapCard() {
    if (phase != ShopPhase.paying || method != PaymentMethod.card) return false;
    _settle(changeCorrect: true, received: evaluation!.due);
    return true;
  }

  /// Cash: "Onayla" with the pieces on the tray.
  ChangeAttempt giveChange(List<int> handed) {
    final s = changeSession;
    if (phase != ShopPhase.paying || s == null) throw StateError('no cash payment');
    final a = s.submit(handed);
    switch (a.outcome) {
      case ChangeOutcome.exact:
        _settle(changeCorrect: true, received: s.due);
      case ChangeOutcome.over:
        _settle(changeCorrect: false, received: s.tillDelta(handed), lost: a.difference);
      case ChangeOutcome.shortFinal:
        // The customer takes the rest of their change themselves: the till
        // keeps only the price, and the tip is lost.
        _settle(changeCorrect: false, received: s.due);
      case ChangeOutcome.shortWarned:
        break;
    }
    return a;
  }

  void _settle({required bool changeCorrect, required int received, int lost = 0}) {
    final e = evaluation!;
    final before = friendship[order!.customerId] ?? 0;
    final lvl = level;
    final tip = e.tip(changeCorrect: changeCorrect);
    settlement = Settlement(
      evaluation: e,
      method: method!,
      changeCorrect: changeCorrect,
      received: received,
      tip: tip,
      lostToOverpay: lost,
      friendshipBefore: before,
      levelBefore: lvl,
    );
    money += settlement!.total;
    xp += e.xp;
    streak = e.streakAfter;
    customersServed += 1;
    if (streak > bestStreak) bestStreak = streak;
    today
      ..customers += 1
      ..results[e.result] = today.results[e.result]! + 1
      ..sales += received
      ..tipsAndBonuses += tip + e.qualityBonus + e.exactBonus
      ..xp += e.xp;
    if (streak > today.longestStreak) today.longestStreak = streak;
    friendship[order!.customerId] = applyFriendship(before, e.friendshipDelta);
    _reachMilestones(order!.customerId);
    final pricing = Pricing(content);
    ingredientCostToday += box!.items.fold(0, (a, d) => a + pricing.cost(d));
    phase = ShopPhase.feedback;
  }

  /// Every milestone at or below the customer's friendship that has not
  /// been seen yet: once each, even if friendship dips and rises again.
  void _reachMilestones(String id) {
    final f = friendship[id] ?? 0;
    final seen = scenesSeen.putIfAbsent(id, () => {});
    for (final e in friendshipThresholds.entries) {
      if (f < e.value || seen.contains(e.value)) continue;
      seen.add(e.value);
      switch (e.key) {
        case FriendshipUnlock.gift:
          gifts.add(id);
        case FriendshipUnlock.recipe:
          final r = content.customers[id]?.specialRecipe;
          if (r != null && !menu.any((m) => m.id == r.id)) menu = [...menu, r];
        default:
          break;
      }
      pendingScenes.add(FriendshipScene(id, e.key));
    }
  }

  /// The facts about [id] the player has unlocked (0-3).
  int infoUnlocked(String id) => Tuning.infoThresholds.where((t) => (friendship[id] ?? 0) >= t).length;

  /// The customer says goodbye; the next one can come.
  void farewell() {
    if (phase != ShopPhase.feedback) return;
    order = null;
    box = null;
    phase = ShopPhase.waiting;
    if (level > _levelAtOrderStart) pendingLevelUp = level;
  }

  /// "Günü bitir": ingredient costs are paid in one go (section 8.1), the
  /// summary is kept for the summary screen, and the next day is set up.
  /// The caller saves [toSave] right after (section 13).
  DaySummary? endDay() {
    if (!canEndDay) return null;
    money -= ingredientCostToday;
    final summary = today
      ..ingredientCost = ingredientCostToday
      ..levelAfter = level;
    ingredientCostToday = 0;
    day += 1;
    clock = GameClock(day: day);
    _stepSeconds = 0;
    phase = ShopPhase.closed;
    lastCustomerId = null;
    today = DaySummary(day)..levelBefore = level;
    lastSummary = summary;
    return summary;
  }
}
