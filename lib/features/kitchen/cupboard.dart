import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/palette.dart';
import '../../domain/dessert_shape.dart';
import '../../domain/models.dart';
import '../../l10n/app_localizations.dart';
import '../../domain/boxing.dart';
import '../../domain/rules.dart';
import '../../domain/shop.dart';
import '../../state/game_state.dart';
import '../../state/kitchen_state.dart';
import '../../state/providers.dart';
import 'kitchen_widgets.dart';
import '../../app/motion.dart';

/// Right panel: doughs and creams, toppings, sprinkles and syrups.
/// (The boxes tab arrives with orders in stage 3.)
class Cupboard extends ConsumerWidget {
  const Cupboard({super.key});

  static const double openWidth = 430;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final s = ref.watch(kitchenProvider);
    final k = ref.read(kitchenProvider.notifier);
    final content = ref.watch(contentProvider);
    final owned = ref.watch(ownedIngredientsProvider);
    final d = s.dessert;
    final shop = ref.watch(gameProvider).shop;
    final game = ref.read(gameProvider.notifier);
    // The boxes tab only exists while there is an order (section 3.3).
    final hasOrder = shop.phase == ShopPhase.cooking && shop.order != null;
    final current = s.cupboardTab == CupboardTab.boxes && !hasOrder ? CupboardTab.doughCream : s.cupboardTab;

    List<Ingredient> shelf(Slot slot) => [
          for (final i in content.ingredients.values)
            if (i.slot == slot && owned.contains(i.id) && (d == null || i.fits(d.type))) i,
        ];

