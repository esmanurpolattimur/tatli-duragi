import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/palette.dart';
import '../../domain/market.dart';
import '../../domain/money.dart';
import '../../l10n/app_localizations.dart';
import '../../state/game_state.dart';
import '../kitchen/kitchen_widgets.dart';
import '../street/item_text.dart';

/// Section 10: a new level makes items *buyable*; the window says so and
/// lists them.
class LevelUpPanel extends ConsumerWidget {
  const LevelUpPanel({super.key, required this.level});
  final int level;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final shop = ref.watch(gameProvider).shop;
    final items = shop.unlocksAt(level);
    return Container(
      key: const ValueKey('levelUp'),
      width: 520,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme2.cream,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Theme2.peach, width: 4),
        boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 20, offset: Offset(0, 6))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star_rounded, color: Ui.selected, size: 56),
          Text(l.levelUpTitle(level), style: labelStyle.copyWith(fontSize: 30, color: Theme2.cherry)),
          const SizedBox(height: 8),
          Text(items.isEmpty ? l.levelUpNothing : l.levelUpBody, textAlign: TextAlign.center, style: labelStyle.copyWith(fontWeight: FontWeight.w500)),
          const SizedBox(height: 10),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 260),
            child: SingleChildScrollView(
              child: Column(children: [
                for (final it in items)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Row(children: [
                      const Icon(Icons.lock_open_rounded, size: 20, color: Theme2.good),
                      const SizedBox(width: 8),
                      Expanded(child: Text(itemName(l, it.kind, it.id), style: labelStyle)),
                      Text(formatCents(it.price), style: labelStyle.copyWith(color: Ui.inkSoft)),
                    ]),
                  ),
              ]),
            ),
          ),
          const SizedBox(height: 14),
          PillButton(key: const ValueKey('levelUpOk'), label: l.ok, color: Theme2.good, onPressed: ref.read(gameProvider.notifier).dismissLevelUp),
        ],
      ),
    );
  }
}
