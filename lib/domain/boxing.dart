import 'content.dart';
import 'models.dart';
import 'rules.dart';

enum BoxResult { ok, noRoom, closed, missingWarned }

/// Section 6: one box for the whole order. Sizes 1x1, 2x1, 3x1; an eclair
/// takes 2 spaces, a cupcake 1. Immutable: every change returns a new box.
class GiftBox {
  const GiftBox({required this.color, required this.size, this.items = const [], this.closed = false, this.warnedMissing = false})
      : assert(size >= 1 && size <= 3);

  final String color;
  final int size;
  final List<Dessert> items;
  final bool closed;

  /// The player was told desserts are missing; closing again is allowed.
  final bool warnedMissing;

  static bool validSize(int s) => Rules.boxSizes.contains(s);

  int used(Content c) => items.fold(0, (a, d) => a + c.spaceOf(d.type));
  int free(Content c) => size - used(c);
  bool fits(Content c, Dessert d) => !closed && c.spaceOf(d.type) <= free(c);

  GiftBox _with({List<Dessert>? items, bool? closed, bool? warnedMissing}) => GiftBox(
        color: color,
        size: size,
        items: items ?? this.items,
        closed: closed ?? this.closed,
        warnedMissing: warnedMissing ?? this.warnedMissing,
      );

  /// A dessert that does not fit goes back to the rack: the caller keeps it.
  (GiftBox, BoxResult) add(Content c, Dessert d) {
    if (closed) return (this, BoxResult.closed);
    if (!fits(c, d)) return (this, BoxResult.noRoom);
    return (_with(items: [...items, d]), BoxResult.ok);
  }

  (GiftBox, Dessert?) removeAt(int i) {
    if (closed || i < 0 || i >= items.length) return (this, null);
    final list = [...items];
    final d = list.removeAt(i);
    return (_with(items: list), d);
  }

  /// Closing with fewer desserts than [ordered] warns once first.
  (GiftBox, BoxResult) close(int ordered) {
    if (closed) return (this, BoxResult.closed);
    if (items.length < ordered && !warnedMissing) return (_with(warnedMissing: true), BoxResult.missingWarned);
    return (_with(closed: true), BoxResult.ok);
  }

  GiftBox resize(Content c, int newSize) {
    if (closed || !validSize(newSize) || used(c) > newSize) return this;
    return GiftBox(color: color, size: newSize, items: items, warnedMissing: warnedMissing);
  }

  GiftBox recolor(String newColor) =>
      closed ? this : GiftBox(color: newColor, size: size, items: items, warnedMissing: warnedMissing);
}

/// Smallest box size that holds [space] spaces.
int boxSizeFor(int space) => Rules.boxSizes.firstWhere((s) => s >= space, orElse: () => Rules.largestBox);
