import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';

import '../../app/art.dart';
import '../../app/palette.dart';
import '../../domain/content.dart';
import '../../domain/decorating.dart';
import '../../domain/dessert_shape.dart';
import '../../domain/models.dart';
import '../../domain/tuning.dart';

// Section 15: the drawn layers from assets/art when they are loaded,
// otherwise placeholder shapes from the same geometry the rules use for hit
// tests, so what you see is what the mask accepts either way.

Path _rrect(RRectN r, double s) =>
    Path()..addRRect(RRect.fromLTRBR(r.l * s, r.t * s, r.r * s, r.b * s, Radius.circular(r.radius * s)));

Path _oval(EllipseN e, double s) =>
    Path()..addOval(Rect.fromCenter(center: Offset(e.cx * s, e.cy * s), width: e.rx * 2 * s, height: e.ry * 2 * s));

Path _trap(TrapezoidN t, double s) => Path()
  ..moveTo(t.topL * s, t.top * s)
  ..lineTo(t.topR * s, t.top * s)
  ..lineTo(t.botR * s, t.bottom * s)
  ..lineTo(t.botL * s, t.bottom * s)
  ..close();

Path doughPath(DessertType t, double s) => switch (t) {
      DessertType.eclair => _rrect(EclairShape.dough, s),
      DessertType.cupcake => _trap(CupcakeShape.wrapper, s),
    };

Path creamPath(DessertType t, double s) => switch (t) {
      DessertType.eclair => _rrect(EclairShape.cream, s),
      DessertType.cupcake => Path.combine(
          PathOperation.union,
          Path.combine(PathOperation.union, _oval(CupcakeShape.creamBase, s), _oval(CupcakeShape.creamMid, s)),
          _oval(CupcakeShape.creamTop, s),
        ),
    };

/// The dessert's alpha mask; syrups and sprinkles are clipped to it.
Path maskPath(DessertType t, double s) => Path.combine(PathOperation.union, doughPath(t, s), creamPath(t, s));

/// Decor radius as a share of the dessert canvas.
const double decorRadius = .05;

/// A decor being dragged on the dessert: index into [Dessert.decors] and where it is now.
typedef MovingDecor = ({int index, double x, double y});

class DessertPainter extends CustomPainter {
  DessertPainter(this.content, this.dessert, {this.preview, this.moving, this.shadow = true}) : super(repaint: ArtCatalog.instance.revision);

  final Content content;
  final Dessert dessert;

  /// Stroke still being drawn by the finger.
  final Stroke? preview;
  final MovingDecor? moving;
  final bool shadow;

  @override
  void paint(Canvas canvas, Size size) => paintDessert(canvas, size.width, content, dessert, preview: preview, moving: moving, shadow: shadow);

  @override
  bool shouldRepaint(DessertPainter old) =>
      old.dessert != dessert || old.preview != preview || old.moving != moving || old.content != content;
}

