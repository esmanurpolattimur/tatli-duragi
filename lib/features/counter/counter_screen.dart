import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/dialogue_text.dart';
import '../../app/palette.dart';
import '../../app/scene_look.dart';
import '../../domain/models.dart';
import '../../domain/money.dart';
import '../../domain/shop.dart';
import '../../l10n/app_localizations.dart';
import '../../state/game_state.dart';
import '../../state/providers.dart';
import '../kitchen/kitchen_widgets.dart';
import '../day_end/day_summary.dart';
import '../progress/friendship_scene.dart';
import '../progress/level_up.dart';
import 'scene_props.dart';
import '../payment/payment_panels.dart';
import 'figures.dart';
import 'order_view.dart';
import '../../app/motion.dart';

/// Section 3.2: the counter. Outside view behind, counter in front, the
/// customer on the left, the speech bubble to their right, till and card
/// reader on the counter.
class CounterScreen extends ConsumerWidget {
  const CounterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final view = ref.watch(gameProvider);
    final shop = view.shop;
    final game = ref.read(gameProvider.notifier);
    final content = ref.watch(contentProvider);
    final order = shop.order;
    final customer = order == null ? null : content.customers[order.customerId];

    final mood = switch (shop.phase) {
      ShopPhase.feedback => switch (shop.settlement!.evaluation.result) {
          OrderResult.perfect || OrderResult.good => Mood.happy,
          OrderResult.ok => Mood.neutral,
          OrderResult.spoiled => Mood.sad,
        },
      _ => Mood.neutral,
    };

