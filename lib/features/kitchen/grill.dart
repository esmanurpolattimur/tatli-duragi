import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/palette.dart';
import '../../domain/dessert_shape.dart';
import '../../domain/kitchen_editor.dart';
import '../../domain/models.dart';
import '../../l10n/app_localizations.dart';
import '../../state/kitchen_state.dart';
import '../../state/providers.dart';
import 'dessert_painter.dart';
import 'kitchen_widgets.dart';
import '../../app/motion.dart';

/// The wire grill with the dessert canvas: accepts bases and toppings,
/// draws strokes, moves placed toppings, and can be dragged to the bin.
class Grill extends ConsumerStatefulWidget {
  const Grill({super.key});

  static const double canvas = DessertGeometry.canvasPx;

  @override
  ConsumerState<Grill> createState() => _GrillState();
}

class _GrillState extends ConsumerState<Grill> {
  final GlobalKey _canvasKey = GlobalKey(debugLabel: 'dessertCanvas');
  List<(double, double)>? _stroke;
  MovingDecor? _moving;

  (double, double) _norm(Offset local) => (local.dx / Grill.canvas, local.dy / Grill.canvas);

  (double, double)? _globalToNorm(Offset global) {
    final box = _canvasKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return null;
    return _norm(box.globalToLocal(global));
  }

  void _accept(Object? data, Offset global) {
    final k = ref.read(kitchenProvider.notifier);
    if (data is BaseDrag) {
      k.placeBase(data.type);
    } else if (data is DecorDrag) {
      final p = _globalToNorm(global);
      if (p != null) k.dropDecor(data.id, p.$1, p.$2);
    }
  }

  void _onTapUp(TapUpDetails d) {
    final s = ref.read(kitchenProvider);
    final dessert = s.dessert;
    if (dessert == null) return;
    final (x, y) = _norm(d.localPosition);
    final k = ref.read(kitchenProvider.notifier);
    if (s.selectedDecor != null) {
      k.dropDecor(s.selectedDecor!, x, y);
      return;
    }
    final part = partAt(dessert.type, x, y);
    if (part != null) k.tapPart(part);
  }

  void _onPanStart(DragStartDetails d) {
    final s = ref.read(kitchenProvider);
    if (s.dessert == null) return;
    final (x, y) = _norm(d.localPosition);
    final idx = ref.read(kitchenProvider.notifier).decorAt(x, y);
    setState(() {
      if (idx != null) {
        _moving = (index: idx, x: x, y: y);
      } else if (s.strokeTool != null) {
        _stroke = [(x, y)];
      }
    });
  }

  void _onPanUpdate(DragUpdateDetails d) {
    final (x, y) = _norm(d.localPosition);
    setState(() {
      if (_moving != null) _moving = (index: _moving!.index, x: x, y: y);
      _stroke?.add((x, y));
    });
  }

