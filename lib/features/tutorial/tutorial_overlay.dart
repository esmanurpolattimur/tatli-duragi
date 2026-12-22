import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/palette.dart';
import '../../l10n/app_localizations.dart';
import '../kitchen/kitchen_widgets.dart';
import 'tutorial_state.dart';

/// Section 14: everything but the target is darkened and cannot be touched;
/// the target gets a yellow frame and an arrow; a card says what to do.
///
/// Targets are found by their ValueKey anywhere under [root] (the game and
/// its dialogs), so the game's widgets need no tutorial code.
class TutorialOverlay extends ConsumerStatefulWidget {
  const TutorialOverlay({super.key, required this.root});
  final GlobalKey root;

  @override
  ConsumerState<TutorialOverlay> createState() => _TutorialOverlayState();
}

class _TutorialOverlayState extends ConsumerState<TutorialOverlay> with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  List<Rect> _holes = const [];
  Rect? _focus;
  double _t = 0;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((elapsed) {
      if (!mounted) return;
      final (holes, focus) = _measure();
      final t = elapsed.inMilliseconds / 1000;
      final moved = focus != _focus || holes.length != _holes.length || !_sameRects(holes, _holes);
      final bounce = !(MediaQuery.maybeDisableAnimationsOf(context) ?? false);
      if (moved || bounce) {
        setState(() {
          _holes = holes;
          _focus = focus;
          _t = bounce ? t : 0;
        });
      }
    });
  }

  static bool _sameRects(List<Rect> a, List<Rect> b) {
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  /// Rects of the step's targets, relative to this overlay.
  (List<Rect>, Rect?) _measure() {
    final step = ref.read(tutorialProvider);
    final me = context.findRenderObject();
    final rootCtx = widget.root.currentContext;
    if (step == null || me is! RenderBox || !me.hasSize || rootCtx == null) return (const [], null);
    final found = <String, Rect>{};
    bool wanted(Object? key) {
      if (key is! ValueKey) return false;
      final v = key.value;
      if (v is! String) return false;
      return step.targets.any((t) => t == v || (t.endsWith('*') && v.startsWith(t.substring(0, t.length - 1))));
    }

    void visit(Element e) {
      if (wanted(e.widget.key)) {
        final ro = e.renderObject;
        if (ro is RenderBox && ro.attached && ro.hasSize) {
          final topLeft = ro.localToGlobal(Offset.zero, ancestor: me);
          found['${(e.widget.key! as ValueKey).value}'] = topLeft & ro.size;
        }
      }
      e.visitChildElements(visit);
    }

    rootCtx.visitChildElements(visit);
    final holes = <Rect>[];
    Rect? focus;
    for (final t in step.targets) {
      final matches = [for (final e in found.entries) if (e.key == t || (t.endsWith('*') && e.key.startsWith(t.substring(0, t.length - 1)))) e.value];
      if (matches.isEmpty) continue;
      holes.addAll(matches);
      focus = matches.first; // the last present target wins
    }
    return (step.info ? const <Rect>[] : holes, focus);
  }

  @override
  Widget build(BuildContext context) {
    final step = ref.watch(tutorialProvider);
    if (step == null) {
      if (_ticker.isActive) _ticker.stop();
      _holes = const [];
      _focus = null;
      return const SizedBox.shrink();
    }
    if (!_ticker.isActive) _ticker.start();
    final l = AppLocalizations.of(context);
    final tut = ref.read(tutorialProvider.notifier);
    final focus = _focus;
    final index = TutorialStep.values.indexOf(step);

    // The card sits away from the target.
    final cardLeft = focus == null ? 380.0 : (focus.center.dx > 640 ? 40.0 : 720.0);
    final cardTop = focus == null ? 250.0 : (focus.center.dy > 330 ? 92.0 : 470.0);
    final spot = focus == null ? null : (step.spot ?? Alignment.center).withinRect(focus);

    return Stack(
      children: [
        Positioned.fill(
          child: _HoleBlocker(
            holes: _holes,
            child: CustomPaint(painter: _DimPainter(holes: [..._holes, ?focus], focus: focus, spot: spot, from: Offset(cardLeft + 260, cardTop + 70), t: _t)),
          ),
        ),
        Positioned(
          left: cardLeft,
          top: cardTop,
          width: 520,
          child: Material(
            key: const ValueKey('tutorialCard'),
            color: Theme2.cream,
            elevation: 10,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), border: Border.all(color: Ui.selected, width: 4)),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    const Icon(Icons.school_rounded, color: Theme2.cherry),
                    const SizedBox(width: 8),
                    Expanded(child: Text(l.tutorialTitle, style: labelStyle.copyWith(fontSize: 18, color: Theme2.cherry))),
                    Text('${index + 1}/${TutorialStep.values.length}', style: hintStyle),
                  ]),
                  const SizedBox(height: 8),
                  Text(l.tutorialText(step.name), key: const ValueKey('tutorialText'), style: labelStyle.copyWith(fontSize: 21)),
                  const SizedBox(height: 12),
                  Row(children: [
                    TextButton(
                      key: const ValueKey('tutorialSkip'),
                      style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                      onPressed: tut.skip,
                      child: Text(step == TutorialStep.done ? '' : l.tutorialSkip, style: labelStyle.copyWith(color: Ui.inkSoft)),
                    ),
                    const Spacer(),
                    if (step.info)
                      PillButton(
                        key: const ValueKey('tutorialNext'),
                        label: step == TutorialStep.done ? l.tutorialFinish : l.tutorialNext,
                        color: Theme2.good,
                        onPressed: tut.next,
                      ),
                  ]),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Swallows touches outside the holes; touches inside reach the game.
class _HoleBlocker extends SingleChildRenderObjectWidget {
  const _HoleBlocker({required this.holes, super.child});
  final List<Rect> holes;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderHoleBlocker(holes);

  @override
  void updateRenderObject(BuildContext context, _RenderHoleBlocker r) => r.holes = holes;
}

class _RenderHoleBlocker extends RenderProxyBox {
  _RenderHoleBlocker(this.holes);
  List<Rect> holes;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (!size.contains(position)) return false;
    if (holes.any((h) => h.inflate(4).contains(position))) return false;
    result.add(BoxHitTestEntry(this, position));
    return true;
  }
}

class _DimPainter extends CustomPainter {
  const _DimPainter({required this.holes, required this.focus, required this.spot, required this.from, required this.t});
  final List<Rect> holes;
  final Rect? focus;
  final Offset? spot;
  final Offset from;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    var dim = Path()..addRect(Offset.zero & size);
    for (final h in holes) {
      dim = Path.combine(PathOperation.difference, dim, Path()..addRRect(RRect.fromRectAndRadius(h.inflate(8), const Radius.circular(14))));
    }
    canvas.drawPath(dim, Paint()..color = const Color(0x8C000000));
    final f = focus;
    final p = spot;
    if (f == null || p == null) return;
    canvas.drawRRect(
      RRect.fromRectAndRadius(f.inflate(8), const Radius.circular(14)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..color = Ui.selected,
    );
    // the arrow comes from the card's side and bobs towards the spot
    final dir = (p - from);
    final len = dir.distance;
    if (len < 1) return;
    final u = dir / len;
    final bob = math.sin(t * 5) * 8;
    final tip = p - u * (f.shortestSide < 120 ? 18 : 30) - u * bob;
    final tail = tip - u * 80;
    final paint = Paint()
      ..color = Ui.selected
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(tail, tip - u * 14, paint..color = const Color(0xFF3B2A22));
    canvas.drawLine(tail, tip - u * 14, Paint()
      ..color = Ui.selected
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round);
    final n = Offset(-u.dy, u.dx);
    final head = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo((tip - u * 28 + n * 18).dx, (tip - u * 28 + n * 18).dy)
      ..lineTo((tip - u * 28 - n * 18).dx, (tip - u * 28 - n * 18).dy)
      ..close();
    canvas.drawPath(head, Paint()..color = Ui.selected);
    canvas.drawPath(head, Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = const Color(0xFF3B2A22));
  }

  @override
  bool shouldRepaint(_DimPainter old) => true;
}