    final talk = customer == null ? null : content.dialogue[customer.id];
    Widget? bubble;
    if (order != null && customer != null) {
      final List<Widget> body;
      Widget? reply;
      switch (shop.phase) {
        case ShopPhase.ordering:
          body = [
            if (shop.introNow && talk != null) ...[
              Text(say(context, talk.intro), key: const ValueKey('introLine'), style: labelStyle.copyWith(fontSize: 19, fontWeight: FontWeight.w500, fontStyle: FontStyle.italic)),
              const SizedBox(height: 6),
            ],
            Text(talk == null ? l.orderGreeting : say(context, talk.orderLine(order.type, shop.lineVariant)), key: const ValueKey('orderLine'), style: labelStyle.copyWith(fontSize: 20)),
            const SizedBox(height: 4),
            Text(orderTypeLabel(l, order.type), style: hintStyle),
            const SizedBox(height: 8),
            OrderDescription(order),
          ];
          reply = PillButton(key: const ValueKey('acceptOrder'), label: l.orderReply, color: Theme2.good, onPressed: game.accept);
        case ShopPhase.cooking:
          body = [Text(l.orderWaiting, style: labelStyle.copyWith(fontSize: 20)), const SizedBox(height: 8), OrderDescription(order, compact: true)];
        case ShopPhase.paying:
          body = [
            Text(
              shop.method == PaymentMethod.card ? l.payCard : l.payCash(formatCents(shop.cashPaid ?? 0)),
              style: labelStyle.copyWith(fontSize: 22),
            ),
          ];
        case ShopPhase.feedback:
          final result = shop.settlement!.evaluation.result;
          body = [
            Text(talk == null ? resultLine(l, result) : say(context, talk.reaction(result, shop.lineVariant)),
                key: const ValueKey('reactionLine'), style: labelStyle.copyWith(fontSize: 22)),
          ];
          reply = PillButton(key: const ValueKey('farewell'), label: l.farewell, color: Theme2.cherry, onPressed: game.farewell);
        default:
          body = const [];
      }
      bubble = Container(
        width: 420,
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: Theme2.navy, width: 3),
          boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 10, offset: Offset(0, 4))],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.customerName(customer.id), style: labelStyle.copyWith(color: Theme2.cherry, fontSize: 20)),
            const SizedBox(height: 4),
            ...body,
            if (reply != null) ...[const SizedBox(height: 12), Center(child: reply)],
          ],
        ),
      );
    }

    final String? registerLabel = switch (shop.phase) {
      ShopPhase.closed => l.registerStart,
      ShopPhase.waiting => shop.canEndDay ? l.registerEndDay : l.registerNext,
      ShopPhase.cooking => shop.canHandOver ? l.registerPay : l.registerBusy,
      _ => null,
    };
    final registerActive = shop.phase == ShopPhase.closed || shop.phase == ShopPhase.waiting || shop.canHandOver;
    final cardActive = shop.phase == ShopPhase.paying && shop.method == PaymentMethod.card;
    final look = SceneLook.of(shop);

    return Stack(
      children: [
        // Section 15: the light changes smoothly between clock steps.
        Positioned.fill(
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: daylight(shop.clock.minute)),
            duration: motion(context, 1500),
            builder: (context, light, _) => CustomPaint(painter: OutsidePainter(light, look)),
          ),
        ),
        // the cargo bike stands outside; it takes you shopping while closed
        Positioned(
          right: 30,
          top: 250,
          child: CargoBike(look: look, available: shop.phase == ShopPhase.closed && !showsSummary(shop), onTap: () => game.goTo(Room.street)),
        ),
        // customer
        if (customer != null)
          Positioned(
            left: 110,
            top: 150,
            child: TweenAnimationBuilder<double>(
              key: ValueKey(identityHashCode(order)),
              tween: Tween(begin: -1, end: 0),
              duration: motion(context, 500),
              curve: Curves.easeOutCubic,
              builder: (context, v, child) => Transform.translate(offset: Offset(v * 400, 0), child: Opacity(opacity: 1 + v, child: child)),
              child: Semantics(
                label: l.customerName(customer.id),
                child: CustomerFigure(tint: hexColor(customer.tint), id: customer.id, mood: mood, size: 300),
              ),
            ),
          ),
        Positioned(left: 0, right: 0, bottom: 0, height: 210, child: CustomPaint(painter: CounterPainter(look))),
        // the chalkboard: design a new recipe
        Positioned(
          left: 24,
          bottom: 16,
          child: Chalkboard(look: look, available: shop.phase == ShopPhase.closed || shop.phase == ShopPhase.waiting, onTap: game.startDesign),
        ),
        if (bubble != null) Positioned(left: 440, top: 40, child: bubble),
        // the closed box on the counter
        if (shop.box != null && shop.box!.closed)
          Positioned(left: 420, bottom: 120, child: BoxFigure(content: content, color: shop.box!.color, size: shop.box!.size, items: shop.box!.items, closed: true, width: 200)),
        // till
        Positioned(
          right: 70,
          bottom: 130,
          child: _Till(
            look: look,
            label: registerLabel,
            active: registerActive,
            onTap: game.register,
            secondary: shop.canEndDay
                ? Container(
                    width: 260,
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(color: const Color(0xCC2E3250), borderRadius: BorderRadius.circular(10)),
                    child: Text(l.shopClosedForCustomers, textAlign: TextAlign.center, style: labelStyle.copyWith(color: Colors.white, fontSize: 18)),
                  )
                : null,
          ),
        ),
        // card reader
        Positioned(
          right: 330,
          bottom: 120,
          child: Semantics(
            button: true,
            enabled: cardActive,
            label: l.cardReader,
            excludeSemantics: true,
            child: GestureDetector(
              key: const ValueKey('cardReader'),
              onTap: cardActive ? game.tapCard : null,
              child: _CardReader(active: cardActive, look: look),
            ),
          ),
        ),
        if (cardActive)
          Positioned(right: 290, bottom: 270, child: Text(l.cardTapHint, style: labelStyle.copyWith(fontSize: 20, color: Theme2.cherry))),
        if (payingCash(shop) && shop.phase == ShopPhase.paying)
          const Positioned.fill(child: ColoredBox(color: Color(0x55000000), child: Center(child: CashPanel()))),
        if (shop.phase == ShopPhase.feedback)
          const Positioned(right: 60, top: 40, child: FeedbackPanel()),
        if (showsSummary(shop))
          Positioned.fill(child: ColoredBox(color: const Color(0x66000000), child: Align(alignment: const Alignment(0, -.6), child: DaySummaryPanel(shop.lastSummary!)))),
        if (shop.pendingScenes.isNotEmpty && shop.phase != ShopPhase.feedback && !showsSummary(shop))
          Positioned.fill(child: ColoredBox(color: const Color(0x66000000), child: Center(child: FriendshipScenePanel(scene: shop.pendingScenes.first))))
        else if (shop.pendingLevelUp != null && shop.phase != ShopPhase.feedback && !showsSummary(shop))
          Positioned.fill(child: ColoredBox(color: const Color(0x66000000), child: Center(child: LevelUpPanel(level: shop.pendingLevelUp!)))),
      ],
    );
  }
}

