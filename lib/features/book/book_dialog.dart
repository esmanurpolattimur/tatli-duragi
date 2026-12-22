import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/dialogue_text.dart';
import '../../app/palette.dart';
import '../../app/scene_look.dart';
import '../../domain/models.dart';
import '../../domain/progression.dart';
import '../../domain/money.dart';
import '../../domain/recipe_book.dart';
import '../../domain/tuning.dart';
import '../../l10n/app_localizations.dart';
import '../../state/game_state.dart';
import '../counter/figures.dart';
import '../kitchen/kitchen_widgets.dart';
import 'recipe_name_dialog.dart';

enum BookTab { menu, customers, gifts, info }

/// Section 3.4: a spiral notebook with four coloured tabs. Open as a
/// dialog, so the clock and patience stop while it is open.
Future<void> openBook(BuildContext context) => showDialog<void>(context: context, builder: (_) => const BookDialog());

class BookDialog extends ConsumerStatefulWidget {
  const BookDialog({super.key});
  @override
  ConsumerState<BookDialog> createState() => _BookDialogState();
}

class _BookDialogState extends ConsumerState<BookDialog> {
  BookTab tab = BookTab.menu;

  static const Map<BookTab, Color> tabColors = {
    BookTab.menu: Color(0xFFF29B8B),
    BookTab.customers: Color(0xFF8DC7A6),
    BookTab.gifts: Color(0xFFF2C46B),
    BookTab.info: Color(0xFF8EAEDC),
  };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final names = {BookTab.menu: l.bookTabMenu, BookTab.customers: l.bookTabCustomers, BookTab.gifts: l.bookTabGifts, BookTab.info: l.bookTabInfo};
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: SizedBox(
        width: 1060,
        height: 600,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              const SizedBox(width: 70),
              for (final t in BookTab.values)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: Material(
                    color: tabColors[t],
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                    child: InkWell(
                      key: ValueKey('book_${t.name}'),
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                      onTap: () => setState(() => tab = t),
                      child: Container(
                        height: tab == t ? 52 : 48,
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Text(names[t]!, style: labelStyle.copyWith(fontSize: 18, color: Theme2.navy)),
                      ),
                    ),
                  ),
                ),
              const Spacer(),
              IconButton(
                key: const ValueKey('bookClose'),
                tooltip: l.settingsContinue,
                color: Colors.white,
                iconSize: 34,
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded),
              ),
            ]),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Theme2.cream,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: tabColors[tab]!, width: 6),
                  boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 20, offset: Offset(0, 6))],
                ),
                child: Row(children: [
                  const _Spiral(),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(8, 18, 22, 18),
                      child: switch (tab) {
                        BookTab.menu => const _MenuPage(),
                        BookTab.customers => const _CustomersPage(),
                        BookTab.gifts => const _GiftsPage(),
                        BookTab.info => const _InfoPage(),
                      },
                    ),
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Spiral extends StatelessWidget {
  const _Spiral();
  @override
  Widget build(BuildContext context) => SizedBox(
        width: 46,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            for (var i = 0; i < 12; i++)
              Container(
                width: 30,
                height: 12,
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(6), border: Border.all(color: const Color(0xFF8A8F99), width: 3)),
              ),
          ],
        ),
      );
}

enum _Filter { all, eclair, cupcake }

class _MenuPage extends ConsumerStatefulWidget {
  const _MenuPage();
  @override
  ConsumerState<_MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends ConsumerState<_MenuPage> {
  _Filter filter = _Filter.all;
  String? selectedId;

  Future<void> _rename(Recipe r) async {
    final l = AppLocalizations.of(context);
    final name = await askRecipeName(context, recipeTitle(l, r));
    if (name != null) ref.read(gameProvider.notifier).renameRecipe(r.id, name);
  }

  Future<void> _delete(Recipe r) async {
    final l = AppLocalizations.of(context);
    final game = ref.read(gameProvider.notifier);
    if (game.shop.menu.length <= 1) {
      _say(l.lastRecipeNotice);
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: Theme2.cream,
        title: Text(l.deleteRecipeTitle, style: labelStyle.copyWith(fontSize: 24, color: Theme2.navy)),
        content: Text(l.deleteRecipeBody(recipeTitle(l, r)), style: labelStyle.copyWith(fontWeight: FontWeight.w500)),
        actions: [
          TextButton(key: const ValueKey('confirmNo'), onPressed: () => Navigator.of(c).pop(false), child: Text(l.cancel, style: labelStyle)),
          PillButton(key: const ValueKey('confirmYes'), label: l.delete, color: Theme2.bad, onPressed: () => Navigator.of(c).pop(true)),
        ],
      ),
    );
    if (ok ?? false) {
      game.deleteRecipe(r.id);
      setState(() => selectedId = null);
    }
  }

