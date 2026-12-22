import 'dart:math';

import 'package:flutter/material.dart';

import '../../app/art.dart';
import '../../app/palette.dart';
import '../../domain/content.dart';
import '../../domain/models.dart';
import '../kitchen/dessert_painter.dart';

enum Mood { neutral, happy, sad }

/// A customer: their drawing for the mood when it is loaded (section 15),
/// otherwise a rounded body and head in their tint with a face for the mood.
class CustomerFigure extends StatelessWidget {
  const CustomerFigure({super.key, required this.tint, this.id, this.mood = Mood.neutral, this.size = 300});
  final Color tint;
  final String? id;
  final Mood mood;
  final double size;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
        valueListenable: ArtCatalog.instance.revision,
        builder: (context, _, _) {
          final img = id == null ? null : ArtCatalog.instance.customer(id!, mood.name);
          return img == null
              ? CustomPaint(size: Size(size, size * 1.2), painter: _CustomerPainter(tint, mood))
              : RawImage(image: img, width: size, height: size * 1.2, fit: BoxFit.fill, filterQuality: FilterQuality.medium);
        },
      );
}

class _CustomerPainter extends CustomPainter {
  _CustomerPainter(this.tint, this.mood);
  final Color tint;
  final Mood mood;

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * .018
      ..color = Theme2.navy
      ..strokeCap = StrokeCap.round;
    final body = RRect.fromLTRBR(w * .18, h * .5, w * .82, h * 1.05, Radius.circular(w * .2));
    canvas.drawRRect(body, Paint()..color = tint);
    canvas.drawRRect(body, line);
    final skin = Color.lerp(const Color(0xFFF5D3B8), tint, .08)!;
    final head = Offset(w * .5, h * .33);
    canvas.drawCircle(head, w * .2, Paint()..color = skin);
    canvas.drawCircle(head, w * .2, line);
    // hair cap in a darker tint
    canvas.drawArc(Rect.fromCircle(center: head, radius: w * .205), pi, pi, true, Paint()..color = darker(tint, .45));
    canvas.drawArc(Rect.fromCircle(center: head, radius: w * .205), pi, pi, false, line);
    // eyes
    final eye = Paint()..color = Theme2.navy;
    final ey = head.dy + w * .04;
    if (mood == Mood.happy) {
      for (final dx in [-.07, .07]) {
        canvas.drawArc(Rect.fromCenter(center: Offset(head.dx + w * dx, ey), width: w * .06, height: w * .05), pi, pi, false, line);
      }
    } else {
      canvas.drawCircle(Offset(head.dx - w * .07, ey), w * .018, eye);
      canvas.drawCircle(Offset(head.dx + w * .07, ey), w * .018, eye);
    }
    // cheeks
    final cheek = Paint()..color = const Color(0x55E8857A);
    canvas.drawCircle(Offset(head.dx - w * .12, ey + w * .05), w * .03, cheek);
    canvas.drawCircle(Offset(head.dx + w * .12, ey + w * .05), w * .03, cheek);
    // mouth
    final my = head.dy + w * .11;
    final mouth = Rect.fromCenter(center: Offset(head.dx, my), width: w * .1, height: w * .06);
    switch (mood) {
      case Mood.happy:
        canvas.drawArc(mouth, 0, pi, false, line);
      case Mood.sad:
        canvas.drawArc(mouth.translate(0, w * .03), pi, pi, false, line);
      case Mood.neutral:
        canvas.drawLine(Offset(head.dx - w * .04, my), Offset(head.dx + w * .04, my), line);
    }
  }

  @override
  bool shouldRepaint(_CustomerPainter o) => o.tint != tint || o.mood != mood;
}

/// A box with its desserts. The lid is half see-through (section 15);
/// [lidDrop] 0..1 slides the lid down over the base.
class BoxFigure extends StatelessWidget {
  const BoxFigure({super.key, required this.content, required this.color, required this.size, required this.items, this.closed = false, this.width = 360, this.lidDrop});
  final Content content;
  final String color;
  final int size;
  final List<Dessert> items;
  final bool closed;
  final double width;
  final double? lidDrop;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size(width, width * .62), painter: _BoxPainter(content, color, size, items, lidDrop ?? (closed ? 1 : 0)));
}

/// Where slot [i] of a box with [size] spaces sits, as a share of the width.
Rect boxSlotRect(int size, int start, int span, Size s) {
  final inner = Rect.fromLTRB(s.width * .08, s.height * .2, s.width * .92, s.height * .92);
  final w = inner.width / size;
  return Rect.fromLTWH(inner.left + w * start, inner.top, w * span, inner.height);
}

class _BoxPainter extends CustomPainter {
  _BoxPainter(this.content, this.color, this.size, this.items, this.lid) : super(repaint: ArtCatalog.instance.revision);
  final Content content;
  final String color;
  final int size;
  final List<Dessert> items;
  final double lid;

  @override
  void paint(Canvas canvas, Size s) {
    final c = boxColor(color);
    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = Theme2.navy;
    final base = RRect.fromLTRBR(s.width * .04, s.height * .15, s.width * .96, s.height * .96, const Radius.circular(14));
    canvas.drawRRect(base, Paint()..color = c);
    canvas.drawRRect(base.deflate(s.width * .03), Paint()..color = lighter(c, .5));
    canvas.drawRRect(base, outline);
    // slot dividers
    final div = Paint()
      ..color = darker(c, .2)
      ..strokeWidth = 2;
    // Dividers between free spaces only, not under a two-space eclair.
    final covered = <int>{};
    var pos = 0;
    for (final d in items) {
      final span = content.spaceOf(d.type);
      for (var k = pos + 1; k < pos + span; k++) {
        covered.add(k);
      }
      pos += span;
    }
    for (var k = 1; k < size; k++) {
      if (covered.contains(k)) continue;
      final x = boxSlotRect(size, k, 0, s).left;
      canvas.drawLine(Offset(x, s.height * .24), Offset(x, s.height * .88), div);
    }
    // desserts, left to right
    var at = 0;
    for (final d in items) {
      final span = content.spaceOf(d.type);
      final r = boxSlotRect(size, at, span, s);
      final side = min(r.width * (span == 1 ? 1.0 : .62), r.height) * 1.08;
      canvas.save();
      canvas.translate(r.center.dx - side / 2, r.center.dy - side / 2);
      paintDessert(canvas, side, content, d, shadow: false);
      canvas.restore();
      at += span;
    }
    if (lid > 0) {
      final drop = (1 - lid) * -s.height * .9;
      final lr = base.shift(Offset(0, drop));
      canvas.drawRRect(lr, Paint()..color = c.withValues(alpha: .55));
      canvas.drawRRect(lr, outline);
      if (lid >= 1) {
        // ribbon
        final rib = Paint()..color = Theme2.cherry;
        canvas.drawRect(Rect.fromLTWH(s.width * .47, lr.top, s.width * .06, lr.height), rib);
        canvas.drawRect(Rect.fromLTWH(lr.left, s.height * .52, lr.width, s.height * .07), rib);
        canvas.drawOval(Rect.fromCenter(center: Offset(s.width * .44, s.height * .5), width: s.width * .1, height: s.height * .12), rib);
        canvas.drawOval(Rect.fromCenter(center: Offset(s.width * .56, s.height * .5), width: s.width * .1, height: s.height * .12), rib);
      }
    }
  }

  @override
  bool shouldRepaint(_BoxPainter o) => true;
}