void paintDessert(Canvas canvas, double s, Content content, Dessert d, {Stroke? preview, MovingDecor? moving, bool shadow = true}) {
  final dough = content.ingredient(d.doughId), cream = content.ingredient(d.creamId);
  final doughColor = ingredientColor(dough), creamColor = ingredientColor(cream);

  if (shadow) {
    canvas.drawOval(
      Rect.fromCenter(center: Offset(.5 * s, (d.type == DessertType.eclair ? .72 : .89) * s), width: .8 * s, height: .07 * s),
      Paint()..color = const Color(0x33000000),
    );
  }

  final art = ArtCatalog.instance;
  final full = Rect.fromLTWH(0, 0, s, s);
  void layer(ui.Image img) => canvas.drawImageRect(
        img,
        Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble()),
        full,
        Paint()..filterQuality = FilterQuality.medium,
      );

  // 1. dough
  final dp = doughPath(d.type, s);
  final doughArt = art.dessertLayer(dough.id);
  if (doughArt != null) {
    layer(doughArt);
  } else {
  canvas.drawPath(dp, Paint()..color = doughColor);
  if (d.type == DessertType.cupcake) {
    final w = CupcakeShape.wrapper;
    final pleat = Paint()
      ..color = darker(doughColor, .18)
      ..strokeWidth = .012 * s;
    for (var k = 1; k < 8; k++) {
      final f = k / 8;
      canvas.drawLine(
        Offset((w.topL + (w.topR - w.topL) * f) * s, w.top * s),
        Offset((w.botL + (w.botR - w.botL) * f) * s, w.bottom * s),
        pleat,
      );
    }
  } else {
    final r = EclairShape.dough;
    canvas.drawRRect(
      RRect.fromLTRBR((r.l + .04) * s, (r.b - .07) * s, (r.r - .04) * s, (r.b - .035) * s, Radius.circular(.02 * s)),
      Paint()..color = darker(doughColor, .12),
    );
  }
  canvas.drawPath(dp, Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = .008 * s
    ..color = darker(doughColor, .35));
  }

  // 2. cream
  final cp = creamPath(d.type, s);
  final creamArt = art.dessertLayer(cream.id);
  if (creamArt != null) {
    layer(creamArt);
  } else {
  final powdered = cream.id.contains('powdered');
  canvas.drawPath(cp, Paint()..color = powdered ? creamColor.withValues(alpha: .82) : creamColor);
  canvas.save();
  canvas.clipPath(cp);
  if (powdered) {
    final rnd = Random(7), dot = Paint()..color = const Color(0xFFFFFFFF);
    for (var k = 0; k < 140; k++) {
      canvas.drawCircle(Offset(rnd.nextDouble() * s, rnd.nextDouble() * s), .006 * s, dot);
    }
  }
  if (d.type == DessertType.cupcake) {
    final swirl = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = .012 * s
      ..color = darker(creamColor, .12);
    for (final e in const [CupcakeShape.creamBase, CupcakeShape.creamMid]) {
      canvas.drawArc(
        Rect.fromCenter(center: Offset(e.cx * s, (e.cy - .02) * s), width: e.rx * 1.7 * s, height: e.ry * 1.4 * s),
        .2, pi - .4, false, swirl,
      );
    }
  }
  canvas.drawOval(
    Rect.fromCenter(center: Offset(.4 * s, (d.type == DessertType.eclair ? .41 : .3) * s), width: .16 * s, height: .035 * s),
    Paint()..color = lighter(creamColor, .55).withValues(alpha: .7),
  );
  canvas.restore();
  canvas.drawPath(cp, Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = .007 * s
    ..color = darker(creamColor, .3));
  }

  // 3-4. syrups, then sprinkles, clipped to the mask
  final strokes = [...d.strokes, ?preview];
  canvas.save();
  canvas.clipPath(maskPath(d.type, s));
  for (final st in strokes) {
    final i = content.ingredient(st.id);
    if (i.slot == Slot.syrup) _paintSyrup(canvas, s, i, st);
  }
  for (final st in strokes) {
    final i = content.ingredient(st.id);
    if (i.slot == Slot.sprinkle) _paintSprinkles(canvas, s, i, st);
  }
  canvas.restore();

  // 5. decors in the order they were placed; a moved one is drawn last.
  for (var k = 0; k < d.decors.length; k++) {
    if (moving != null && moving.index == k) continue;
    final p = d.decors[k];
    paintDecor(canvas, content.ingredient(p.id), Offset(p.x * s, p.y * s), decorRadius * s, p.rotation);
  }
  if (moving != null && moving.index < d.decors.length) {
    final p = d.decors[moving.index];
    paintDecor(canvas, content.ingredient(p.id), Offset(moving.x * s, moving.y * s), decorRadius * s * 1.1, p.rotation);
  }
}

