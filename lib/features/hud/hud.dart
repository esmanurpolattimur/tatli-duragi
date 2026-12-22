import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/palette.dart';
import '../../domain/money.dart';
import '../../domain/progression.dart';
import '../../domain/shop.dart';
import '../../domain/tuning.dart';
import '../../l10n/app_localizations.dart';
import '../../state/game_state.dart';
import '../counter/order_view.dart';
import '../kitchen/kitchen_widgets.dart';
import '../book/book_dialog.dart';
import '../settings/settings_dialog.dart';
import '../../app/motion.dart';

/// Section 3.1: day, level and money on the left, the order slip with its
/// patience bar in the middle-left, menu and room buttons on the right.
class Hud extends ConsumerWidget {
  const Hud({super.key});

  static const double height = 72;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final view = ref.watch(gameProvider);
    final shop = view.shop;
    final game = ref.read(gameProvider.notifier);
    final lvl = shop.level;
    final from = Tuning.xpForLevel[lvl - 1];
    final next = xpToNextLevel(shop.xp);
    final progress = next == null ? 1.0 : (shop.xp - from) / (shop.xp + next - from);
    final order = shop.order;
    final showSlip = order != null && (shop.phase == ShopPhase.cooking) && view.room == Room.kitchen;

    return Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: const BoxDecoration(
        color: Theme2.navy,
        boxShadow: [BoxShadow(color: Color(0x44000000), blurRadius: 6, offset: Offset(0, 2))],
      ),
      child: Row(
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                const Icon(Icons.schedule_rounded, color: Theme2.peach, size: 22),
                const SizedBox(width: 4),
                Text(shop.clock.hhmm, key: const ValueKey('clock'), style: _w(22)),
                const SizedBox(width: 8),
                Text(l.dayLabel(shop.clock.dayOfSeason), style: _w(18)),
              ]),
              Text('${l.seasonName('s${shop.clock.season}')} · ${l.yearLabel(shop.clock.year)}', style: _w(18).copyWith(fontWeight: FontWeight.w500)),
            ],
          ),
          const SizedBox(width: 16),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Text(l.levelLabel(lvl), style: _w(18)),
                const SizedBox(width: 8),
                SizedBox(
                  width: 80,
                  height: 12,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(value: progress, color: Theme2.peach, backgroundColor: const Color(0x44FFFFFF)),
                  ),
                ),
              ]),
              const SizedBox(height: 4),
              Row(children: [
                const Icon(Icons.monetization_on_rounded, color: Ui.selected, size: 22),
                const SizedBox(width: 4),
                // Section 15: the money counter runs up or down.
                TweenAnimationBuilder<int>(
                  tween: IntTween(end: shop.money),
                  duration: motion(context, 450),
                  builder: (context, v, _) => Text(formatCents(v), key: const ValueKey('money'), style: _w(20)),
                ),
              ]),
            ],
          ),
          const SizedBox(width: 14),
          if (showSlip) _Slip(order: order),
          if (view.designing) const _TipsNote(),
          const Spacer(),
          if (view.room == Room.counter && shop.phase == ShopPhase.cooking)
            PillButton(key: const ValueKey('goKitchen'), label: l.goKitchen, icon: Icons.kitchen_rounded, color: Theme2.cherry, onPressed: () => game.goTo(Room.kitchen)),
          if (view.designing)
            PillButton(key: const ValueKey('exitDesign'), label: l.exitDesign, icon: Icons.logout_rounded, color: Theme2.cherry, onPressed: game.exitDesign)
          else if (view.room != Room.counter)
            PillButton(key: const ValueKey('goCounter'), label: l.goCounter, icon: Icons.storefront_rounded, color: Theme2.cherry, onPressed: () => game.goTo(Room.counter)),
          const SizedBox(width: 4),
          IconButton(
            key: const ValueKey('bookButton'),
            tooltip: l.bookButton,
            iconSize: 32,
            constraints: const BoxConstraints(minWidth: 48, minHeight: 56),
            color: Colors.white,
            onPressed: () => openBook(context),
            icon: const Icon(Icons.menu_book_rounded),
          ),
          IconButton(
            key: const ValueKey('menuButton'),
            tooltip: l.menuButton,
            iconSize: 34,
            constraints: const BoxConstraints(minWidth: 48, minHeight: 56),
            color: Colors.white,
            onPressed: () => showDialog<void>(context: context, builder: (_) => const SettingsDialog()),
            icon: const Icon(Icons.menu_rounded),
          ),
        ],
      ),
    );
  }
}

/// In recipe design the order slip's place holds a "Tips" note.
class _TipsNote extends StatelessWidget {
  const _TipsNote();
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return InkWell(
      key: const ValueKey('designTips'),
      onTap: () => showDialog<void>(
        context: context,
        builder: (c) => AlertDialog(
          backgroundColor: Theme2.cream,
          title: Text(l.designTips, style: labelStyle.copyWith(fontSize: 24, color: Theme2.navy)),
          content: SizedBox(width: 460, child: Text(l.designTipsBody, style: labelStyle.copyWith(fontWeight: FontWeight.w500))),
          actions: [PillButton(label: l.ok, color: Theme2.good, onPressed: () => Navigator.of(c).pop())],
        ),
      ),
      child: Container(
        width: 250,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(color: const Color(0xFFFFF3A8), borderRadius: BorderRadius.circular(6), border: Border.all(color: Ui.selected, width: 2)),
        child: Row(children: [
          const Icon(Icons.lightbulb_rounded, color: Theme2.cherry),
          const SizedBox(width: 8),
          Text(l.designTips, style: labelStyle.copyWith(color: Theme2.navy)),
        ]),
      ),
    );
  }
}

TextStyle _w(double s) => TextStyle(fontSize: s, color: Colors.white, fontWeight: FontWeight.w700);

/// The order slip. Tap to see the whole order.
class _Slip extends ConsumerWidget {
  const _Slip({required this.order});
  final dynamic order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final shop = ref.watch(gameProvider).shop;
    return Semantics(
      button: true,
      label: l.orderSlip,
      child: InkWell(
        key: const ValueKey('orderSlip'),
        onTap: () => showDialog<void>(
          context: context,
          builder: (_) => Dialog(
            backgroundColor: Theme2.cream,
            child: Padding(padding: const EdgeInsets.all(24), child: SizedBox(width: 380, child: OrderDescription(shop.order!))),
          ),
        ),
        child: Container(
          width: 236,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(color: Theme2.cream, borderRadius: BorderRadius.circular(10), border: Border.all(color: Theme2.peach, width: 2)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                const Icon(Icons.receipt_long_rounded, size: 20, color: Theme2.navy),
                const SizedBox(width: 6),
                Expanded(
                  child: Text('${l.customerName(shop.order!.customerId)} · ${orderTypeLabel(l, shop.order!.type)}',
                      maxLines: 1, overflow: TextOverflow.ellipsis, style: labelStyle.copyWith(color: Theme2.navy)),
                ),
              ]),
              const SizedBox(height: 4),
              PatienceBar(shop.patienceLeft, width: 212, height: 10),
            ],
          ),
        ),
      ),
    );
  }
}
