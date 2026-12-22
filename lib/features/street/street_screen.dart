import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/palette.dart';
import '../../domain/market.dart';
import '../../domain/models.dart';
import '../../domain/money.dart';
import '../../l10n/app_localizations.dart';
import '../../state/game_state.dart';
import '../kitchen/kitchen_widgets.dart';
import 'item_text.dart';

enum _Store { pastry, furniture }

enum _PastryTab { ingredients, decor, strokes, boxes }

enum _DessertFilter { eclair, cupcake }

enum _SlotFilter { all, dough, cream }

/// Section 3.5: the shop street. Two shop cards; each item card ends in
/// one of: owned, in use, a price, "Svy N". Details and buying on the right.
class StreetScreen extends ConsumerStatefulWidget {
  const StreetScreen({super.key});
  @override
  ConsumerState<StreetScreen> createState() => _StreetScreenState();
}

class _StreetScreenState extends ConsumerState<StreetScreen> {
  _Store store = _Store.pastry;
  _PastryTab pastryTab = _PastryTab.ingredients;
  _DessertFilter dessertFilter = _DessertFilter.eclair;
  _SlotFilter slotFilter = _SlotFilter.all;
  String furnitureCategory = 'wallpaper';
  (ItemKind, String)? selected;

  List<(ItemKind, String)> _items() {
    final c = ref.read(gameProvider).shop.content;
    if (store == _Store.furniture) {
      return [for (final f in c.furniture.values) if (f.category == furnitureCategory) (ItemKind.furniture, f.id)];
    }
    switch (pastryTab) {
      case _PastryTab.ingredients:
        final t = dessertFilter == _DessertFilter.eclair ? DessertType.eclair : DessertType.cupcake;
        return [
          for (final i in c.ingredients.values)
            if (i.dessert == t &&
                (i.slot == Slot.dough || i.slot == Slot.cream) &&
                (slotFilter == _SlotFilter.all || (slotFilter == _SlotFilter.dough) == (i.slot == Slot.dough)))
              (ItemKind.ingredient, i.id),
        ];
      case _PastryTab.decor:
        return [for (final i in c.ingredients.values) if (i.slot == Slot.decor) (ItemKind.ingredient, i.id)];
      case _PastryTab.strokes:
        return [for (final i in c.ingredients.values) if (i.isStroke) (ItemKind.ingredient, i.id)];
      case _PastryTab.boxes:
        return [for (final b in c.boxes.values) (ItemKind.box, b.id)];
    }
  }