  void _say(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text, style: const TextStyle(fontSize: 18)), behavior: SnackBarBehavior.floating, width: 460));

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final shop = ref.watch(gameProvider).shop;
    final list = [
      for (final r in shop.menu)
        if (filter == _Filter.all || (filter == _Filter.eclair) == (r.dessert.type == DessertType.eclair)) r,
    ];
    final sel = shop.menu.where((r) => r.id == selectedId).firstOrNull ?? list.firstOrNull;

    Widget chip(_Filter f, String label) => Padding(
          padding: const EdgeInsets.only(right: 6),
          child: ChoiceChip(
            key: ValueKey('bookFilter_${f.name}'),
            label: Text(label, style: labelStyle.copyWith(fontSize: 18, color: filter == f ? Colors.white : Ui.ink)),
            selected: filter == f,
            showCheckmark: false,
            selectedColor: Theme2.cherry,
            onSelected: (_) => setState(() {
              filter = f;
              selectedId = null;
            }),
          ),
        );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 330,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Wrap(runSpacing: 4, children: [chip(_Filter.all, l.filterAll), chip(_Filter.eclair, l.dessertEclair), chip(_Filter.cupcake, l.dessertCupcake)]),
            const SizedBox(height: 8),
            Expanded(
              child: ListView(children: [
                for (final r in list)
                  ListTile(
                    key: ValueKey('recipe_${r.id}'),
                    selected: r.id == sel?.id,
                    selectedTileColor: Ui.selected.withValues(alpha: .3),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    leading: DessertView(shop.content, r.dessert, size: 44, shadow: false),
                    title: Text(recipeTitle(l, r), maxLines: 1, overflow: TextOverflow.ellipsis, style: labelStyle),
                    subtitle: Text(formatCents(recipeInfo(shop.content, r.dessert).price), style: hintStyle.copyWith(fontStyle: FontStyle.normal)),
                    onTap: () => setState(() => selectedId = r.id),
                  ),
              ]),
            ),
          ]),
        ),
        const VerticalDivider(width: 28, thickness: 2),
        Expanded(child: sel == null ? const SizedBox.shrink() : _RecipePage(recipe: sel, onRename: () => _rename(sel), onDelete: () => _delete(sel))),
      ],
    );
  }
}

class _RecipePage extends ConsumerWidget {
  const _RecipePage({required this.recipe, required this.onRename, required this.onDelete});
  final Recipe recipe;
  final VoidCallback onRename, onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final content = ref.watch(gameProvider).shop.content;
    final info = recipeInfo(content, recipe.dessert);
    Widget row(String a, String b, {Key? key}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(children: [
            Expanded(child: Text(a, style: labelStyle.copyWith(fontWeight: FontWeight.w500))),
            Text(b, key: key, style: labelStyle.copyWith(color: Theme2.navy)),
          ]),
        );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(children: [
          // the "photo"
          Container(
            width: 230,
            height: 230,
            decoration: BoxDecoration(color: Colors.white, border: Border.all(color: Ui.cupboardEdge, width: 3), boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 6, offset: Offset(2, 3))]),
            padding: const EdgeInsets.all(12),
            child: DessertView(content, recipe.dessert, size: 200),
          ),
          const SizedBox(height: 14),
          PillButton(key: const ValueKey('renameRecipe'), label: l.rename, icon: Icons.edit_rounded, color: Theme2.navy, onPressed: onRename),
          const SizedBox(height: 8),
          PillButton(key: const ValueKey('deleteRecipe'), label: l.delete, icon: Icons.delete_rounded, color: Theme2.bad, onPressed: onDelete),
        ]),
        const SizedBox(width: 22),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(recipeTitle(l, recipe), key: const ValueKey('bookRecipeTitle'), style: labelStyle.copyWith(fontSize: 26, color: Theme2.cherry)),
                const SizedBox(height: 8),
                row(l.bookPrice, formatCents(info.price), key: const ValueKey('bookPrice')),
                row(l.bookProfit, formatCents(info.profit), key: const ValueKey('bookProfit')),
                row(l.bookSpace, l.bookSpaceValue(info.space)),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(children: [
                    Expanded(child: Text(l.bookEffort, style: labelStyle.copyWith(fontWeight: FontWeight.w500))),
                    Semantics(
                      label: '${info.effort}/${Tuning.effortDots}',
                      child: Row(children: [
                        for (var i = 0; i < Tuning.effortDots; i++)
                          Container(
                            margin: const EdgeInsets.only(left: 4),
                            width: 16,
                            height: 16,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: i < info.effort ? Theme2.cherry : Colors.transparent,
                              border: Border.all(color: Theme2.cherry, width: 2),
                            ),
                          ),
                      ]),
                    ),
                  ]),
                ),
                const Divider(),
                Text(l.bookIngredients, style: labelStyle.copyWith(color: Theme2.navy)),
                for (final e in info.ingredients.entries)
                  row(e.value > 1 ? '${l.ingredientName(e.key)} ${l.quantity(e.value)}' : l.ingredientName(e.key),
                      formatCents(content.ingredient(e.key).cost * e.value)),
                const Divider(),
                row(l.bookTotalCost, formatCents(info.cost), key: const ValueKey('bookCost')),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _CustomersPage extends ConsumerStatefulWidget {
  const _CustomersPage();
  @override
  ConsumerState<_CustomersPage> createState() => _CustomersPageState();
}

