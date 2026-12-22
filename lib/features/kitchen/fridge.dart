import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/palette.dart';
import '../../domain/models.dart';
import '../../domain/tuning.dart';
import '../../l10n/app_localizations.dart';
import '../../state/kitchen_state.dart';
import '../../state/providers.dart';
import '../../domain/shop.dart';
import '../../state/game_state.dart';
import 'box_bench.dart';
import 'grill.dart';
import 'kitchen_widgets.dart';

/// Left panel: dessert bases, or the boxing rack of finished desserts.
class Fridge extends ConsumerWidget {
  const Fridge({super.key});

  static const double openWidth = 260;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final s = ref.watch(kitchenProvider);
    final k = ref.read(kitchenProvider.notifier);
    final game = ref.read(gameProvider.notifier);
    ref.watch(gameProvider);
    final content = ref.watch(contentProvider);
    final owned = ref.watch(ownedIngredientsProvider);

    Dessert? baseFor(DessertType t) {
      String? first(Slot slot) => content.ingredients.values.where((i) => i.slot == slot && i.fits(t) && owned.contains(i.id)).firstOrNull?.id;
      final d = first(Slot.dough), c = first(Slot.cream);
      return d == null || c == null ? null : Dessert(type: t, doughId: d, creamId: c);
    }

    final body = switch (s.fridgeTab) {
      FridgeTab.desserts => ListView(
          padding: const EdgeInsets.fromLTRB(14, 4, 14, 14),
          children: [
            for (final t in DessertType.values)
              if (baseFor(t) case final base?)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Draggable<BaseDrag>(
                    data: BaseDrag(t),
                    dragAnchorStrategy: pointerDragAnchorStrategy,
                    feedback: centredFeedback(context, 200, DessertView(content, base, size: 200)),
                    child: SizedBox(
                      height: 170,
                      child: ShelfTile(
                        key: ValueKey('base_${t.name}'),
                        picture: DessertView(content, base, size: 130),
                        label: dessertTypeName(l, t),
                        onTap: () => k.placeBase(t),
                      ),
                    ),
                  ),
                ),
          ],
        ),
      FridgeTab.boxing => s.rack.isEmpty
          ? Center(child: Text(l.rackEmpty, style: hintStyle))
          : GridView.count(
              crossAxisCount: 2,
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: .72,
              children: [
                for (var i = 0; i < s.rack.length; i++)
                  () {
                    final d = Dessert.fromJson((jsonDecode(s.rack[i]) as Map).cast<String, Object?>());
                    return Draggable<RackDrag>(
                      data: RackDrag(i),
                      dragAnchorStrategy: pointerDragAnchorStrategy,
                      feedback: centredFeedback(context, 140, DessertView(content, d, size: 140)),
                      child: ShelfTile(
                        key: ValueKey('rack_$i'),
                        picture: DessertView(content, d, size: 76, shadow: false),
                        label: '${i + 1}/${Tuning.rackSlots}',
                        // With a box out, a tap boxes the dessert; otherwise it goes back to the grill.
                        onTap: () => game.shop.box != null && !game.shop.box!.closed && game.shop.phase == ShopPhase.cooking
                            ? game.rackToBox(i)
                            : k.takeFromRack(i),
                      ),
                    );
                  }(),
              ],
            ),
    };

    return DragTarget<GrillDessertDrag>(
      onAcceptWithDetails: (_) => k.storeToRack(),
      builder: (context, cand, _) => Container(
        decoration: BoxDecoration(
          color: cand.isNotEmpty ? Color.lerp(Ui.fridge, Ui.selected, .3) : Ui.fridge,
          border: const Border(right: BorderSide(color: Ui.fridgeEdge, width: 4)),
          boxShadow: const [BoxShadow(color: Color(0x22000000), blurRadius: 8, offset: Offset(3, 0))],
        ),
        child: Row(
          children: [
            Expanded(
              child: ClipRect(
                child: OverflowBox(
                  alignment: Alignment.centerLeft,
                  minWidth: openWidth - 56 - 4,
                  maxWidth: openWidth - 56 - 4,
                  child: Column(
                    children: [
                      const SizedBox(height: 18),
                      Text(s.fridgeTab == FridgeTab.desserts ? l.fridgeDesserts : l.fridgeBoxing,
                          style: labelStyle.copyWith(fontSize: 24)),
                      const SizedBox(height: 10),
                      Expanded(child: body),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: PillButton(
                          key: const ValueKey('fridgeSwitch'),
                          label: s.fridgeTab == FridgeTab.desserts ? l.fridgeShowBoxing : l.fridgeShowDesserts,
                          color: Ui.fridgeEdge,
                          onPressed: () => k.setFridgeTab(s.fridgeTab == FridgeTab.desserts ? FridgeTab.boxing : FridgeTab.desserts),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            PanelHandle(label: l.openFridge, onTap: k.toggleFridge, color: Ui.fridgeEdge),
          ],
        ),
      ),
    );
  }
}
