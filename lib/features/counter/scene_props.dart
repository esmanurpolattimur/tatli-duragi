import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/palette.dart';
import '../../app/scene_look.dart';
import '../../l10n/app_localizations.dart';
import '../../app/motion.dart';

/// Section 3.2 (original theme): the chalkboard opens recipe design.
class Chalkboard extends StatelessWidget {
  const Chalkboard({super.key, required this.look, required this.available, required this.onTap});
  final SceneLook look;
  final bool available;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final light = look.stand.computeLuminance() > .5;
    return Semantics(
      button: true,
      enabled: available,
      label: l.chalkboardLabel,
      excludeSemantics: true,
      child: GestureDetector(
        key: const ValueKey('chalkboard'),
        onTap: onTap,
        child: AnimatedOpacity(
          opacity: available ? 1 : .55,
          duration: motion(context, 200),
          child: SizedBox(
            width: 150,
            height: 170,
            child: CustomPaint(
              painter: _ChalkboardPainter(look),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 20, 22, 52),
                child: Center(
                  child: Text(
                    l.chalkboardText,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 22, height: 1.1, fontWeight: FontWeight.w700, color: light ? Theme2.navy : Colors.white),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ChalkboardPainter extends CustomPainter {
  const _ChalkboardPainter(this.look);
  final SceneLook look;

  @override
  void paint(Canvas canvas, Size s) {
    final frame = Paint()..color = look.standAccent;
    // A-frame legs
    final leg = Paint()
      ..color = look.standAccent
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(s.width * .2, s.height * .5), Offset(s.width * .08, s.height - 4), leg);
    canvas.drawLine(Offset(s.width * .8, s.height * .5), Offset(s.width * .92, s.height - 4), leg);
    final board = RRect.fromLTRBR(8, 8, s.width - 8, s.height - 40, const Radius.circular(8));
    canvas.drawRRect(board, frame);
    canvas.drawRRect(board.deflate(7), Paint()..color = look.stand);
    // a chalk cupcake doodle in the corner
    final chalk = Paint()
      ..color = (look.stand.computeLuminance() > .5 ? Theme2.navy : Colors.white).withValues(alpha: .5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final c = Offset(s.width - 34, s.height - 62);
    canvas.drawArc(Rect.fromCenter(center: c, width: 22, height: 16), math.pi, math.pi, false, chalk);
    canvas.drawPath(Path()..moveTo(c.dx - 9, c.dy)..lineTo(c.dx - 6, c.dy + 10)..lineTo(c.dx + 6, c.dy + 10)..lineTo(c.dx + 9, c.dy), chalk);
  }

  @override
  bool shouldRepaint(_ChalkboardPainter old) => old.look != look;
}

/// Section 3.2 (original theme): the cargo bike takes you to the shop
/// street, only while the shop is closed.
class CargoBike extends StatelessWidget {
  const CargoBike({super.key, required this.look, required this.available, required this.onTap});
  final SceneLook look;
  final bool available;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Semantics(
      button: true,
      enabled: available,
      label: l.cargoBikeLabel,
      excludeSemantics: true,
      child: GestureDetector(
        key: const ValueKey('cargoBike'),
        onTap: onTap,
        child: AnimatedOpacity(
          opacity: available ? 1 : .45,
          duration: motion(context, 200),
          child: SizedBox(width: 210, height: 130, child: CustomPaint(painter: _BikePainter(look, available))),
        ),
      ),
    );
  }
}

class _BikePainter extends CustomPainter {
  const _BikePainter(this.look, this.available);
  final SceneLook look;
  final bool available;

  @override
  void paint(Canvas canvas, Size s) {
    final ink = Paint()
      ..color = Theme2.navy
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    final front = Offset(44, s.height - 30), back = Offset(s.width - 40, s.height - 30);
    for (final w in [front, back]) {
      canvas.drawCircle(w, 26, ink);
      canvas.drawCircle(w, 4, Paint()..color = Theme2.navy);
    }
    // cargo box over the front wheel, in the awning colours
    final box = RRect.fromLTRBR(8, 18, 98, s.height - 52, const Radius.circular(8));
    canvas.drawRRect(box, Paint()..color = look.awning);
    canvas.drawRRect(box, Paint()
      ..color = Theme2.navy
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3);
    final stripe = Paint()..color = look.awningAccent;
    for (var x = 20.0; x < 92; x += 20) {
      canvas.drawRect(Rect.fromLTWH(x, 22, 8, s.height - 78), stripe);
    }
    // frame, seat and handlebar
    final frame = Path()
      ..moveTo(front.dx, front.dy)
      ..lineTo(110, s.height - 34)
      ..lineTo(back.dx, back.dy)
      ..moveTo(110, s.height - 34)
      ..lineTo(s.width - 70, 40)
      ..moveTo(s.width - 70, 40)
      ..lineTo(back.dx, back.dy)
      ..moveTo(108, s.height - 34)
      ..lineTo(104, 22);
    canvas.drawPath(frame, ink);
    canvas.drawLine(const Offset(92, 22), const Offset(118, 18), ink);
    canvas.drawRRect(RRect.fromLTRBR(s.width - 88, 30, s.width - 52, 40, const Radius.circular(5)), Paint()..color = Theme2.cherry);
    if (available) {
      // a small shopping bag tag
      canvas.drawCircle(const Offset(52, 10), 10, Paint()..color = Ui.selected);
    }
  }

  @override
  bool shouldRepaint(_BikePainter old) => old.look != look || old.available != available;
}
