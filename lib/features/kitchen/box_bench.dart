import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/palette.dart';
import '../../domain/shop.dart';
import '../../l10n/app_localizations.dart';
import '../../state/game_state.dart';
import '../../state/providers.dart';
import '../counter/figures.dart';
import 'kitchen_widgets.dart';
import '../../app/motion.dart';

/// Rack slot being dragged into the box.
class RackDrag {
  const RackDrag(this.index);
  final int index;
}

/// Section 6: the box on the kitchen counter. Desserts are dragged in from
/// the rack; tapping one puts it back. The lid closes by sliding it down.
class BoxBench extends ConsumerStatefulWidget {
  const BoxBench({super.key});
  @override
  ConsumerState<BoxBench> createState() => _BoxBenchState();
}

class _BoxBenchState extends ConsumerState<BoxBench> {
  double _lidDrag = 0;
  static const double _lidTravel = 140;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final shop = ref.watch(gameProvider).shop;
    final game = ref.read(gameProvider.notifier);
    final content = ref.watch(contentProvider);
    final box = shop.box;
    final width = box == null ? 0.0 : 200.0 + 96 * box.size;
    final ordering = shop.phase == ShopPhase.cooking;

    if (box == null) {
      return SizedBox(
        height: 420,
        child: Center(child: Text(ordering ? l.boxPickHint : l.noticeNoOrder, style: hintStyle)),
      );
    }

    final figure = BoxFigure(
      key: const ValueKey('boxFigure'),
      content: content,
      color: box.color,
      size: box.size,
      items: box.items,
      width: width,
      lidDrop: box.closed ? 1 : (_lidDrag / _lidTravel).clamp(0, .95),
    );

    return SizedBox(
      height: 420,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(box.closed ? l.boxClosed : l.boxDropHint, style: hintStyle),
          const SizedBox(height: 14),
          DragTarget<RackDrag>(
            onAcceptWithDetails: (d) => game.rackToBox(d.data.index),
            builder: (context, cand, _) => GestureDetector(
              // Slide the lid down to close the box.
              onVerticalDragUpdate: box.closed ? null : (d) => setState(() => _lidDrag = (_lidDrag + d.delta.dy).clamp(0, _lidTravel)),
              onVerticalDragEnd: box.closed
                  ? null
                  : (_) {
                      if (_lidDrag > _lidTravel * .6) game.closeBox();
                      setState(() => _lidDrag = 0);
                    },
              onTapUp: box.closed
                  ? null
                  : (d) {
                      // Tap a dessert to put it back on the rack.
                      final x = d.localPosition.dx / width;
                      var at = 0;
                      for (var i = 0; i < box.items.length; i++) {
                        final span = content.spaceOf(box.items[i].type);
                        final left = .08 + .84 * at / box.size, right = .08 + .84 * (at + span) / box.size;
                        if (x >= left && x <= right) {
                          game.boxToRack(i);
                          return;
                        }
                        at += span;
                      }
                    },
              child: Container(
                decoration: BoxDecoration(
                  color: cand.isNotEmpty ? Ui.selected.withValues(alpha: .3) : null,
                  borderRadius: BorderRadius.circular(18),
                ),
                // Section 15: closing the lid makes the box (and its ribbon) hop.
                child: TweenAnimationBuilder<double>(
                  key: ValueKey('hop_${box.closed}'),
                  tween: Tween(begin: box.closed ? 0 : 1, end: 1),
                  duration: motion(context, 420),
                  builder: (context, v, child) => Transform.translate(offset: Offset(0, -18 * math.sin(math.pi * v)), child: child),
                  child: figure,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (!box.closed)
            PillButton(key: const ValueKey('closeLid'), label: l.boxClose, icon: Icons.inventory_2_rounded, color: Theme2.cherry, onPressed: game.closeBox),
        ],
      ),
    );
  }
}
