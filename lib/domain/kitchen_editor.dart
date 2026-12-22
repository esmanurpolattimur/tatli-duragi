import 'content.dart';
import 'decorating.dart';
import 'dessert_shape.dart';
import 'models.dart';
import 'tuning.dart';

enum EditResult { ok, noDessert, grillBusy, outsideMask, decorRemoved, decorLimit, strokeTooShort, notAllowed, nothingToUndo, rackFull }

/// The dessert on the grill and its undo/redo history (section 4).
/// Pure Dart so every rule can be unit tested.
class DessertEditor {
  DessertEditor(this.content, {required this.owned});

  final Content content;
  Set<String> owned;

  Dessert? _dessert;
  final List<Dessert?> _undo = [];
  final List<Dessert?> _redo = [];

  Dessert? get dessert => _dessert;
  bool get canUndo => _undo.isNotEmpty;
  bool get canRedo => _redo.isNotEmpty;

  void _commit(Dessert? next) {
    _undo.add(_dessert);
    if (_undo.length > Tuning.undoDepth) _undo.removeAt(0);
    _redo.clear();
    _dessert = next;
  }

  List<Ingredient> ownedFor(DessertType t, Slot s) => [
        for (final i in content.ingredients.values)
          if (i.slot == s && i.fits(t) && owned.contains(i.id)) i,
      ];

  bool _usable(String id, DessertType t, Slot s) {
    final i = content.ingredients[id];
    return i != null && i.slot == s && i.fits(t) && owned.contains(id);
  }

  /// Step 1: a base from the fridge, with the first owned dough and cream.
  EditResult placeBase(DessertType t) {
    if (_dessert != null) return EditResult.grillBusy;
    final doughs = ownedFor(t, Slot.dough), creams = ownedFor(t, Slot.cream);
    if (doughs.isEmpty || creams.isEmpty) return EditResult.notAllowed;
    _commit(Dessert(type: t, doughId: doughs.first.id, creamId: creams.first.id));
    return EditResult.ok;
  }

  EditResult setDough(String id) {
    final d = _dessert;
    if (d == null) return EditResult.noDessert;
    if (!_usable(id, d.type, Slot.dough)) return EditResult.notAllowed;
    if (d.doughId == id) return EditResult.ok;
    _commit(d.copyWith(doughId: id));
    return EditResult.ok;
  }

  EditResult setCream(String id) {
    final d = _dessert;
    if (d == null) return EditResult.noDessert;
    if (!_usable(id, d.type, Slot.cream)) return EditResult.notAllowed;
    if (d.creamId == id) return EditResult.ok;
    _commit(d.copyWith(creamId: id));
    return EditResult.ok;
  }

  int decorCount(String id) => _dessert?.decors.where((p) => p.id == id).length ?? 0;

  /// A decor dropped at (x, y). Outside the mask it goes back to the shelf.
  EditResult addDecor(String id, double x, double y, {double rotation = 0}) {
    final d = _dessert;
    if (d == null) return EditResult.noDessert;
    if (!_usable(id, d.type, Slot.decor)) return EditResult.notAllowed;
    if (!insideMask(d.type, x, y)) return EditResult.outsideMask;
    if (decorCount(id) >= Tuning.maxDecorPlacements) return EditResult.decorLimit;
    _commit(d.copyWith(decors: [...d.decors, PlacedDecor(id: id, x: x, y: y, rotation: rotation)]));
    return EditResult.ok;
  }

  /// A placed decor dragged again. Dropped outside the dessert it is removed.
  EditResult moveDecor(int index, double x, double y) {
    final d = _dessert;
    if (d == null) return EditResult.noDessert;
    if (index < 0 || index >= d.decors.length) return EditResult.notAllowed;
    final list = [...d.decors];
    if (!insideMask(d.type, x, y)) {
      list.removeAt(index);
      _commit(d.copyWith(decors: list));
      return EditResult.decorRemoved;
    }
    final old = list.removeAt(index);
    list.add(PlacedDecor(id: old.id, x: x, y: y, rotation: old.rotation)); // moved piece comes to the front
    _commit(d.copyWith(decors: list));
    return EditResult.ok;
  }

  /// Index of the top-most decor within [radius] (normalised) of (x, y).
  int? decorAt(double x, double y, {double radius = .07}) {
    final d = _dessert;
    if (d == null) return null;
    for (var i = d.decors.length - 1; i >= 0; i--) {
      final p = d.decors[i];
      final dx = p.x - x, dy = p.y - y;
      if (dx * dx + dy * dy <= radius * radius) return i;
    }
    return null;
  }

  /// A finished sprinkle or syrup stroke. Shorter than 40 px it does not count.
  EditResult addStroke(Stroke s) {
    final d = _dessert;
    if (d == null) return EditResult.noDessert;
    final i = content.ingredients[s.id];
    if (i == null || !i.isStroke || !i.fits(d.type) || !owned.contains(s.id)) return EditResult.notAllowed;
    if (!isStrokeLongEnough(s.points)) return EditResult.strokeTooShort;
    _commit(d.copyWith(strokes: [...d.strokes, Stroke(id: s.id, points: thinPath(s.points), seed: s.seed)]));
    return EditResult.ok;
  }

  /// Dragged to the bin. Can be undone.
  EditResult trash() {
    if (_dessert == null) return EditResult.noDessert;
    _commit(null);
    return EditResult.ok;
  }

  EditResult undo() {
    if (_undo.isEmpty) return EditResult.nothingToUndo;
    _redo.add(_dessert);
    _dessert = _undo.removeLast();
    return EditResult.ok;
  }

  EditResult redo() {
    if (_redo.isEmpty) return EditResult.nothingToUndo;
    _undo.add(_dessert);
    _dessert = _redo.removeLast();
    return EditResult.ok;
  }

  /// Puts a stored dessert back on the grill with a fresh history.
  EditResult load(Dessert d) {
    if (_dessert != null) return EditResult.grillBusy;
    _dessert = d;
    _undo.clear();
    _redo.clear();
    return EditResult.ok;
  }

  /// Takes the dessert off the grill (to the boxing rack). History is cleared.
  Dessert? takeOut() {
    final d = _dessert;
    _dessert = null;
    _undo.clear();
    _redo.clear();
    return d;
  }
}