    Widget grid(List<Widget> tiles) => GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: .78,
          children: tiles,
        );

    Widget heading(String t) => Padding(padding: const EdgeInsets.fromLTRB(4, 8, 0, 8), child: Text(t, style: labelStyle.copyWith(fontSize: 20)));

    final List<Widget> items;
    switch (current) {
      case CupboardTab.doughCream:
        if (d == null) {
          items = [Padding(padding: const EdgeInsets.all(24), child: Text(l.hintNoDessertShelf, style: hintStyle))];
        } else {
          final showDough = s.partFilter != DessertPart.cream, showCream = s.partFilter != DessertPart.dough;
          items = [
            if (showDough) ...[
              heading(l.headingDough),
              grid([
                for (final i in shelf(Slot.dough))
                  ShelfTile(
                    key: ValueKey('shelf_${i.id}'),
                    picture: DessertView(content, d.copyWith(doughId: i.id, decors: const [], strokes: const []), size: 96, shadow: false),
                    label: l.ingredientName(i.id),
                    selected: d.doughId == i.id,
                    onTap: () => k.pickDough(i.id),
                  ),
              ]),
            ],
            if (showCream) ...[
              heading(l.headingCream),
              grid([
                for (final i in shelf(Slot.cream))
                  ShelfTile(
                    key: ValueKey('shelf_${i.id}'),
                    picture: DessertView(content, d.copyWith(creamId: i.id, decors: const [], strokes: const []), size: 96, shadow: false),
                    label: l.ingredientName(i.id),
                    selected: d.creamId == i.id,
                    onTap: () => k.pickCream(i.id),
                  ),
              ]),
            ],
          ];
        }
      case CupboardTab.decor:
        items = [
          grid([
            for (final i in shelf(Slot.decor))
              Draggable<DecorDrag>(
                data: DecorDrag(i.id),
                dragAnchorStrategy: pointerDragAnchorStrategy,
                feedback: centredFeedback(context, 40, DecorView(i, size: 40)),
                child: ShelfTile(
                  key: ValueKey('shelf_${i.id}'),
                  picture: DecorView(i, size: 72),
                  label: l.ingredientName(i.id),
                  selected: s.selectedDecor == i.id,
                  onTap: () => k.toggleSelectedDecor(i.id),
                ),
              ),
          ]),
        ];
      case CupboardTab.boxes:
        final box = shop.box;
        final order = shop.order;
        final need = order == null ? 1 : boxSizeFor(order.lines.fold(0, (a, line) => a + content.spaceOf(line.type) * line.quantity));
        final size = box?.size ?? need;
        items = [
          heading(l.boxSize),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final n in Rules.boxSizes)
              Padding(
                padding: EdgeInsets.zero,
                child: ChoiceChip(
                  key: ValueKey('boxSize_$n'),
                  label: Text('$n×1', style: labelStyle),
                  selected: size == n,
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
                  onSelected: box == null || box.closed ? null : (_) => game.chooseBox(box.color, n),
                ),
              ),
          ]),
          const SizedBox(height: 8),
          grid([
            for (final id in (shop.ownedBoxes.toList()..sort()))
              ShelfTile(
                key: ValueKey('box_$id'),
                picture: Container(
                  width: 70,
                  height: 52,
                  decoration: BoxDecoration(color: boxColor(id), borderRadius: BorderRadius.circular(8), border: Border.all(color: Theme2.navy, width: 2)),
                ),
                label: l.boxColorName(id),
                selected: box?.color == id,
                onTap: box != null && box.closed ? null : () => game.chooseBox(id, size),
              ),
          ]),
        ];
      case CupboardTab.strokes:
        items = [
          grid([
            for (final i in [...shelf(Slot.sprinkle), ...shelf(Slot.syrup)])
              ShelfTile(
                key: ValueKey('shelf_${i.id}'),
                picture: StrokeIconView(i, size: 80),
                label: l.ingredientName(i.id),
                selected: s.strokeTool == i.id,
                onTap: () => k.toggleStrokeTool(i.id),
              ),
          ]),
        ];
    }

    Widget tab(CupboardTab t, String label, IconData icon) {
      final on = current == t;
      return Expanded(
        child: Semantics(
          button: true,
          selected: on,
          label: label,
          excludeSemantics: true,
          child: GestureDetector(
            key: ValueKey('tab_${t.name}'),
            onTap: () => k.setCupboardTab(t),
            child: AnimatedContainer(
              duration: motion(context, 150),
              height: 88,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                color: on ? Ui.shelf : Ui.cupboard,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                border: Border.all(color: Ui.cupboardEdge, width: on ? 3 : 1.5),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, color: Ui.ink, size: 22),
                  Text(label, maxLines: 2, textAlign: TextAlign.center, overflow: TextOverflow.ellipsis, style: labelStyle.copyWith(fontSize: 18, height: 1.05)),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      decoration: const BoxDecoration(
        color: Ui.cupboard,
        border: Border(left: BorderSide(color: Ui.cupboardEdge, width: 4)),
        boxShadow: [BoxShadow(color: Color(0x22000000), blurRadius: 8, offset: Offset(-3, 0))],
      ),
      child: Row(
        children: [
          PanelHandle(key: const ValueKey('cupboardHandle'), label: l.openCupboard, onTap: k.toggleCupboard, color: Ui.cupboardEdge),
          Expanded(
            child: ClipRect(
              child: OverflowBox(
                alignment: Alignment.centerLeft,
                minWidth: openWidth - 56 - 4,
                maxWidth: openWidth - 56 - 4,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(0, 14, 14, 14),
                  child: Column(
                    children: [
                      Row(children: [
                        tab(CupboardTab.doughCream, l.cupboardDoughCream, Icons.cake_outlined),
                        tab(CupboardTab.decor, l.cupboardDecor, Icons.local_florist_outlined),
                        tab(CupboardTab.strokes, l.cupboardStrokes, Icons.water_drop_outlined),
                        if (hasOrder) tab(CupboardTab.boxes, l.boxesTab, Icons.inventory_2_outlined),
                      ]),
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Ui.shelf.withValues(alpha: .6),
                            border: Border.all(color: Ui.cupboardEdge, width: 3),
                            borderRadius: const BorderRadius.vertical(bottom: Radius.circular(14)),
                          ),
                          child: ListView(padding: const EdgeInsets.all(10), children: items),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
