import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/palette.dart';
import '../../domain/change.dart';
import '../../domain/models.dart';
import '../../domain/money.dart';
import '../../domain/shop.dart';
import '../../l10n/app_localizations.dart';
import '../../state/game_state.dart';
import '../kitchen/kitchen_widgets.dart';

TextStyle _t(double size, {Color color = Theme2.navy, FontWeight w = FontWeight.w700}) =>
    TextStyle(fontSize: size, color: color, fontWeight: w);

/// Section 7, cash: what the customer gave, the order total, the change so far,
/// the eight denominations, Reset and Confirm.
class CashPanel extends ConsumerStatefulWidget {
  const CashPanel({super.key});
  @override
  ConsumerState<CashPanel> createState() => _CashPanelState();
}

class _CashPanelState extends ConsumerState<CashPanel> {
  final List<int> _tray = [];

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final view = ref.watch(gameProvider);
    final shop = view.shop;
    final session = shop.changeSession!;
    final traySum = _tray.fold(0, (a, b) => a + b);
    final showNeeded = showsChangeAmount(shop.difficulty);

    Widget row(String label, String value, {Color color = Theme2.navy, Key? key}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(children: [
            Expanded(child: Text(label, style: _t(20, w: FontWeight.w500))),
            Text(value, key: key, style: _t(24, color: color)),
          ]),
        );

    Widget money(int cents, bool note) => Semantics(
          button: true,
          label: formatCents(cents),
          excludeSemantics: true,
          child: Material(
            key: ValueKey('cash_$cents'),
            color: note ? const Color(0xFFBFE3C8) : const Color(0xFFF0D79A),
            shape: note
                ? RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: const BorderSide(color: Theme2.navy, width: 2))
                : const CircleBorder(side: BorderSide(color: Theme2.navy, width: 2)),
            child: InkWell(
              customBorder: note ? null : const CircleBorder(),
              onTap: () => setState(() => _tray.add(cents)),
              child: SizedBox(
                width: note ? 96 : 64,
                height: 64,
                child: Center(child: Text(formatCents(cents), style: _t(20))),
              ),
            ),
          ),
        );

    return Container(
      width: 560,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Theme2.cream,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Theme2.navy, width: 3),
        boxShadow: const [BoxShadow(color: Color(0x55000000), blurRadius: 18, offset: Offset(0, 6))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l.cashTitle, style: _t(26)),
          const SizedBox(height: 8),
          row(l.cashPaid, formatCents(session.paid)),
          row(l.cashDue, formatCents(session.due)),
          if (showNeeded) row(l.cashChangeNeeded, formatCents(session.change), color: Theme2.good),
          row(l.cashTray, formatCents(traySum), color: Theme2.cherry, key: const ValueKey('traySum')),
          if (!showNeeded) Text(l.cashHardHint, style: hintStyle),
          if (view.lastAttempt?.outcome == ChangeOutcome.shortWarned)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                // Only the easy setting says how much is missing; otherwise it would give the answer away.
                showNeeded ? l.cashShortWarning(formatCents(view.lastAttempt!.difference)) : l.cashShortWarningPlain,
                style: _t(20, color: Theme2.bad),
              ),
            ),
          const SizedBox(height: 12),
          Wrap(spacing: 10, runSpacing: 10, alignment: WrapAlignment.center, children: [for (final c in noteCents) money(c, true)]),
          const SizedBox(height: 10),
          Wrap(spacing: 12, runSpacing: 10, alignment: WrapAlignment.center, children: [for (final c in coinCents) money(c, false)]),
          const SizedBox(height: 16),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            PillButton(key: const ValueKey('cashReset'), label: l.cashReset, color: Ui.inkSoft, onPressed: () => setState(_tray.clear)),
            const SizedBox(width: 16),
            PillButton(
              key: const ValueKey('cashConfirm'),
              label: l.cashConfirm,
              color: Theme2.good,
              onPressed: () {
                final handed = List.of(_tray);
                final a = ref.read(gameProvider.notifier).giveChange(handed);
                if (a.outcome == ChangeOutcome.shortWarned) return; // keep the tray to add more
                setState(_tray.clear);
              },
            ),
          ]),
        ],
      ),
    );
  }
}

/// The customer's reaction and what the order brought in.
class FeedbackPanel extends ConsumerWidget {
  const FeedbackPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final shop = ref.watch(gameProvider).shop;
    final s = shop.settlement!;
    final e = s.evaluation;
    Widget line(String a, int cents, {Color color = Theme2.navy}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(children: [
            Expanded(child: Text(a, style: _t(20, w: FontWeight.w500))),
            Text(cents < 0 ? '−${formatCents(-cents)}' : '+${formatCents(cents)}', style: _t(20, color: color)),
          ]),
        );
    final friend = e.friendshipDelta;
    return Container(
      width: 400,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme2.cream,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Theme2.navy, width: 3),
        boxShadow: const [BoxShadow(color: Color(0x44000000), blurRadius: 14, offset: Offset(0, 5))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(resultTitle(l, e.result), key: const ValueKey('resultTitle'), textAlign: TextAlign.center, style: _t(28, color: resultColor(e.result))),
          const SizedBox(height: 10),
          line(l.earnPrice, s.received + s.lostToOverpay),
          if (s.lostToOverpay > 0) line(l.earnLost, -s.lostToOverpay, color: Theme2.bad),
          if (e.qualityBonus > 0) line(l.earnQuality, e.qualityBonus),
          if (s.tip > 0) line(l.earnTip, s.tip),
          if (e.exactBonus > 0) line(l.earnExact, e.exactBonus),
          if (!s.changeCorrect && e.tipIfChangeCorrect > 0) Text(l.tipLostWrongChange, style: hintStyle),
          const Divider(thickness: 2, color: Theme2.navy),
          line(l.earnTotal, s.total, color: Theme2.good),
          const SizedBox(height: 6),
          Wrap(spacing: 14, alignment: WrapAlignment.center, children: [
            Text(l.earnXp(e.xp), style: _t(18, color: Ui.inkSoft)),
            Text(l.earnFriendship(friend >= 0 ? '+$friend' : '$friend'), style: _t(18, color: friend >= 0 ? Theme2.good : Theme2.bad)),
            if (shop.streak > 1) Text(l.earnStreak(shop.streak), style: _t(18, color: Theme2.cherry)),
          ]),
        ],
      ),
    );
  }
}

String resultTitle(AppLocalizations l, OrderResult r) => switch (r) {
      OrderResult.perfect => l.resultTitlePerfect,
      OrderResult.good => l.resultTitleGood,
      OrderResult.ok => l.resultTitleOk,
      OrderResult.spoiled => l.resultTitleSpoiled,
    };

String resultLine(AppLocalizations l, OrderResult r) => switch (r) {
      OrderResult.perfect => l.resultPerfect,
      OrderResult.good => l.resultGood,
      OrderResult.ok => l.resultOk,
      OrderResult.spoiled => l.resultSpoiled,
    };

Color resultColor(OrderResult r) => switch (r) {
      OrderResult.perfect => Theme2.good,
      OrderResult.good => const Color(0xFF4E7FB0),
      OrderResult.ok => const Color(0xFFB07A2E),
      OrderResult.spoiled => Theme2.bad,
    };

bool payingCash(Shop s) => s.phase == ShopPhase.paying && s.method == PaymentMethod.cash && s.changeSession != null;