  void _buy(ItemKind kind, String id) {
    final l = AppLocalizations.of(context);
    final game = ref.read(gameProvider.notifier);
    final r = game.buy(kind, id);
    final it = game.shop.item(kind, id)!;
    final text = switch (r) {
      BuyResult.ok => l.boughtItem(itemName(l, kind, id)),
      BuyResult.notEnoughMoney => l.buyNoMoney,
      BuyResult.levelLocked => l.buyLocked(it.level),
      BuyResult.shopOpen => l.noticeStreetClosed,
      _ => '',
    };
    if (r == BuyResult.ok && kind == ItemKind.furniture) game.useFurniture(id);
    if (text.isEmpty) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text, style: const TextStyle(fontSize: 18)), behavior: SnackBarBehavior.floating, width: 460, duration: const Duration(milliseconds: 1600)));
  }

  Widget _tab(String key, String label, bool on, VoidCallback onTap) => Padding(
        padding: const EdgeInsets.only(right: 8, bottom: 8),
        child: ChoiceChip(
          key: ValueKey(key),
          label: Text(label, style: labelStyle.copyWith(fontSize: 18, color: on ? Colors.white : Ui.ink)),
          selected: on,
          showCheckmark: false,
          selectedColor: Theme2.cherry,
          backgroundColor: Colors.white,
          onSelected: (_) => setState(onTap),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final shop = ref.watch(gameProvider).shop;
    final items = _items();
    final sel = selected;

    final tabs = <Widget>[
      if (store == _Store.pastry) ...[
        _tab('pastry_ingredients', l.catIngredients, pastryTab == _PastryTab.ingredients, () => pastryTab = _PastryTab.ingredients),
        _tab('pastry_decor', l.catDecor, pastryTab == _PastryTab.decor, () => pastryTab = _PastryTab.decor),
        _tab('pastry_strokes', l.catStrokes, pastryTab == _PastryTab.strokes, () => pastryTab = _PastryTab.strokes),
        _tab('pastry_boxes', l.catBoxes, pastryTab == _PastryTab.boxes, () => pastryTab = _PastryTab.boxes),
      ] else
        for (final c in shop.content.furnitureCategories) _tab('cat_$c', l.furnitureCategory(c), furnitureCategory == c, () => furnitureCategory = c),
    ];
    final filters = store == _Store.pastry && pastryTab == _PastryTab.ingredients
        ? <Widget>[
            _tab('filter_eclair', l.dessertEclair, dessertFilter == _DessertFilter.eclair, () => dessertFilter = _DessertFilter.eclair),
            _tab('filter_cupcake', l.dessertCupcake, dessertFilter == _DessertFilter.cupcake, () => dessertFilter = _DessertFilter.cupcake),
            const SizedBox(width: 18),
            _tab('filter_all', l.filterAll, slotFilter == _SlotFilter.all, () => slotFilter = _SlotFilter.all),
            _tab('filter_dough', l.headingDough, slotFilter == _SlotFilter.dough, () => slotFilter = _SlotFilter.dough),
            _tab('filter_cream', l.headingCream, slotFilter == _SlotFilter.cream, () => slotFilter = _SlotFilter.cream),
          ]
        : const <Widget>[];

    return Stack(
      children: [
        const Positioned.fill(child: CustomPaint(painter: _StreetBackdrop())),
        Positioned(
          left: 20,
          top: 20,
          bottom: 20,
          width: 210,
          child: Column(children: [
            Text(l.streetTitle, style: labelStyle.copyWith(fontSize: 24, color: Theme2.navy)),
            const SizedBox(height: 12),
            _StoreCard(key: const ValueKey('store_pastry'), label: l.shopPastry, icon: Icons.cake_rounded, on: store == _Store.pastry, onTap: () => setState(() => store = _Store.pastry)),
            const SizedBox(height: 12),
            _StoreCard(key: const ValueKey('store_furniture'), label: l.shopFurniture, icon: Icons.chair_rounded, on: store == _Store.furniture, onTap: () => setState(() => store = _Store.furniture)),
          ]),
        ),
        Positioned(
          left: 250,
          top: 16,
          bottom: 16,
          right: 360,
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: Ui.panel.withValues(alpha: .95), borderRadius: BorderRadius.circular(18), border: Border.all(color: Theme2.navy, width: 3)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(children: tabs),
                if (filters.isNotEmpty) Wrap(children: filters),
                Expanded(
                  child: GridView.count(
                    crossAxisCount: 4,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: .82,
                    children: [
                      for (final (kind, id) in items)
                        _ItemCard(
                          key: ValueKey('item_$id'),
                          kind: kind,
                          id: id,
                          selected: sel == (kind, id),
                          onTap: () => setState(() => selected = (kind, id)),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          right: 16,
          top: 16,
          bottom: 16,
          width: 330,
          child: _Details(selection: sel, onBuy: _buy, onUse: (id) => ref.read(gameProvider.notifier).useFurniture(id)),
        ),
      ],
    );
  }
}

class _StoreCard extends StatelessWidget {
  const _StoreCard({super.key, required this.label, required this.icon, required this.on, required this.onTap});
  final String label;
  final IconData icon;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: on ? Theme2.cherry : Theme2.cream,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Container(
            height: 130,
            width: double.infinity,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), border: Border.all(color: Theme2.navy, width: 3)),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(icon, size: 48, color: on ? Colors.white : Theme2.navy),
              const SizedBox(height: 6),
              Text(label, textAlign: TextAlign.center, style: labelStyle.copyWith(fontSize: 20, color: on ? Colors.white : Theme2.navy)),
            ]),
          ),
        ),
      );
}

