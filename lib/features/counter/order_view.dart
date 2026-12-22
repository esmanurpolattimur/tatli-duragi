import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/palette.dart';
import '../../app/scene_look.dart';
import '../../state/game_state.dart';
import '../../domain/models.dart';
import '../../domain/rules.dart';
import '../../l10n/app_localizations.dart';
import '../kitchen/grill.dart' show dessertTypeName;
import '../kitchen/kitchen_widgets.dart';

/// What the customer asked for, as on the order slip (section 5.1).
class OrderDescription extends ConsumerWidget {
  const OrderDescription(this.order, {super.key, this.compact = false});
  final Order order;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final style = labelStyle.copyWith(fontSize: compact ? 18 : 20, color: Theme2.navy);
    final soft = style.copyWith(fontWeight: FontWeight.w500, color: Ui.inkSoft);

    String targetParts(Dessert t) {
      final parts = <String>[l.ingredientName(t.doughId), l.ingredientName(t.creamId)];
      t.decorCounts.forEach((id, n) => parts.add(n > 1 ? '${l.ingredientName(id)} ${l.quantity(n)}' : l.ingredientName(id)));
      for (final id in t.strokeIds) {
        parts.add(l.ingredientName(id));
      }
      return parts.join(', ');
    }

    Widget chip(String text, bool good) => Container(
          margin: const EdgeInsets.only(right: 6, top: 4),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: (good ? Theme2.good : Theme2.bad).withValues(alpha: .14),
            border: Border.all(color: good ? Theme2.good : Theme2.bad, width: 2),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(good ? Icons.check_rounded : Icons.block_rounded, size: 18, color: good ? Theme2.good : Theme2.bad),
            const SizedBox(width: 4),
            Flexible(child: Text(text, style: style.copyWith(fontSize: 18, color: good ? Theme2.good : Theme2.bad))),
          ]),
        );

    final rows = <Widget>[];
    for (final line in order.lines) {
      final title = switch (order.type) {
        OrderType.menu => recipeTitleById(l, ref.watch(gameProvider).shop.menu, line.recipeId, line.type),
        _ => dessertTypeName(l, line.type),
      };
      rows.add(Text('$title ${l.quantity(line.quantity)}', style: style));
      if (line.target != null) {
        rows.add(Text(targetParts(line.target!), style: soft, maxLines: compact ? 2 : 4, overflow: TextOverflow.ellipsis));
      } else {
        rows.add(Wrap(children: [
          for (final w in line.wanted) chip(l.orderWanted(l.familyName(w)), true),
          for (final b in line.banned) chip(l.orderBanned(l.familyName(b)), false),
        ]));
      }
      rows.add(const SizedBox(height: 6));
    }
    rows.add(Row(children: [
      if (order.boxColor != null) ...[
        Container(width: 22, height: 22, decoration: BoxDecoration(color: boxColor(order.boxColor!), borderRadius: BorderRadius.circular(5), border: Border.all(color: Theme2.navy, width: 1.5))),
        const SizedBox(width: 8),
      ],
      Flexible(child: Text(order.boxColor == null ? l.orderBoxAny : l.orderBox(l.boxColorName(order.boxColor!)), style: soft)),
    ]));
    return Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: rows);
  }
}

String orderTypeLabel(AppLocalizations l, OrderType t) => switch (t) {
      OrderType.menu => l.orderTypeMenu,
      OrderType.exact => l.orderTypeExact,
      OrderType.creative => l.orderTypeCreative,
    };

/// Patience bar with the two threshold marks at about 50 % and 30 % (section 9).
class PatienceBar extends StatelessWidget {
  const PatienceBar(this.value, {super.key, this.width = 220, this.height = 14});
  final double value, width, height;

  @override
  Widget build(BuildContext context) {
    final color = value > Rules.patienceMarkHigh
        ? Theme2.good
        : value > Rules.patienceMarkLow
            ? const Color(0xFFE0A23A)
            : Theme2.bad;
    return Semantics(
      label: AppLocalizations.of(context).patience,
      value: '${(value * 100).round()}%',
      child: SizedBox(
        width: width,
        height: height,
        child: CustomPaint(painter: _PatiencePainter(value, color)),
      ),
    );
  }
}

class _PatiencePainter extends CustomPainter {
  _PatiencePainter(this.v, this.c);
  final double v;
  final Color c;
  @override
  void paint(Canvas canvas, Size s) {
    final r = Radius.circular(s.height / 2);
    canvas.drawRRect(RRect.fromRectAndRadius(Offset.zero & s, r), Paint()..color = const Color(0x33000000));
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, s.width * v, s.height), r), Paint()..color = c);
    final mark = Paint()
      ..color = Theme2.navy
      ..strokeWidth = 2;
    for (final m in const [Rules.patienceMarkHigh, Rules.patienceMarkLow]) {
      canvas.drawLine(Offset(s.width * m, -2), Offset(s.width * m, s.height + 2), mark);
    }
  }

  @override
  bool shouldRepaint(_PatiencePainter o) => o.v != v || o.c != c;
}
