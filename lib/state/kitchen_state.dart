import 'dart:convert';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/dessert_shape.dart';
import '../domain/kitchen_editor.dart';
import '../domain/models.dart';
import '../domain/tuning.dart';
import 'providers.dart';

enum FridgeTab { desserts, boxing }

enum CupboardTab { doughCream, decor, strokes, boxes }

class KitchenState {
  const KitchenState({
    this.dessert,
    this.canUndo = false,
    this.canRedo = false,
    this.rack = const [],
    this.fridgeTab = FridgeTab.desserts,
    this.cupboardTab = CupboardTab.doughCream,
    this.fridgeOpen = true,
    this.cupboardOpen = false,
    this.partFilter,
    this.strokeTool,
    this.selectedDecor,
    this.notice,
    this.noticeSeq = 0,
  });

  final Dessert? dessert;
  final bool canUndo, canRedo;

  /// Finished desserts waiting in the fridge, stored as JSON exactly as a
  /// save file would hold them.
  final List<String> rack;
  final FridgeTab fridgeTab;
  final CupboardTab cupboardTab;
  final bool fridgeOpen, cupboardOpen;

  /// Set after tapping the dough or the cream: the cupboard shows only that.
  final DessertPart? partFilter;

  /// Sprinkle or syrup being applied.
  final String? strokeTool;

  /// "Pick, then tap the dessert" alternative to dragging a topping.
  final String? selectedDecor;
  final EditResult? notice;
  final int noticeSeq;

  KitchenState copyWith({
    Dessert? Function()? dessert,
    bool? canUndo,
    bool? canRedo,
    List<String>? rack,
    FridgeTab? fridgeTab,
    CupboardTab? cupboardTab,
    bool? fridgeOpen,
    bool? cupboardOpen,
    DessertPart? Function()? partFilter,
    String? Function()? strokeTool,
    String? Function()? selectedDecor,
    EditResult? notice,
    int? noticeSeq,
  }) =>
      KitchenState(
        dessert: dessert != null ? dessert() : this.dessert,
        canUndo: canUndo ?? this.canUndo,
        canRedo: canRedo ?? this.canRedo,
        rack: rack ?? this.rack,
        fridgeTab: fridgeTab ?? this.fridgeTab,
        cupboardTab: cupboardTab ?? this.cupboardTab,
        fridgeOpen: fridgeOpen ?? this.fridgeOpen,
        cupboardOpen: cupboardOpen ?? this.cupboardOpen,
        partFilter: partFilter != null ? partFilter() : this.partFilter,
        strokeTool: strokeTool != null ? strokeTool() : this.strokeTool,
        selectedDecor: selectedDecor != null ? selectedDecor() : this.selectedDecor,
        notice: notice ?? this.notice,
        noticeSeq: noticeSeq ?? this.noticeSeq,
      );
}

class KitchenNotifier extends Notifier<KitchenState> {
  late DessertEditor _editor;
  final Random _rng = Random();

  @override
  KitchenState build() {
    _editor = DessertEditor(ref.watch(contentProvider), owned: ref.read(ownedIngredientsProvider));
    // Bought ingredients reach the cupboard without losing what is on the grill.
    ref.listen(ownedIngredientsProvider, (_, owned) => _editor.owned = owned);
    return const KitchenState();
  }

  /// Copies the editor into the state and reports non-ok results.
  EditResult _apply(EditResult r, {KitchenState Function(KitchenState s)? onOk}) {
    var s = state.copyWith(dessert: () => _editor.dessert, canUndo: _editor.canUndo, canRedo: _editor.canRedo);
    if (_editor.dessert == null) s = s.copyWith(partFilter: () => null);
    if (r == EditResult.ok && onOk != null) s = onOk(s);
    if (r != EditResult.ok) s = s.copyWith(notice: r, noticeSeq: s.noticeSeq + 1);
    state = s;
    return r;
  }

  void _notice(EditResult r) => state = state.copyWith(notice: r, noticeSeq: state.noticeSeq + 1);

  EditResult placeBase(DessertType t) => _apply(
        _editor.placeBase(t),
        onOk: (s) => s.copyWith(cupboardOpen: true, cupboardTab: CupboardTab.doughCream, partFilter: () => null),
      );

  void tapPart(DessertPart part) => state = state.copyWith(
        cupboardOpen: true,
        cupboardTab: CupboardTab.doughCream,
        partFilter: () => part,
        strokeTool: () => null,
      );