void _paintSyrup(Canvas canvas, double s, Ingredient i, Stroke st) {
  final pts = smoothPath(st.points);
  if (pts.isEmpty) return;
  final path = Path()..moveTo(pts.first.$1 * s, pts.first.$2 * s);
  for (final (x, y) in pts.skip(1)) {
    path.lineTo(x * s, y * s);
  }
  final w = Tuning.syrupWidthPx / DessertGeometry.canvasPx * s;
  final c = ingredientColor(i);
  canvas.drawPath(path, Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = w
    ..color = darker(c, .15));
  canvas.drawPath(path, Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = w * .35
    ..color = lighter(c, .4).withValues(alpha: .7));
}

void _paintSprinkles(Canvas canvas, double s, Ingredient i, Stroke st) {
  final palette = sprinklePalette(i);
  final len = 9 / DessertGeometry.canvasPx * s, wid = 3 / DessertGeometry.canvasPx * s;
  for (final p in sprinklePieces(st)) {
    canvas.save();
    canvas.translate(p.x * s, p.y * s);
    canvas.rotate(p.angle);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: len, height: wid), Radius.circular(wid / 2)),
      Paint()..color = palette[p.variant % palette.length],
    );
    canvas.restore();
  }
}

/// A topping: its drawing when loaded, else a simple shape in its colours.
void paintDecor(Canvas canvas, Ingredient i, Offset c, double r, double rotation) {
  final img = ArtCatalog.instance.decor(i.id);
  if (img != null) {
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(rotation);
    // the 256 px tile spans 3.3 radii, so the fruit body matches the placeholder
    canvas.drawImageRect(
      img,
      Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble()),
      Rect.fromCenter(center: Offset.zero, width: r * 3.3, height: r * 3.3),
      Paint()..filterQuality = FilterQuality.medium,
    );
    canvas.restore();
    return;
  }
  final base = ingredientColor(i);
  final cols = [for (final t in i.color) tagColors[t] ?? base];
  final edge = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = r * .12
    ..color = darker(base, .4);
  canvas.save();
  canvas.translate(c.dx, c.dy);
  canvas.rotate(rotation);
  final id = i.id;
  if (id.contains('cherry')) {
    canvas.drawLine(Offset(0, -r * .6), Offset(r * .45, -r * 1.35), Paint()
      ..strokeWidth = r * .14
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFF5B7A2E));
    canvas.drawCircle(Offset.zero, r * .8, Paint()..color = base);
    canvas.drawCircle(Offset.zero, r * .8, edge);
  } else if (id.contains('orange')) {
    canvas.drawCircle(Offset.zero, r, Paint()..color = base);
    canvas.drawCircle(Offset.zero, r * .82, Paint()..color = lighter(base, .35));
    final seg = Paint()
      ..strokeWidth = r * .08
      ..color = base;
    for (var k = 0; k < 8; k++) {
      final a = k * pi / 4;
      canvas.drawLine(Offset.zero, Offset(cos(a) * r * .8, sin(a) * r * .8), seg);
    }
    canvas.drawCircle(Offset.zero, r, edge);
  } else if (id.contains('banana')) {
    canvas.drawCircle(Offset.zero, r * .9, Paint()..color = lighter(base, .45));
    canvas.drawCircle(Offset.zero, r * .9, edge..color = darker(base, .15));
    final dot = Paint()..color = darker(base, .5);
    for (var k = 0; k < 3; k++) {
      canvas.drawCircle(Offset(cos(k * 2.1) * r * .3, sin(k * 2.1) * r * .3), r * .08, dot);
    }
  } else if (id.contains('blueberry')) {
    canvas.drawCircle(Offset.zero, r * .62, Paint()..color = base);
    canvas.drawCircle(Offset(-r * .18, -r * .2), r * .14, Paint()..color = lighter(base, .5));
    canvas.drawCircle(Offset.zero, r * .62, edge);
  } else if (id.contains('hazelnut')) {
    final rect = Rect.fromCenter(center: Offset.zero, width: r * 1.5, height: r * 1.8);
    canvas.drawOval(rect, Paint()..color = base);
    canvas.drawOval(rect, edge);
    canvas.drawLine(Offset(0, -r * .9), Offset(0, -r * .4), edge);
  } else if (id.contains('gummy')) {
    canvas.drawCircle(Offset(-r * .45, -r * .55), r * .3, Paint()..color = cols.first);
    canvas.drawCircle(Offset(r * .45, -r * .55), r * .3, Paint()..color = cols.first);
    canvas.drawCircle(Offset.zero, r * .75, Paint()..color = cols.first);
    canvas.drawCircle(Offset(0, r * .15), r * .35, Paint()..color = cols.last.withValues(alpha: .9));
  } else if (id.contains('strawberry')) {
    final p = Path()
      ..moveTo(-r * .85, -r * .45)
      ..quadraticBezierTo(0, -r * .9, r * .85, -r * .45)
      ..quadraticBezierTo(r * .5, r * .6, 0, r)
      ..quadraticBezierTo(-r * .5, r * .6, -r * .85, -r * .45)
      ..close();
    canvas.drawPath(p, Paint()..color = base);
    canvas.drawPath(p, edge);
    canvas.drawOval(Rect.fromCenter(center: Offset(0, -r * .62), width: r * 1.1, height: r * .35), Paint()..color = const Color(0xFF5E9E45));
  } else if (id.contains('mint')) {
    final p = Path()
      ..moveTo(0, -r)
      ..quadraticBezierTo(r * .9, -r * .1, 0, r)
      ..quadraticBezierTo(-r * .9, -r * .1, 0, -r)
      ..close();
    canvas.drawPath(p, Paint()..color = base);
    canvas.drawLine(Offset(0, -r * .8), Offset(0, r * .8), edge..strokeWidth = r * .07);
  } else {
    canvas.drawCircle(Offset.zero, r * .8, Paint()..color = base);
    canvas.drawCircle(Offset.zero, r * .8, edge);
  }
  canvas.restore();
}