/// A coloured sample of an item, drawn from its data.
class ItemSwatch extends StatelessWidget {
  const ItemSwatch({super.key, required this.kind, required this.id, this.size = 64});
  final ItemKind kind;
  final String id;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Consumer(builder: (context, ref, _) {
      final c = ref.watch(gameProvider).shop.content;
      switch (kind) {
        case ItemKind.ingredient:
          final i = c.ingredient(id);
          final colors = i.color.isEmpty ? rainbow : [for (final t in i.color) tagColors[t] ?? ingredientColor(i)];
          return Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: colors.length > 1 ? SweepGradient(colors: [...colors, colors.first]) : null,
              color: colors.length == 1 ? colors.first : null,
              border: Border.all(color: Theme2.navy, width: 2),
            ),
            child: Icon(
              switch (i.slot) {
                Slot.dough => Icons.bakery_dining_rounded,
                Slot.cream => Icons.icecream_rounded,
                Slot.decor => Icons.spa_rounded,
                Slot.sprinkle => Icons.grain_rounded,
                Slot.syrup => Icons.water_drop_rounded,
              },
              size: size * .45,
              color: Colors.white.withValues(alpha: .85),
            ),
          );
        case ItemKind.box:
          return Container(
            width: size,
            height: size * .8,
            decoration: BoxDecoration(color: boxColor(id), borderRadius: BorderRadius.circular(8), border: Border.all(color: Theme2.navy, width: 2)),
            child: Center(child: Container(width: size * .18, color: Theme2.cherry.withValues(alpha: .8))),
          );
        case ItemKind.furniture:
          final f = c.furniture[id]!;
          final cs = [for (final h in f.colors) hexColor(h)];
          return Container(
            width: size,
            height: size,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), border: Border.all(color: Theme2.navy, width: 2), color: cs.isEmpty ? Colors.white : null),
            clipBehavior: Clip.antiAlias,
            child: cs.isEmpty
                ? Icon(Icons.not_interested_rounded, color: Ui.inkSoft, size: size * .5)
                : Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [for (var k = 0; k < 6; k++) Expanded(child: ColoredBox(color: cs[k % cs.length]))]),
          );
      }
    });
  }
}

class _ItemCard extends ConsumerWidget {
  const _ItemCard({super.key, required this.kind, required this.id, required this.selected, required this.onTap});
  final ItemKind kind;
  final String id;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final shop = ref.watch(gameProvider).shop;
    final status = shop.statusOf(kind, id);
    final it = shop.item(kind, id)!;
    final (label, color) = switch (status) {
      ItemStatus.owned => (l.statusOwned, Theme2.good),
      ItemStatus.inUse => (l.statusInUse, Theme2.navy),
      ItemStatus.forSale => (formatCents(it.price), Theme2.cherry),
      ItemStatus.locked => (l.statusLevel(it.level), Ui.inkSoft),
    };
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: selected ? Ui.selected : Ui.cupboardEdge, width: selected ? 4 : 2),
          ),
          child: Column(children: [
            const SizedBox(height: 8),
            Opacity(opacity: status == ItemStatus.locked ? .45 : 1, child: ItemSwatch(kind: kind, id: id, size: 60)),
            const SizedBox(height: 6),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(itemName(l, kind, id), textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: labelStyle.copyWith(fontSize: 18)),
              ),
            ),
            Container(
              key: ValueKey('status_$id'),
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 4),
              decoration: BoxDecoration(color: color, borderRadius: const BorderRadius.vertical(bottom: Radius.circular(11))),
              child: Text(label, textAlign: TextAlign.center, style: labelStyle.copyWith(fontSize: 18, color: Colors.white)),
            ),
          ]),
        ),
      ),
    );
  }
}

class _Details extends ConsumerWidget {
  const _Details({required this.selection, required this.onBuy, required this.onUse});
  final (ItemKind, String)? selection;
  final void Function(ItemKind, String) onBuy;
  final void Function(String) onUse;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final shop = ref.watch(gameProvider).shop;
    final sel = selection;
    final box = BoxDecoration(color: Theme2.cream, borderRadius: BorderRadius.circular(18), border: Border.all(color: Theme2.navy, width: 3));
    if (sel == null) {
      return Container(decoration: box, alignment: Alignment.center, padding: const EdgeInsets.all(20), child: Text(l.pickAnItem, textAlign: TextAlign.center, style: hintStyle));
    }
    final (kind, id) = sel;
    final it = shop.item(kind, id)!;
    final status = shop.statusOf(kind, id);
    final ing = kind == ItemKind.ingredient ? shop.content.ingredient(id) : null;

