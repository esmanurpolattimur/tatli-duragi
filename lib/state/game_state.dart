import 'dart:convert';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/save_codec.dart';
import '../domain/boxing.dart';
import '../domain/market.dart';
import '../domain/recipe_book.dart';
import '../domain/change.dart';
import '../domain/models.dart';
import '../domain/save_data.dart';
import '../domain/shop.dart';
import 'kitchen_state.dart';
import 'providers.dart';
import 'settings.dart';

/// Where the player is. The street (shop) is only reachable while closed.
enum Room { counter, kitchen, street }

enum GameNotice { boxNoRoom, boxMissing, noBox, cashShort, streetClosed, designBusy }

/// Randomness source; tests override it with a seeded one.
final rngProvider = Provider<Random>((ref) => Random());

/// Snapshot handed to widgets. The [shop] is mutable domain state; a new
/// [GameView] is emitted after each change so widgets rebuild.
class GameView {
  const GameView(this.shop, {this.room = Room.counter, this.notice, this.noticeSeq = 0, this.lastAttempt, this.rev = 0, this.designing = false});
  final Shop shop;
  final Room room;

  /// Recipe design mode (section 4.3): the kitchen with "Tarifi kaydet".
  final bool designing;
  final GameNotice? notice;
  final int noticeSeq;

  /// Last cash attempt (for the "change is short" warning).
  final ChangeAttempt? lastAttempt;
  final int rev;
}

class GameNotifier extends Notifier<GameView> {
  late Shop _shop;
  int _patienceQuarter = -1;
  int _lastMinute = -1;
  bool _designing = false;

  /// The tutorial's fixed first order and payment (section 14).
  Order? _scriptedOrder;
  PaymentMethod? _scriptedMethod;

  /// The progress as last saved (start of today). Save codes are made from it,
  /// so a code never holds half a day (section 13).
  late SaveData _saved;

  @override
  GameView build() {
    final content = ref.watch(contentProvider);
    final store = ref.watch(saveStoreProvider);
    _saved = ref.watch(initialSaveProvider);
    _shop = Shop.fromSave(content, _saved, rng: ref.watch(rngProvider));
    if (store != null) _shop.difficulty = store.changeDifficulty;
    _shop.untimed = ref.read(settingsProvider).untimed;
    ref.listen(settingsProvider, (_, s) => _shop.untimed = s.untimed);
    return GameView(_shop);
  }

  SaveData get savedProgress => _saved;

  /// The code for the last saved progress.
  String saveCode() => SaveCodec.encode(_saved);

  /// Checks a pasted code without changing anything. Throws [SaveCodeException].
  SaveData parseCode(String code) => SaveCodec.decode(code, ref.read(contentProvider));

  /// Replaces the current progress (after the player confirmed).
  Future<void> applySave(SaveData s) async {
    final difficulty = _shop.difficulty;
    _saved = s;
    _shop = Shop.fromSave(ref.read(contentProvider), s, rng: ref.read(rngProvider))
      ..difficulty = difficulty
      ..untimed = ref.read(settingsProvider).untimed;
    await ref.read(saveStoreProvider)?.save(s);
    ref.read(ownedIngredientsProvider.notifier).set(s.ownedIngredients);
    ref.invalidate(kitchenProvider);
    _emit(room: Room.counter, clearAttempt: true);
  }

  Future<void> newGame() async {
    await ref.read(saveStoreProvider)?.clear();
    await applySave(SaveData.fresh(ref.read(contentProvider)));
  }

  Shop get shop => _shop;

  void _emit({Room? room, GameNotice? notice, ChangeAttempt? attempt, bool clearAttempt = false}) {
    state = GameView(
      _shop,
      room: room ?? state.room,
      notice: notice ?? state.notice,
      noticeSeq: notice != null ? state.noticeSeq + 1 : state.noticeSeq,
      lastAttempt: clearAttempt ? null : (attempt ?? state.lastAttempt),
      rev: state.rev + 1,
      designing: _designing,
    );
  }

  void goTo(Room r) {
    if (r == Room.street && !_shop.canShop) {
      _emit(notice: GameNotice.streetClosed);
      return;
    }
    _emit(room: r);
  }

  // ---- shop street (section 3.5) ----

  BuyResult buy(ItemKind kind, String id) {
    final r = _shop.buy(kind, id);
    if (r == BuyResult.ok && kind == ItemKind.ingredient) {
      // the cupboard shows it straight away
      ref.read(ownedIngredientsProvider.notifier).set(_shop.ownedIngredients);
    }
    _emit();
    return r;
  }

  void useFurniture(String id) {
    if (_shop.useFurniture(id)) _emit();
  }

  /// Next friendship scene, if more than one milestone was reached.
  void dismissScene() {
    if (_shop.pendingScenes.isNotEmpty) _shop.pendingScenes.removeAt(0);
    _emit();
  }

  void dismissLevelUp() {
    _shop.pendingLevelUp = null;
    _emit();
  }

  // ---- recipe design (section 4.3) ----

  /// The chalkboard: only between customers, never with an order in hand.
  void startDesign() {
    if (_shop.phase != ShopPhase.closed && _shop.phase != ShopPhase.waiting) {
      _emit(notice: GameNotice.designBusy);
      return;
    }
    _designing = true;
    ref.read(kitchenProvider.notifier).startDesign();
    _emit(room: Room.kitchen);
  }

  void exitDesign() {
    _designing = false;
    ref.read(kitchenProvider.notifier).clearGrill();
    _emit(room: Room.counter);
  }

