import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/models.dart';
import '../domain/shop.dart';
import '../state/game_state.dart';
import '../state/kitchen_state.dart';
import '../state/providers.dart';
import '../state/settings.dart';
import 'audio.dart';

/// Turns what happens in the game into sounds, so game code stays quiet.
/// Also unlocks sound on the first touch (web rule, section 15).
class SoundDirector extends ConsumerStatefulWidget {
  const SoundDirector({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<SoundDirector> createState() => _SoundDirectorState();
}

class _SoundDirectorState extends ConsumerState<SoundDirector> {
  // last seen game facts
  Object? _order;
  bool _boxClosed = false;
  ShopPhase _phase = ShopPhase.closed;
  int? _levelUp;
  int _money = 0;
  // last seen kitchen facts
  bool _cupboard = false;
  int _decors = 0, _strokes = 0;
  bool _hasDessert = false;

  GameAudio get _audio => ref.read(audioProvider);

  @override
  void initState() {
    super.initState();
    final shop = ref.read(gameProvider).shop;
    _remember(shop);
    final s = ref.read(settingsProvider);
    _audio.setVolumes(music: s.musicVolume, sfx: s.sfxVolume);
  }

  void _remember(Shop shop) {
    _order = shop.order;
    _boxClosed = shop.box?.closed ?? false;
    _phase = shop.phase;
    _levelUp = shop.pendingLevelUp;
    _money = shop.money;
  }

  void _onGame(Shop shop) {
    final a = _audio;
    if (shop.order != null && !identical(shop.order, _order)) a.play(Sfx.doorbell);
    if ((shop.box?.closed ?? false) && !_boxClosed) a.play(Sfx.lid);
    if (shop.phase == ShopPhase.feedback && _phase != ShopPhase.feedback) {
      a.play(shop.method == PaymentMethod.card ? Sfx.card : Sfx.coin);
    } else if (shop.phase == ShopPhase.closed && shop.money < _money) {
      a.play(Sfx.coin); // bought something on the street
    }
    if (shop.pendingLevelUp != null && shop.pendingLevelUp != _levelUp) a.play(Sfx.level);
    _remember(shop);
  }

  void _onKitchen(KitchenState k) {
    final a = _audio;
    final d = k.dessert;
    if (k.cupboardOpen && !_cupboard) a.play(Sfx.cupboard);
    if (d != null && (!_hasDessert || d.decors.length > _decors)) a.play(Sfx.drop);
    if (d != null && d.strokes.length > _strokes) {
      final slot = ref.read(contentProvider).ingredients[d.strokes.last.id]?.slot;
      a.play(slot == Slot.syrup ? Sfx.sauce : Sfx.sprinkle);
    }
    _cupboard = k.cupboardOpen;
    _hasDessert = d != null;
    _decors = d?.decors.length ?? 0;
    _strokes = d?.strokes.length ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(gameProvider, (_, v) => _onGame(v.shop));
    ref.listen(kitchenProvider, (_, k) => _onKitchen(k));
    ref.listen(settingsProvider, (_, s) => _audio.setVolumes(music: s.musicVolume, sfx: s.sfxVolume));
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _audio.unlock(),
      child: widget.child,
    );
  }
}