class _Till extends StatelessWidget {
  const _Till({required this.look, required this.label, required this.active, required this.onTap, this.secondary});
  final SceneLook look;
  final String? label;
  final bool active;
  final VoidCallback onTap;
  final Widget? secondary;

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ?secondary,
          Container(
            width: 230,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: look.till,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Theme2.navy, width: 3),
            ),
            child: Material(
              color: active ? Theme2.mint : const Color(0xFF8C97AE),
              borderRadius: BorderRadius.circular(10),
              child: InkWell(
                key: const ValueKey('register'),
                borderRadius: BorderRadius.circular(10),
                onTap: active ? onTap : null,
                child: SizedBox(
                  height: 78,
                  child: Center(
                    child: Text(label ?? '…', textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Theme2.navy)),
                  ),
                ),
              ),
            ),
          ),
          Container(width: 260, height: 26, decoration: BoxDecoration(color: look.tillAccent, borderRadius: BorderRadius.circular(6))),
        ],
      );
}

class _CardReader extends StatelessWidget {
  const _CardReader({required this.active, required this.look});
  final bool active;
  final SceneLook look;
  @override
  Widget build(BuildContext context) => AnimatedContainer(
        duration: motion(context, 200),
        width: 90,
        height: 130,
        decoration: BoxDecoration(
          color: look.reader,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: active ? Ui.selected : look.readerAccent, width: active ? 5 : 3),
          boxShadow: active ? const [BoxShadow(color: Color(0x88FFC94D), blurRadius: 18)] : null,
        ),
        child: Column(
          children: [
            Container(margin: const EdgeInsets.all(10), height: 40, decoration: BoxDecoration(color: active ? Theme2.mint : const Color(0xFF8C97AE), borderRadius: BorderRadius.circular(6))),
            const Icon(Icons.contactless_rounded, color: Colors.white, size: 40),
          ],
        ),
      );
}

/// Placeholder view out of the tram window: sky, plane tree, square.
/// 0 = day, 1 = evening, 2 = night, blended between (section 3.2).
double daylight(int minute) {
  const eveningStart = 16 * 60, evening = 18 * 60, night = 19 * 60 + 30;
  if (minute <= eveningStart) return 0;
  if (minute <= evening) return (minute - eveningStart) / (evening - eveningStart);
  if (minute <= night) return 1 + (minute - evening) / (night - evening);
  return 2;
}

Color _sky(double t) => t <= 1
    ? Color.lerp(const Color(0xFFBFE3F0), const Color(0xFFF6C28B), t)!
    : Color.lerp(const Color(0xFFF6C28B), const Color(0xFF2E3250), t - 1)!;

/// The view out of the tram window, with the furniture in use: wallpaper
/// on the frames, awning, garland, café tables on the square.
class OutsidePainter extends CustomPainter {
  const OutsidePainter(this.light, this.look);
  final double light;
  final SceneLook look;