  /// Saves the dessert on the grill as a menu recipe.
  RecipeResult saveRecipe(String name) {
    final d = ref.read(kitchenProvider).dessert;
    if (d == null) return RecipeResult.notWellFormed;
    final (r, _) = _shop.addRecipe(d, name);
    if (r == RecipeResult.ok) ref.read(kitchenProvider.notifier).clearGrill();
    _emit();
    return r;
  }

  RecipeResult renameRecipe(String id, String name) {
    final r = _shop.renameRecipe(id, name);
    _emit();
    return r;
  }

  RecipeResult deleteRecipe(String id) {
    final r = _shop.deleteRecipe(id);
    _emit();
    return r;
  }

  /// Called every frame by the screen. Only re-emits when the clock moves
  /// or patience changes by a quarter second.
  void tick(double seconds, {bool frozen = false}) {
    if (_shop.phase == ShopPhase.closed) return;
    _shop.tick(seconds, frozen: frozen);
    final q = (_shop.patienceElapsed * 4).floor();
    final m = _shop.clock.minute;
    if (q != _patienceQuarter || m != _lastMinute) {
      _patienceQuarter = q;
      _lastMinute = m;
      _emit();
    }
  }

  /// Whether time is moving (the screen runs its ticker only then).
  bool get clockRunning =>
      _shop.phase != ShopPhase.closed && (_shop.phase == ShopPhase.cooking || _shop.acceptsCustomers);

  /// The till button: Başla / Sıradaki müşteri / Ödeme.
  void register() {
    switch (_shop.phase) {
      case ShopPhase.closed:
        _shop.open();
        _nextCustomer();
      case ShopPhase.waiting when _shop.canEndDay:
        endDay();
      case ShopPhase.waiting:
        _nextCustomer();
      case ShopPhase.cooking when _shop.canHandOver:
        _shop.handOver(forceMethod: _scriptedMethod);
        _scriptedMethod = null;
        _emit(room: Room.counter, clearAttempt: true);
      default:
        break;
    }
  }

  void _nextCustomer() {
    final o = _scriptedOrder;
    _scriptedOrder = null;
    if (o != null) {
      _shop.serve(o);
    } else {
      _shop.nextCustomer(ownedIngredients: _shop.ownedIngredients, menu: _shop.menu);
    }
    _emit(room: Room.counter);
  }

  /// The next customer brings [order] and pays with [method] (tutorial).
  void script(Order? order, PaymentMethod? method) {
    _scriptedOrder = order;
    _scriptedMethod = method;
  }

  /// Tests and the tutorial can serve a fixed order.
  void serve(Order o) {
    if (_shop.phase == ShopPhase.closed) _shop.open();
    _shop.serve(o);
    _emit(room: Room.counter);
  }

  void accept() {
    _shop.accept();
    // A new order starts at the dessert bases, not at last order's box.
    ref.read(kitchenProvider.notifier).startOrder();
    _patienceQuarter = -1;
    _emit();
  }

  /// "Günü bitir": pays the ingredients, saves, shows the summary.
  /// Desserts left in the kitchen do not keep overnight.
  void endDay() {
    if (_shop.endDay() == null) return;
    _saved = _shop.toSave();
    ref.read(saveStoreProvider)?.save(_saved);
    ref.invalidate(kitchenProvider);
    _emit(room: Room.counter);
  }

  /// "Yeni gün" on the summary.
  void dismissSummary() {
    _shop.lastSummary = null;
    _emit();
  }

  void setDifficulty(ChangeDifficulty d) {
    _shop.difficulty = d;
    ref.read(saveStoreProvider)?.setChangeDifficulty(d);
    _emit();
  }

  // ---- boxing (the rack lives in the kitchen state) ----

  void chooseBox(String color, int size) {
    if (_shop.order == null) return _emit(notice: GameNotice.noBox);
    _shop.chooseBox(color, size);
    _emit();
  }

  /// Rack slot [index] into the box. A dessert that does not fit stays on the rack.
  void rackToBox(int index) {
    if (_shop.box == null) return _emit(notice: GameNotice.noBox);
    final kitchen = ref.read(kitchenProvider.notifier);
    final json = ref.read(kitchenProvider).rack[index];
    final d = Dessert.fromJson((jsonDecode(json) as Map).cast<String, Object?>());
    final r = _shop.putInBox(d);
    if (r == BoxResult.ok) {
      kitchen.removeFromRack(index);
      _emit();
    } else {
      _emit(notice: GameNotice.boxNoRoom);
    }
  }

  void boxToRack(int index) {
    final kitchen = ref.read(kitchenProvider.notifier);
    if (ref.read(kitchenProvider).rack.length >= kitchen.rackCapacity) return;
    final d = _shop.takeFromBox(index);
    if (d != null) kitchen.addToRack(d);
    _emit();
  }

  void closeBox() {
    final r = _shop.closeBox();
    _emit(notice: r == BoxResult.missingWarned ? GameNotice.boxMissing : null);
  }

  // ---- payment ----

  void tapCard() {
    if (_shop.tapCard()) _emit();
  }

  ChangeAttempt giveChange(List<int> handed) {
    final a = _shop.giveChange(handed);
    _emit(attempt: a, notice: a.outcome == ChangeOutcome.shortWarned ? GameNotice.cashShort : null);
    return a;
  }

  void farewell() {
    _shop.farewell();
    _emit(clearAttempt: true);
  }
}

final gameProvider = NotifierProvider<GameNotifier, GameView>(GameNotifier.new);