    Widget tags(String title, List<String> values) => values.isEmpty
        ? const SizedBox.shrink()
        : Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Wrap(spacing: 6, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
              Text('$title:', style: labelStyle.copyWith(fontSize: 18)),
              for (final v in values)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Ui.cupboardEdge)),
                  child: Text(l.tagName(v), style: labelStyle.copyWith(fontSize: 18, fontWeight: FontWeight.w600)),
                ),
            ]),
          );

    return Container(
      decoration: box,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: ItemSwatch(kind: kind, id: id, size: 110)),
          const SizedBox(height: 10),
          Text(itemName(l, kind, id), key: const ValueKey('detailName'), style: labelStyle.copyWith(fontSize: 22, color: Theme2.navy)),
          if (kind == ItemKind.furniture) Text(l.furnitureCategory(shop.content.furniture[id]!.category), style: hintStyle),
          const SizedBox(height: 8),
          if (it.price > 0) Text(formatCents(it.price), style: labelStyle.copyWith(fontSize: 22, color: Theme2.cherry)),
          if (ing != null) Text('${l.perUseCost}: ${formatCents(ing.cost)}', style: labelStyle.copyWith(fontSize: 18, fontWeight: FontWeight.w600)),
          if (ing != null) ...[tags(l.tagFlavor, ing.flavor), tags(l.tagFamily, ing.family), tags(l.tagColor, ing.color)],
          const Spacer(),
          Center(
            child: switch (status) {
              ItemStatus.forSale => PillButton(
                  key: const ValueKey('buyItem'),
                  label: l.buyFor(formatCents(it.price)),
                  icon: Icons.shopping_bag_rounded,
                  color: shop.money >= it.price ? Theme2.good : Ui.inkSoft,
                  onPressed: () => onBuy(kind, id),
                ),
              ItemStatus.locked => Text(l.buyLocked(it.level), style: labelStyle.copyWith(color: Ui.inkSoft)),
              ItemStatus.owned when kind == ItemKind.furniture =>
                PillButton(key: const ValueKey('useItem'), label: l.useItem, icon: Icons.check_rounded, color: Theme2.navy, onPressed: () => onUse(id)),
              ItemStatus.owned => Text(l.statusOwned, style: labelStyle.copyWith(color: Theme2.good)),
              ItemStatus.inUse => Text(l.statusInUse, style: labelStyle.copyWith(color: Theme2.navy)),
            },
          ),
        ],
      ),
    );
  }
}

class _StreetBackdrop extends CustomPainter {
  const _StreetBackdrop();
  @override
  void paint(Canvas canvas, Size s) {
    canvas.drawRect(Offset.zero & s, Paint()..color = const Color(0xFFCFE8EF));
    // shop fronts along the street
    const fronts = [Color(0xFFF6C9A8), Color(0xFFB9D8C2), Color(0xFFE8C6DE), Color(0xFFF3E0A6)];
    for (var k = 0; k < 8; k++) {
      final x = k * s.width / 8;
      canvas.drawRect(Rect.fromLTWH(x, s.height * .15, s.width / 8 - 6, s.height * .6), Paint()..color = fronts[k % 4]);
      canvas.drawRect(Rect.fromLTWH(x + 14, s.height * .35, s.width / 8 - 34, s.height * .2), Paint()..color = const Color(0xFFFFFFFF).withValues(alpha: .6));
    }
    canvas.drawRect(Rect.fromLTWH(0, s.height * .75, s.width, s.height * .25), Paint()..color = const Color(0xFFD8C9B0));
    final cobble = Paint()..color = const Color(0xFFC6B597);
    var row = 0;
    for (var y = s.height * .78; y < s.height; y += 24, row++) {
      final shift = row.isEven ? 0.0 : 18.0;
      for (var x = -18.0; x < s.width; x += 36) {
        canvas.drawRRect(RRect.fromLTRBR(x + shift, y, x + shift + 30, y + 18, const Radius.circular(6)), cobble);
      }
    }
  }

  @override
  bool shouldRepaint(_StreetBackdrop old) => false;
}
