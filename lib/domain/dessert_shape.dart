import 'models.dart';

/// Placeholder dessert geometry in a 0-1 square, shared by hit tests (here)
/// and drawing/clipping (UI). The final art will ship an 800x800 alpha mask;
/// until then this analytic shape is the mask.
abstract final class DessertGeometry {
  /// Size of the dessert canvas on the grill, in 1280x720 design pixels.
  /// Sprinkle spacing and minimum stroke length are measured against it, so
  /// a saved dessert looks the same at any screen size.
  static const double canvasPx = 360;
}

enum DessertPart { dough, cream }

/// Rounded rectangle in normalised units.
class RRectN {
  const RRectN(this.l, this.t, this.r, this.b, this.radius);
  final double l, t, r, b, radius;

  bool contains(double x, double y) {
    if (x < l || x > r || y < t || y > b) return false;
    final cx = x < l + radius ? l + radius : (x > r - radius ? r - radius : x);
    final cy = y < t + radius ? t + radius : (y > b - radius ? b - radius : y);
    final dx = x - cx, dy = y - cy;
    return dx * dx + dy * dy <= radius * radius;
  }
}

class EllipseN {
  const EllipseN(this.cx, this.cy, this.rx, this.ry);
  final double cx, cy, rx, ry;
  bool contains(double x, double y) {
    final dx = (x - cx) / rx, dy = (y - cy) / ry;
    return dx * dx + dy * dy <= 1;
  }
}

/// Trapezoid with horizontal top and bottom edges.
class TrapezoidN {
  const TrapezoidN(this.top, this.topL, this.topR, this.bottom, this.botL, this.botR);
  final double top, topL, topR, bottom, botL, botR;
  bool contains(double x, double y) {
    if (y < top || y > bottom) return false;
    final f = (y - top) / (bottom - top);
    return x >= topL + (botL - topL) * f && x <= topR + (botR - topR) * f;
  }
}

abstract final class EclairShape {
  static const dough = RRectN(.08, .44, .92, .70, .13);
  static const cream = RRectN(.11, .37, .89, .53, .08);
}

abstract final class CupcakeShape {
  static const wrapper = TrapezoidN(.56, .24, .76, .88, .31, .69);
  static const creamBase = EllipseN(.5, .53, .30, .12);
  static const creamMid = EllipseN(.5, .44, .24, .14);
  static const creamTop = EllipseN(.5, .32, .11, .10);
}

/// Which part of the dessert is at (x, y), cream first since it sits on top.
DessertPart? partAt(DessertType t, double x, double y) {
  switch (t) {
    case DessertType.eclair:
      if (EclairShape.cream.contains(x, y)) return DessertPart.cream;
      if (EclairShape.dough.contains(x, y)) return DessertPart.dough;
    case DessertType.cupcake:
      if (CupcakeShape.creamTop.contains(x, y) || CupcakeShape.creamMid.contains(x, y) || CupcakeShape.creamBase.contains(x, y)) {
        return DessertPart.cream;
      }
      if (CupcakeShape.wrapper.contains(x, y)) return DessertPart.dough;
  }
  return null;
}

/// The alpha mask: decors dropped outside go back to the shelf.
bool insideMask(DessertType t, double x, double y) => partAt(t, x, y) != null;