  EditResult pickDough(String id) => _apply(_editor.setDough(id));
  EditResult pickCream(String id) => _apply(_editor.setCream(id));

  EditResult dropDecor(String id, double x, double y) =>
      _apply(_editor.addDecor(id, x, y, rotation: (_rng.nextDouble() - .5) * .6));

  EditResult moveDecor(int index, double x, double y) => _apply(_editor.moveDecor(index, x, y));

  int? decorAt(double x, double y) => _editor.decorAt(x, y);

  EditResult addStroke(List<(double, double)> points) {
    final tool = state.strokeTool;
    if (tool == null) return EditResult.notAllowed;
    return _apply(_editor.addStroke(Stroke(id: tool, points: points, seed: _rng.nextInt(1 << 30))));
  }

  void toggleStrokeTool(String id) => state = state.copyWith(
        strokeTool: () => state.strokeTool == id ? null : id,
        selectedDecor: () => null,
      );

  void toggleSelectedDecor(String id) => state = state.copyWith(
        selectedDecor: () => state.selectedDecor == id ? null : id,
        strokeTool: () => null,
      );

  EditResult undo() => _apply(_editor.undo());
  EditResult redo() => _apply(_editor.redo());
  EditResult trash() => _apply(_editor.trash());

  /// Puts the finished dessert on the fridge's boxing rack.
  EditResult storeToRack() {
    if (_editor.dessert == null) return _apply(EditResult.noDessert);
    if (state.rack.length >= Tuning.rackSlots) {
      _notice(EditResult.rackFull);
      return EditResult.rackFull;
    }
    final d = _editor.takeOut()!;
    state = state.copyWith(
      rack: [...state.rack, jsonEncode(d.toJson())],
      fridgeTab: FridgeTab.boxing,
      fridgeOpen: true,
      partFilter: () => null,
      strokeTool: () => null,
      selectedDecor: () => null,
    );
    return _apply(EditResult.ok);
  }

  /// Puts a stored dessert back on the grill.
  EditResult takeFromRack(int index) {
    if (_editor.dessert != null) {
      _notice(EditResult.grillBusy);
      return EditResult.grillBusy;
    }
    final d = Dessert.fromJson((jsonDecode(state.rack[index]) as Map).cast<String, Object?>());
    final r = _editor.load(d);
    if (r == EditResult.ok) state = state.copyWith(rack: [...state.rack]..removeAt(index));
    return _apply(r, onOk: (s) => s.copyWith(cupboardOpen: true, fridgeTab: FridgeTab.desserts, cupboardTab: CupboardTab.doughCream));
  }

  /// Recipe design starts at the bases with an empty grill.
  void startDesign() {
    clearGrill();
    state = state.copyWith(fridgeTab: FridgeTab.desserts, fridgeOpen: true, cupboardTab: CupboardTab.doughCream);
  }

  /// Empties the grill without a notice (leaving design mode, recipe saved).
  void clearGrill() {
    _editor.trash();
    _apply(EditResult.ok);
  }

  void startOrder() => state = state.copyWith(fridgeTab: FridgeTab.desserts, fridgeOpen: true, cupboardTab: CupboardTab.doughCream);

  int get rackCapacity => Tuning.rackSlots;

  /// Used by boxing: the dessert moved into the box.
  void removeFromRack(int index) => state = state.copyWith(rack: [...state.rack]..removeAt(index));

  /// Used by boxing: a dessert taken out of the box goes back to the rack.
  void addToRack(Dessert d) => state = state.copyWith(rack: [...state.rack, jsonEncode(d.toJson())]);

  void setFridgeTab(FridgeTab t) => state = state.copyWith(fridgeTab: t, fridgeOpen: true);
  void setCupboardTab(CupboardTab t) => state = state.copyWith(
        cupboardTab: t,
        cupboardOpen: true,
        partFilter: () => null,
        strokeTool: () => t == CupboardTab.strokes ? state.strokeTool : null,
        selectedDecor: () => t == CupboardTab.decor ? state.selectedDecor : null,
      );
  void toggleFridge() => state = state.copyWith(fridgeOpen: !state.fridgeOpen);
  void toggleCupboard() => state = state.copyWith(cupboardOpen: !state.cupboardOpen);
}

final kitchenProvider = NotifierProvider<KitchenNotifier, KitchenState>(KitchenNotifier.new);
