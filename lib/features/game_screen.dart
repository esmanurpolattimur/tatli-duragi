import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import '../state/game_state.dart';
import 'counter/counter_screen.dart';
import 'hud/hud.dart';
import 'kitchen/kitchen_screen.dart';
import 'street/street_screen.dart';
import 'tutorial/tutorial_state.dart';
import 'kitchen/kitchen_widgets.dart';
import '../app/palette.dart';
import '../state/providers.dart';
import '../app/motion.dart';

/// The HUD on top, the counter or the kitchen below. A ticker drives patience.
class GameScreen extends ConsumerStatefulWidget {
  const GameScreen({super.key});
  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen> with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  Duration _last = Duration.zero;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((elapsed) {
      if (!mounted) return;
      final dt = (elapsed - _last).inMicroseconds / 1e6;
      _last = elapsed;
      // A dialog on top (menu, order slip) or the tutorial freezes time.
      final frozen = ModalRoute.of(context)?.isCurrent == false || ref.read(tutorialProvider) != null;
      ref.read(gameProvider.notifier).tick(dt, frozen: frozen);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _offerTutorial());
  }

  /// Section 14: asked once, on the very first launch.
  Future<void> _offerTutorial() async {
    final store = ref.read(saveStoreProvider);
    if (!mounted || store == null || store.tutorialAsked || store.hasSave) return;
    await store.setTutorialAsked();
    if (!mounted) return;
    final l = AppLocalizations.of(context);
    final yes = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (c) => AlertDialog(
        backgroundColor: Theme2.cream,
        title: Text(l.tutorialAskTitle, style: labelStyle.copyWith(fontSize: 24, color: Theme2.navy)),
        content: SizedBox(width: 460, child: Text(l.tutorialAskBody, style: labelStyle.copyWith(fontWeight: FontWeight.w500))),
        actions: [
          TextButton(key: const ValueKey('tutorialAskNo'), onPressed: () => Navigator.of(c).pop(false), child: Text(l.tutorialAskNo, style: labelStyle)),
          PillButton(key: const ValueKey('tutorialAskYes'), label: l.tutorialAskYes, color: Theme2.good, onPressed: () => Navigator.of(c).pop(true)),
        ],
      ),
    );
    if (yes == true && mounted) ref.read(tutorialProvider.notifier).begin();
  }

  /// The ticker runs only while time moves (shop open, or an order still
  /// being finished after 20:00), so the screen is idle otherwise.
  void _syncTicker(bool running) {
    if (running && !_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    } else if (!running && _ticker.isActive) {
      _ticker.stop();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final room = ref.watch(gameProvider.select((v) => v.room));
    ref.watch(gameProvider.select((v) => v.rev));
    _syncTicker(ref.read(gameProvider.notifier).clockRunning);
    ref.listen(gameProvider.select((v) => v.noticeSeq), (_, _) {
      final n = ref.read(gameProvider).notice;
      if (n == null) return;
      final text = switch (n) {
        GameNotice.boxNoRoom => l.noticeBoxNoRoom,
        GameNotice.boxMissing => l.noticeBoxMissing,
        GameNotice.noBox => l.noticeNoBox,
        GameNotice.cashShort => '',
        GameNotice.streetClosed => l.noticeStreetClosed,
        GameNotice.designBusy => l.noticeDesignBusy,
      };
      if (text.isEmpty) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: Text(text, style: const TextStyle(fontSize: 18)),
          behavior: SnackBarBehavior.floating,
          width: 560,
          duration: const Duration(milliseconds: 2200),
        ));
    });
    return Column(
      children: [
        const Hud(),
        Expanded(
          child: AnimatedSwitcher(
            duration: motion(context, 250),
            child: switch (room) {
              Room.counter => const CounterScreen(key: ValueKey('counter')),
              Room.kitchen => const KitchenScreen(key: ValueKey('kitchen')),
              Room.street => const StreetScreen(key: ValueKey('street')),
            },
          ),
        ),
      ],
    );
  }
}
