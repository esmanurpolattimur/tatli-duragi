import 'dart:math';

import 'dessert_shape.dart';
import 'models.dart';
import 'tuning.dart';

/// One sprinkle grain, in normalised dessert coordinates.
class SprinklePiece {
  const SprinklePiece(this.x, this.y, this.angle, this.variant);
  final double x, y, angle;

  /// 0-5, picks a colour from the sprinkle's palette.
  final int variant;
}

/// Length of a stroke path in design pixels.
double strokeLengthPx(List<(double, double)> pts, {double canvasPx = DessertGeometry.canvasPx}) {
  var len = 0.0;
  for (var i = 1; i < pts.length; i++) {
    final (x0, y0) = pts[i - 1];
    final (x1, y1) = pts[i];
    len += sqrt((x1 - x0) * (x1 - x0) + (y1 - y0) * (y1 - y0));
  }
  return len * canvasPx;
}

/// A stroke counts as applied once it has been spread at least 40 px.
bool isStrokeLongEnough(List<(double, double)> pts) => strokeLengthPx(pts) >= Tuning.minStrokePx;

/// Sprinkles along the finger path: one grain every 8 px, each moved up to
/// +-10 px. The stroke's [Stroke.seed] makes the result identical every time.
List<SprinklePiece> sprinklePieces(Stroke s, {double canvasPx = DessertGeometry.canvasPx}) {
  final pts = s.points;
  if (pts.isEmpty) return const [];
  final rng = Random(s.seed);
  final step = Tuning.sprinkleStepPx / canvasPx, jit = Tuning.sprinkleJitterPx / canvasPx;
  final out = <SprinklePiece>[];
  void emit(double x, double y) => out.add(SprinklePiece(
        x + (rng.nextDouble() * 2 - 1) * jit,
        y + (rng.nextDouble() * 2 - 1) * jit,
        rng.nextDouble() * pi,
        rng.nextInt(6),
      ));
  var (px, py) = pts.first;
  emit(px, py);
  var carry = 0.0;
  for (var i = 1; i < pts.length; i++) {
    final (x1, y1) = pts[i];
    var dx = x1 - px, dy = y1 - py;
    var seg = sqrt(dx * dx + dy * dy);
    while (carry + seg >= step) {
      final t = (step - carry) / seg;
      px += dx * t;
      py += dy * t;
      emit(px, py);
      dx = x1 - px;
      dy = y1 - py;
      seg = sqrt(dx * dx + dy * dy);
      carry = 0;
    }
    carry += seg;
    px = x1;
    py = y1;
  }
  return out;
}

/// Smooths a syrup path (Chaikin corner cutting, two passes) so it can be
/// drawn as a soft 9 px line.
List<(double, double)> smoothPath(List<(double, double)> pts, {int passes = 2}) {
  var p = pts;
  for (var k = 0; k < passes && p.length > 2; k++) {
    final q = <(double, double)>[p.first];
    for (var i = 0; i < p.length - 1; i++) {
      final (x0, y0) = p[i];
      final (x1, y1) = p[i + 1];
      q.add((.75 * x0 + .25 * x1, .75 * y0 + .25 * y1));
      q.add((.25 * x0 + .75 * x1, .25 * y0 + .75 * y1));
    }
    q.add(p.last);
    p = q;
  }
  return p;
}

/// Drops points closer than [minPx] so saved strokes stay small.
List<(double, double)> thinPath(List<(double, double)> pts, {double minPx = 2, double canvasPx = DessertGeometry.canvasPx}) {
  if (pts.length < 3) return pts;
  final min2 = (minPx / canvasPx) * (minPx / canvasPx);
  final out = <(double, double)>[pts.first];
  for (final p in pts.skip(1)) {
    final (x0, y0) = out.last;
    final dx = p.$1 - x0, dy = p.$2 - y0;
    if (dx * dx + dy * dy >= min2) out.add(p);
  }
  if (out.last != pts.last) out.add(pts.last);
  return out;
}