class _CustomersPageState extends ConsumerState<_CustomersPage> {
  String? selected;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final shop = ref.watch(gameProvider).shop;
    final sel = selected ?? shop.content.customers.keys.firstWhere(shop.metCustomers.contains, orElse: () => '');
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 440,
          child: GridView.count(
            crossAxisCount: 2,
            childAspectRatio: 1.42,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            children: [
              for (final c in shop.content.customers.values)
                () {
                  final met = shop.metCustomers.contains(c.id);
                  final f = shop.friendship[c.id] ?? 0;
                  final figure = CustomerFigure(tint: hexColor(c.tint), id: c.id, size: 70);
                  return Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      key: ValueKey('customer_${c.id}'),
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => setState(() => selected = c.id),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: sel == c.id ? Ui.selected : Ui.cupboardEdge, width: sel == c.id ? 4 : 2),
                        ),
                        child: Row(children: [
                          met ? figure : ColorFiltered(colorFilter: const ColorFilter.mode(Color(0xFF6B6F80), BlendMode.srcIn), child: figure),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(met ? l.customerName(c.id) : l.unknownCustomer, maxLines: 1, overflow: TextOverflow.ellipsis, style: labelStyle.copyWith(fontSize: 18, color: Theme2.navy)),
                              if (met) ...[
                                const SizedBox(height: 4),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(5),
                                  child: LinearProgressIndicator(value: f / 100, minHeight: 9, color: Theme2.cherry, backgroundColor: const Color(0x22000000)),
                                ),
                                Text(l.friendshipValue(f), style: labelStyle.copyWith(fontSize: 18)),
                              ],
                            ]),
                          ),
                        ]),
                      ),
                    ),
                  );
                }(),
            ],
          ),
        ),
        const VerticalDivider(width: 28, thickness: 2),
        Expanded(
          child: shop.metCustomers.contains(sel)
              ? _CustomerDetail(id: sel)
              : Center(child: Text(sel.isEmpty ? l.pickACustomer : l.unknownCustomer, style: labelStyle.copyWith(fontSize: 24, color: Ui.inkSoft))),
        ),
      ],
    );
  }
}

