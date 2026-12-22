import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/dialogue_text.dart';
import '../../app/palette.dart';
import '../../app/scene_look.dart';
import '../../domain/progression.dart';
import '../../domain/shop.dart';
import '../../l10n/app_localizations.dart';
import '../../state/game_state.dart';
import '../counter/figures.dart';
import '../kitchen/kitchen_widgets.dart';

/// Section 10: a friendship milestone, told by the customer, with what it
/// brings (a fact, their tastes, a gift, a story, a recipe).
class FriendshipScenePanel extends ConsumerWidget {
  const FriendshipScenePanel({super.key, required this.scene});
  final FriendshipScene scene;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final shop = ref.watch(gameProvider).shop;
    final c = shop.content.customers[scene.customerId]!;
    final talk = shop.content.dialogue[c.id];
    final reward = switch (scene.unlock) {
      FriendshipUnlock.info => l.sceneInfoReward,
      FriendshipUnlock.taste => l.sceneTasteReward,
      FriendshipUnlock.gift => l.sceneGiftReward(talk == null ? '' : say(context, talk.giftName)),
      FriendshipUnlock.story => l.sceneStoryReward,
      FriendshipUnlock.recipe => l.sceneRecipeReward(c.specialRecipe == null ? '' : recipeTitle(l, c.specialRecipe!)),
    };
    return Container(
      key: const ValueKey('friendshipScene'),
      width: 760,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Theme2.cream,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: hexColor(c.tint), width: 5),
        boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 20, offset: Offset(0, 6))],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomerFigure(tint: hexColor(c.tint), id: c.id, mood: Mood.happy, size: 170),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(children: [
                  Expanded(child: Text(l.customerName(c.id), style: labelStyle.copyWith(fontSize: 24, color: Theme2.cherry))),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: Theme2.cherry, borderRadius: BorderRadius.circular(14)),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.favorite_rounded, color: Colors.white, size: 18),
                      const SizedBox(width: 4),
                      Text(l.sceneFriendship(friendshipThresholds[scene.unlock]!), style: labelStyle.copyWith(fontSize: 18, color: Colors.white)),
                    ]),
                  ),
                ]),
                Text(l.sceneTitle(scene.unlock.name), key: const ValueKey('sceneTitle'), style: labelStyle.copyWith(fontSize: 19, color: Theme2.navy)),
                const SizedBox(height: 10),
                Text(talk == null ? '' : say(context, talk.scenes[scene.unlock]!), key: const ValueKey('sceneText'), style: labelStyle.copyWith(fontSize: 19, fontWeight: FontWeight.w500)),
                const SizedBox(height: 12),
                Row(children: [
                  Icon(scene.unlock == FriendshipUnlock.gift ? Icons.card_giftcard_rounded : Icons.auto_awesome_rounded, color: Theme2.good),
                  const SizedBox(width: 6),
                  Expanded(child: Text(reward, key: const ValueKey('sceneReward'), style: labelStyle.copyWith(fontSize: 18, color: Theme2.good))),
                ]),
                const SizedBox(height: 14),
                Align(
                  alignment: Alignment.centerRight,
                  child: PillButton(key: const ValueKey('sceneOk'), label: l.ok, color: Theme2.good, onPressed: ref.read(gameProvider.notifier).dismissScene),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