  @override
  void paint(Canvas canvas, Size s) {
    canvas.drawRect(Offset.zero & s, Paint()..color = _sky(light));
    if (light > 1.2) {
      final star = Paint()..color = Colors.white.withValues(alpha: ((light - 1.2) / .8).clamp(0, 1));
      for (final (x, y) in const [(.1, .15), (.3, .1), (.45, .3), (.62, .12), (.9, .22), (.2, .35)]) {
        canvas.drawCircle(Offset(s.width * x, s.height * y), 2.5, star);
      }
    }
    final dusk = (light / 2).clamp(0.0, 1.0);
    canvas.drawRect(Rect.fromLTWH(0, s.height * .55, s.width, s.height * .45),
        Paint()..color = Color.lerp(const Color(0xFFE8D9C0), const Color(0xFF6E6478), dusk)!);
    // plane tree
    canvas.drawRect(Rect.fromLTWH(s.width * .78, s.height * .25, 40, s.height * .35), Paint()..color = const Color(0xFF8A6A50));
    for (final (dx, dy, r) in const [(0.0, 0.0, 120.0), (-90.0, 40.0, 90.0), (90.0, 40.0, 95.0), (0.0, 70.0, 100.0)]) {
      canvas.drawCircle(Offset(s.width * .78 + 20 + dx, s.height * .2 + dy), r, Paint()..color = const Color(0xFF8FBF7A));
    }
    // café tables on the square
    final top = Paint()..color = Color.lerp(look.table, const Color(0xFF3A3550), dusk * .5)!;
    final leg = Paint()..color = Color.lerp(look.tableAccent, const Color(0xFF3A3550), dusk * .5)!;
    for (final x in [s.width * .5, s.width * .62]) {
      final y = s.height * .6;
      canvas.drawRect(Rect.fromLTWH(x - 4, y, 8, 46), leg);
      canvas.drawOval(Rect.fromCenter(center: Offset(x, y), width: 90, height: 18), top);
      canvas.drawRect(Rect.fromLTWH(x - 22, y + 44, 44, 6), leg);
    }
    // tram window frames in the wallpaper
    final frame = Paint()..color = look.wall;
    final frameEdge = Paint()..color = look.wallAccent;
    canvas.drawRect(Rect.fromLTWH(0, 0, s.width, 26), frame);
    for (var x = 0.0; x <= s.width; x += s.width / 4) {
      canvas.drawRect(Rect.fromLTWH(x - 12, 0, 24, s.height * .7), frame);
      canvas.drawRect(Rect.fromLTWH(x - 3, 0, 6, s.height * .7), frameEdge);
    }
    // awning stripes
    final stripes = [Paint()..color = look.awning, Paint()..color = look.awningAccent];
    for (var k = 0; k < 40; k++) {
      canvas.drawRect(Rect.fromLTWH(k * s.width / 40, 26, s.width / 40 + .5, 18), stripes[k % 2]);
    }
    // scalloped edge, one scallop under each stripe, in the same colours
    for (var k = 0; k < 40; k++) {
      canvas.drawCircle(Offset((k + .5) * s.width / 40, 44), s.width / 80, stripes[k % 2]);
    }
    // garland
    final g = look.garland;
    if (g.isNotEmpty) {
      final string = Paint()
        ..color = const Color(0xFF5A4A40)
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke;
      final path = Path()..moveTo(0, 70);
      for (var k = 0; k < 4; k++) {
        final x0 = k * s.width / 4;
        path.quadraticBezierTo(x0 + s.width / 8, 110, x0 + s.width / 4, 70);
      }
      canvas.drawPath(path, string);
      for (var k = 0; k < 32; k++) {
        final t = (k + .5) / 32;
        final x = t * s.width;
        final local = (t * 4) % 1;
        final y = 70 + 80 * local * (1 - local);
        final p = Paint()..color = g[k % g.length];
        if (look.garlandBulbs) {
          // fairy lights: round bulbs that glow at night
          canvas.drawCircle(Offset(x, y + 4), 5 + 3 * dusk, Paint()..color = p.color.withValues(alpha: .25 + .35 * dusk));
          canvas.drawCircle(Offset(x, y + 4), 4, p);
        } else {
          canvas.drawPath(Path()..moveTo(x - 9, y - 2)..lineTo(x + 9, y - 2)..lineTo(x, y + 16)..close(), p);
        }
      }
    }
  }

  @override
  bool shouldRepaint(OutsidePainter old) => old.light != light || old.look != look;
}

/// The counter front in the counter piece in use, the cloth on top.
class CounterPainter extends CustomPainter {
  const CounterPainter(this.look);
  final SceneLook look;

  @override
  void paint(Canvas canvas, Size s) {
    canvas.drawRect(Offset.zero & s, Paint()..color = look.counter);
    // cloth: plain strip with a pattern in its second colour
    canvas.drawRect(Rect.fromLTWH(0, 0, s.width, 22), Paint()..color = look.cloth);
    final accent = Paint()..color = look.clothAccent.withValues(alpha: .7);
    for (var x = 0.0; x < s.width; x += 22) {
      canvas.drawRect(Rect.fromLTWH(x, 0, 11, 11), accent);
      canvas.drawRect(Rect.fromLTWH(x + 11, 11, 11, 11), accent);
    }
    canvas.drawRect(Rect.fromLTWH(0, 22, s.width, 4), Paint()..color = Theme2.navy);
    final p = Paint()..color = look.counterAccent;
    for (var x = 30.0; x < s.width; x += 120) {
      canvas.drawRRect(RRect.fromLTRBR(x, 50, x + 90, s.height - 20, const Radius.circular(10)), p);
    }
  }

  @override
  bool shouldRepaint(CounterPainter old) => old.look != look;
}
