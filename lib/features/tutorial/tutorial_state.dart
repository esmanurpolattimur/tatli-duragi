import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/dessert_shape.dart';
import '../../domain/models.dart';
import '../../domain/shop.dart';
import '../../domain/tuning.dart';
import '../../state/game_state.dart';
import '../../state/kitchen_state.dart';

/// Section 14, in small steps. Each step names the widgets (by their
/// ValueKey) that stay usable; the last one present gets the yellow frame.
/// A step ends when the game reaches its goal, however the player got there
/// (tap or drag), or with "İleri" on the steps that only show something.
enum TutorialStep {
  welcome([], info: true),
  // 1-5: design a recipe
  board(['chalkboard']),
  designBase(['grill', 'base_cupcake']),
  designCream(['dessertPaint'], spot: Alignment(0, -.16)),
  designPick(['shelf_cupcake_cream_strawberry']),
  closeCupboard(['cupboardHandle']),
  saveRecipe(['saveRecipe', 'recipeNameField', 'recipeNameSave']),
  exitDesign(['exitDesign']),
  book(['bookButton'], info: true),
  street(['cargoBike'], info: true),
  // 6-9: the first order
  start(['register']),
  accept(['acceptOrder']),
  slip(['orderSlip'], info: true),
  kitchen(['goKitchen']),
  base(['grill', 'base_cupcake']),
  dough(['dessertPaint'], spot: Alignment(0, .5)),
  doughPick(['shelf_cupcake_dough_chocolate']),
  cream(['dessertPaint'], spot: Alignment(0, -.16)),
  creamPick(['shelf_cupcake_cream_strawberry']),
  decorTab(['tab_decor']),
  cherry(['dessertPaint', 'shelf_decor_cherry']),
  cherryPlace(['shelf_decor_cherry', 'dessertPaint'], spot: Alignment(0, -.38)),
  fridge(['toFridge']),
  box(['box_*']),
  boxIn(['boxFigure', 'rack_0']),
  lid(['closeLid']),
  counter(['goCounter']),
  pay(['register']),
  card(['cardReader']),
  farewell(['farewell']),
  done([], info: true);

  const TutorialStep(this.targets, {this.spot, this.info = false});

  final List<String> targets;

  /// Where on the focused widget the arrow points (the cream, the dough).
  final Alignment? spot;

  /// Shows something; "İleri" moves on and nothing else can be touched.
  final bool info;
}

/// The fixed first order (section 14): 1 cupcake, chocolate dough,
/// strawberry cream, 1 cherry, any box.
Order tutorialOrder() => Order(
      customerId: 'nehir',
      type: OrderType.exact,
      lines: const [
        OrderLine(
          type: DessertType.cupcake,
          quantity: 1,
          target: Dessert(
            type: DessertType.cupcake,
            doughId: 'cupcake_dough_chocolate',
            creamId: 'cupcake_cream_strawberry',
            decors: [PlacedDecor(id: 'decor_cherry', x: .5, y: .3)],
          ),
        ),
      ],
      boxColor: null,
      patienceSeconds: Tuning.patienceBaseSeconds.toDouble(),
    );

class TutorialNotifier extends Notifier<TutorialStep?> {
  int _menuAtStart = 0;

  @override
  TutorialStep? build() {
    ref.listen(gameProvider, (_, _) => _check());
    ref.listen(kitchenProvider, (_, _) => _check());
    return null;
  }

  bool get active => state != null;

  /// From the first-launch question or the menu; only at the start of a day.
  bool begin() {
    final shop = ref.read(gameProvider).shop;
    if (shop.phase != ShopPhase.closed || shop.lastSummary != null) return false;
    _menuAtStart = shop.menu.length;
    final game = ref.read(gameProvider.notifier);
    if (ref.read(gameProvider).room != Room.counter) game.goTo(Room.counter);
    state = TutorialStep.welcome;
    return true;
  }

  void skip() {
    ref.read(gameProvider.notifier).script(null, null);
    state = null;
  }

  /// "İleri" on an info step.
  void next() {
    final s = state;
    if (s == null || !s.info) return;
    _go(s == TutorialStep.done ? null : TutorialStep.values[s.index + 1]);
  }

  void _go(TutorialStep? s) {
    state = s;
    if (s == TutorialStep.start) ref.read(gameProvider.notifier).script(tutorialOrder(), PaymentMethod.card);
    if (s != null && !s.info) _check();
  }

  void _check() {
    final s = state;
    if (s == null || s.info) return;
    if (_reached(s)) _go(TutorialStep.values[s.index + 1]);
  }

  bool _reached(TutorialStep s) {
    final v = ref.read(gameProvider);
    final shop = v.shop;
    final k = ref.read(kitchenProvider);
    final d = k.dessert;
    final cupcake = d != null && d.type == DessertType.cupcake;
    bool hasCherry() => d != null && d.decors.any((x) => x.id == 'decor_cherry');
    return switch (s) {
      TutorialStep.board => v.designing && v.room == Room.kitchen,
      TutorialStep.designBase || TutorialStep.base => cupcake,
      TutorialStep.designCream || TutorialStep.cream => k.partFilter == DessertPart.cream || d?.creamId == 'cupcake_cream_strawberry',
      TutorialStep.designPick || TutorialStep.creamPick => d?.creamId == 'cupcake_cream_strawberry',
      TutorialStep.closeCupboard => !k.cupboardOpen,
      TutorialStep.saveRecipe => shop.menu.length > _menuAtStart,
      TutorialStep.exitDesign => !v.designing && v.room == Room.counter,
      TutorialStep.start => shop.order != null,
      TutorialStep.accept => shop.phase == ShopPhase.cooking,
      TutorialStep.kitchen => v.room == Room.kitchen,
      TutorialStep.dough => k.partFilter == DessertPart.dough || d?.doughId == 'cupcake_dough_chocolate',
      TutorialStep.doughPick => d?.doughId == 'cupcake_dough_chocolate',
      TutorialStep.decorTab => k.cupboardTab == CupboardTab.decor || hasCherry(),
      TutorialStep.cherry => k.selectedDecor == 'decor_cherry' || hasCherry(),
      TutorialStep.cherryPlace => hasCherry(),
      TutorialStep.fridge => k.rack.isNotEmpty || (shop.box?.items.isNotEmpty ?? false),
      TutorialStep.box => shop.box != null,
      TutorialStep.boxIn => shop.box?.items.isNotEmpty ?? false,
      TutorialStep.lid => shop.box?.closed ?? false,
      TutorialStep.counter => v.room == Room.counter,
      TutorialStep.pay => shop.phase == ShopPhase.paying || shop.phase == ShopPhase.feedback,
      TutorialStep.card => shop.phase == ShopPhase.feedback,
      TutorialStep.farewell => shop.phase == ShopPhase.waiting,
      _ => false,
    };
  }
}

final tutorialProvider = NotifierProvider<TutorialNotifier, TutorialStep?>(TutorialNotifier.new);