/// Shelf picture of a sprinkle or syrup.
void paintStrokeIcon(Canvas canvas, double s, Ingredient i) {
  if (i.slot == Slot.sprinkle) {
    final pal = sprinklePalette(i);
    canvas.drawOval(Rect.fromCenter(center: Offset(.5 * s, .62 * s), width: .8 * s, height: .55 * s), Paint()..color = const Color(0xFFFFFFFF));
    final rnd = Random(i.id.hashCode);
    for (var k = 0; k < 26; k++) {
      final a = rnd.nextDouble() * 2 * pi, rr = sqrt(rnd.nextDouble());
      canvas.save();
      canvas.translate(.5 * s + cos(a) * rr * .3 * s, .62 * s + sin(a) * rr * .18 * s);
      canvas.rotate(rnd.nextDouble() * pi);
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: .13 * s, height: .045 * s), Radius.circular(.02 * s)),
        Paint()..color = pal[k % pal.length],
      );
      canvas.restore();
    }
  } else {
    final c = ingredientColor(i);
    final body = RRect.fromLTRBR(.28 * s, .3 * s, .72 * s, .92 * s, Radius.circular(.1 * s));
    canvas.drawRRect(body, Paint()..color = c);
    canvas.drawRRect(body, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = .025 * s
      ..color = darker(c, .4));
    canvas.drawRRect(RRect.fromLTRBR(.4 * s, .1 * s, .6 * s, .32 * s, Radius.circular(.04 * s)), Paint()..color = const Color(0xFFEDE6DC));
    canvas.drawRRect(RRect.fromLTRBR(.34 * s, .5 * s, .66 * s, .72 * s, Radius.circular(.03 * s)), Paint()..color = const Color(0xFFFFFFFF));
  }
}