  void _onPanEnd(DragEndDetails _) {
    final k = ref.read(kitchenProvider.notifier);
    if (_moving != null) k.moveDecor(_moving!.index, _moving!.x, _moving!.y);
    if (_stroke != null) k.addStroke(_stroke!);
    setState(() {
      _moving = null;
      _stroke = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final content = ref.watch(contentProvider);
    final s = ref.watch(kitchenProvider);
    final l = AppLocalizations.of(context);
    final dessert = s.dessert;

    final Widget canvas = SizedBox.square(
      key: _canvasKey,
      dimension: Grill.canvas,
      child: dessert == null
          ? Center(child: Padding(padding: const EdgeInsets.all(40), child: Text(l.hintEmptyGrill, textAlign: TextAlign.center, style: hintStyle)))
          : GestureDetector(
              onTapUp: _onTapUp,
              onPanStart: _onPanStart,
              onPanUpdate: _onPanUpdate,
              onPanEnd: _onPanEnd,
              // Section 15: a dropped piece squashes a little and settles (180 ms).
              child: TweenAnimationBuilder<double>(
                key: ValueKey('squash_${dessert.type.name}_${dessert.decors.length}'),
                tween: Tween(begin: 0, end: 1),
                duration: motion(context, 180),
                builder: (context, v, child) {
                  final k = math.sin(math.pi * v);
                  return Transform(
                    alignment: Alignment.bottomCenter,
                    transform: Matrix4.diagonal3Values(1 + .04 * k, 1 - .06 * k, 1),
                    child: child,
                  );
                },
                child: CustomPaint(
                  key: const ValueKey('dessertPaint'),
                  size: const Size.square(Grill.canvas),
                  painter: DessertPainter(
                    content,
                    dessert,
                    moving: _moving,
                    preview: _stroke != null && s.strokeTool != null ? Stroke(id: s.strokeTool!, points: List.of(_stroke!)) : null,
                  ),
                ),
              ),
            ),
    );

    return DragTarget<Object>(
      onWillAcceptWithDetails: (d) => d.data is BaseDrag || d.data is DecorDrag,
      onAcceptWithDetails: (d) => _accept(d.data, d.offset),
      builder: (context, candidates, _) => Container(
        width: 410,
        height: 410,
        decoration: BoxDecoration(
          color: candidates.isNotEmpty ? Ui.selected.withValues(alpha: .25) : null,
          borderRadius: BorderRadius.circular(24),
        ),
        child: CustomPaint(
          painter: const _WireGrillPainter(),
          child: Center(
            child: dessert == null
                ? canvas
                : LongPressDraggable<GrillDessertDrag>(
                    data: const GrillDessertDrag(),
                    dragAnchorStrategy: pointerDragAnchorStrategy,
                    feedback: centredFeedback(context, 200, DessertView(content, dessert, size: 200)),
                    childWhenDragging: Opacity(opacity: .3, child: canvas),
                    child: canvas,
                  ),
          ),
        ),
      ),
    );
  }
}

class _WireGrillPainter extends CustomPainter {
  const _WireGrillPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCenter(center: size.center(Offset.zero), width: size.width - 20, height: size.height * .62);
    final rr = RRect.fromRectAndRadius(rect.translate(0, size.height * .1), const Radius.circular(18));
    canvas.drawRRect(rr.shift(const Offset(0, 8)), Paint()..color = const Color(0x22000000));
    final wire = Paint()
      ..color = Ui.grill
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke;
    canvas.drawRRect(rr, wire..strokeWidth = 7);
    wire.strokeWidth = 3;
    for (var x = rr.left + 24; x < rr.right - 10; x += 24) {
      canvas.drawLine(Offset(x, rr.top + 4), Offset(x, rr.bottom - 4), wire);
    }
    for (var y = rr.top + 30; y < rr.bottom - 10; y += 34) {
      canvas.drawLine(Offset(rr.left + 4, y), Offset(rr.right - 4, y), wire);
    }
  }

  @override
  bool shouldRepaint(_WireGrillPainter old) => false;
}

/// The bin to the left of the grill. Tap or drop the dessert on it.
class TrashBin extends ConsumerWidget {
  const TrashBin({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final has = ref.watch(kitchenProvider.select((s) => s.dessert != null));
    return DragTarget<GrillDessertDrag>(
      onAcceptWithDetails: (_) => ref.read(kitchenProvider.notifier).trash(),
      builder: (context, cand, _) => Semantics(
        button: true,
        enabled: has,
        label: l.trash,
        excludeSemantics: true,
        child: GestureDetector(
          onTap: has ? () => ref.read(kitchenProvider.notifier).trash() : null,
          child: AnimatedScale(
            scale: cand.isNotEmpty ? 1.15 : 1,
            duration: motion(context, 150),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 92,
                  height: 110,
                  decoration: BoxDecoration(
                    color: cand.isNotEmpty ? const Color(0xFFE88B8B) : const Color(0xFFB7C4C9),
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(10), bottom: Radius.circular(22)),
                    border: Border.all(color: const Color(0xFF7D8D93), width: 3),
                  ),
                  child: const Icon(Icons.delete_outline_rounded, size: 46, color: Colors.white),
                ),
                const SizedBox(height: 6),
                Text(l.trash, style: labelStyle),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String noticeText(AppLocalizations l, EditResult r) => switch (r) {
      EditResult.outsideMask => l.noticeOutsideMask,
      EditResult.decorRemoved => l.noticeDecorRemoved,
      EditResult.decorLimit => l.noticeDecorLimit,
      EditResult.strokeTooShort => l.noticeStrokeTooShort,
      EditResult.grillBusy => l.noticeGrillBusy,
      EditResult.noDessert => l.noticeNoDessert,
      EditResult.rackFull => l.noticeRackFull,
      EditResult.notAllowed => l.noticeNotAllowed,
      EditResult.ok || EditResult.nothingToUndo => '',
    };

/// Base cards are dragged from the fridge; [DessertType] picks the shape.
String dessertTypeName(AppLocalizations l, DessertType t) => switch (t) {
      DessertType.eclair => l.dessertEclair,
      DessertType.cupcake => l.dessertCupcake,
    };