class _CustomerDetail extends ConsumerWidget {
  const _CustomerDetail({required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final shop = ref.watch(gameProvider).shop;
    final c = shop.content.customers[id]!;
    final talk = shop.content.dialogue[id];
    final f = shop.friendship[id] ?? 0;
    final next = friendshipThresholds.values.where((t) => t > f).firstOrNull;
    Widget locked(int at) => Row(children: [
          const Icon(Icons.lock_rounded, size: 18, color: Ui.inkSoft),
          const SizedBox(width: 6),
          Text(l.infoLocked(at), style: hintStyle.copyWith(fontSize: 18)),
        ]);
    return SingleChildScrollView(
      key: ValueKey('customerDetail_$id'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            CustomerFigure(tint: hexColor(c.tint), id: id, mood: Mood.happy, size: 96),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l.customerName(id), style: labelStyle.copyWith(fontSize: 26, color: Theme2.cherry)),
                Text(l.customerRole(id), style: labelStyle.copyWith(fontWeight: FontWeight.w500)),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(value: f / 100, minHeight: 12, color: Theme2.cherry, backgroundColor: const Color(0x22000000)),
                ),
                Text(l.friendshipValue(f), style: labelStyle.copyWith(fontSize: 18)),
                if (next != null) Text(l.nextMilestone(next), style: hintStyle.copyWith(fontSize: 18)),
              ]),
            ),
          ]),
          const Divider(height: 22),
          Text(l.customerTastes, style: labelStyle.copyWith(color: Theme2.navy)),
          const SizedBox(height: 4),
          if (f >= Tuning.friendshipTaste)
            Text(l.likesLabel(c.likes.map(l.familyName).join(', ')), key: const ValueKey('likes'), style: labelStyle.copyWith(fontSize: 18, color: Theme2.good))
          else
            locked(Tuning.friendshipTaste),
          const SizedBox(height: 2),
          if (f >= Tuning.friendshipDislikes)
            Text(l.dislikesLabel(c.dislikes.map(l.familyName).join(', ')), key: const ValueKey('dislikes'), style: labelStyle.copyWith(fontSize: 18, color: Theme2.bad))
          else
            locked(Tuning.friendshipDislikes),
          const Divider(height: 22),
          Text(l.customerFacts, style: labelStyle.copyWith(color: Theme2.navy)),
          const SizedBox(height: 4),
          for (final (i, at) in Tuning.infoThresholds.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: f >= at && talk != null
                  ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Padding(padding: EdgeInsets.only(top: 3), child: Icon(Icons.star_rounded, size: 18, color: Ui.selected)),
                      const SizedBox(width: 6),
                      Expanded(child: Text(say(context, talk.info[i]), key: ValueKey('fact_$i'), style: labelStyle.copyWith(fontSize: 18, fontWeight: FontWeight.w500))),
                    ])
                  : locked(at),
            ),
        ],
      ),
    );
  }
}

class _GiftsPage extends ConsumerWidget {
  const _GiftsPage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final shop = ref.watch(gameProvider).shop;
    final ids = [for (final id in shop.content.customers.keys) if (shop.gifts.contains(id)) id];
    if (ids.isEmpty) {
      return Center(child: Text(l.noGifts, key: const ValueKey('noGifts'), style: labelStyle.copyWith(fontSize: 24, color: Ui.inkSoft)));
    }
    return GridView.count(
      crossAxisCount: 2,
      childAspectRatio: 2.6,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      children: [
        for (final id in ids)
          () {
            final talk = shop.content.dialogue[id];
            final c = shop.content.customers[id]!;
            return Container(
              key: ValueKey('gift_$id'),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: hexColor(c.tint), width: 3)),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(color: hexColor(c.tint).withValues(alpha: .25), shape: BoxShape.circle),
                  child: Icon(Icons.card_giftcard_rounded, color: hexColor(c.tint), size: 32),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(talk == null ? '' : say(context, talk.giftName), style: labelStyle.copyWith(fontSize: 18, color: Theme2.navy)),
                    Text(l.giftFrom(l.customerName(id)), style: hintStyle.copyWith(fontSize: 18)),
                    const SizedBox(height: 4),
                    Text(talk == null ? '' : say(context, talk.giftDescription), maxLines: 3, overflow: TextOverflow.ellipsis, style: labelStyle.copyWith(fontSize: 18, fontWeight: FontWeight.w500)),
                  ]),
                ),
              ]),
            );
          }(),
      ],
    );
  }
}

class _InfoPage extends StatelessWidget {
  const _InfoPage();
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final parts = [
      (l.infoOrdersTitle, l.infoOrders, Icons.receipt_long_rounded),
      (l.infoTimeTitle, l.infoTime, Icons.schedule_rounded),
      (l.infoMoneyTitle, l.infoMoney, Icons.payments_rounded),
      (l.infoTipsTitle, l.infoTips, Icons.volunteer_activism_rounded),
      (l.infoCustomersTitle, l.infoCustomers, Icons.favorite_rounded),
    ];
    return ListView(children: [
      for (final (title, body, icon) in parts)
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(icon, color: Theme2.cherry, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: labelStyle.copyWith(fontSize: 20, color: Theme2.navy)),
                Text(body, style: labelStyle.copyWith(fontWeight: FontWeight.w500, fontSize: 18)),
              ]),
            ),
          ]),
        ),
    ]);
  }
}
