import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/palette.dart';
import '../../domain/models.dart';
import '../../domain/money.dart';
import '../../domain/shop.dart';
import '../../l10n/app_localizations.dart';
import '../../state/game_state.dart';
import '../kitchen/kitchen_widgets.dart';
import '../payment/payment_panels.dart' show resultTitle, resultColor;

/// Section 9 day summary: customers, results, sales, tips and bonuses,
/// ingredient costs, net, XP, longest streak, copy code, new day.
class DaySummaryPanel extends ConsumerWidget {
  const DaySummaryPanel(this.summary, {super.key});
  final DaySummary summary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final game = ref.read(gameProvider.notifier);
    TextStyle t(double s, {Color c = Theme2.navy, FontWeight w = FontWeight.w600}) => TextStyle(fontSize: s, color: c, fontWeight: w);
    Widget row(String a, String b, {Color c = Theme2.navy, bool bold = false}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 1),
          child: Row(children: [
            Expanded(child: Text(a, style: t(19, w: FontWeight.w500))),
            Text(b, style: t(bold ? 23 : 19, c: c, w: bold ? FontWeight.w800 : FontWeight.w700)),
          ]),
        );
    final s = summary;
    return Container(
      width: 600,
      padding: const EdgeInsets.fromLTRB(26, 18, 26, 18),
      decoration: BoxDecoration(
        color: Theme2.cream,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Theme2.navy, width: 3),
        boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 20, offset: Offset(0, 6))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.summaryTitle(s.day), key: const ValueKey('summaryTitle'), textAlign: TextAlign.center, style: t(26, w: FontWeight.w800)),
          const SizedBox(height: 8),
          row(l.summaryCustomers, '${s.customers}'),
          Wrap(
            spacing: 10,
            runSpacing: 6,
            children: [
              for (final r in OrderResult.values)
                Chip(
                  label: Text('${resultTitle(l, r)}: ${s.results[r]}', style: t(17, c: resultColor(r))),
                  visualDensity: VisualDensity.compact,
                  side: BorderSide(color: resultColor(r), width: 1.5),
                  backgroundColor: Colors.white,
                ),
            ],
          ),
          const SizedBox(height: 4),
          row(l.summarySales, '+${formatCents(s.sales)}'),
          row(l.summaryTips, '+${formatCents(s.tipsAndBonuses)}'),
          row(l.summaryCost, '−${formatCents(s.ingredientCost)}', c: Theme2.bad),
          const Divider(height: 10, thickness: 2, color: Theme2.navy),
          row(l.summaryNet, s.net < 0 ? '−${formatCents(-s.net)}' : '+${formatCents(s.net)}', c: s.net < 0 ? Theme2.bad : Theme2.good, bold: true),
          row(l.summaryXp, '+${s.xp}'),
          row(l.summaryStreak, '${s.longestStreak}'),
          if (s.levelAfter > s.levelBefore)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(l.summaryLevelUp(s.levelAfter), textAlign: TextAlign.center, style: t(20, c: Theme2.cherry, w: FontWeight.w800)),
            ),
          const SizedBox(height: 6),
          Text(l.summarySaved, textAlign: TextAlign.center, style: hintStyle),
          const SizedBox(height: 12),
          Wrap(alignment: WrapAlignment.center, spacing: 14, runSpacing: 10, children: [
            PillButton(
              key: const ValueKey('copyCode'),
              label: l.copyCode,
              icon: Icons.copy_rounded,
              color: Ui.inkSoft,
              onPressed: () => copySaveCode(context, game.saveCode()),
            ),
            PillButton(key: const ValueKey('newDay'), label: l.newDay, icon: Icons.wb_sunny_rounded, color: Theme2.good, onPressed: game.dismissSummary),
          ]),
        ],
      ),
    );
  }
}

Future<void> copySaveCode(BuildContext context, String code) async {
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  await Clipboard.setData(ClipboardData(text: code));
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(l.codeCopied, style: const TextStyle(fontSize: 18)), behavior: SnackBarBehavior.floating, width: 420));
}

bool showsSummary(Shop s) => s.phase == ShopPhase.closed && s.lastSummary != null;
