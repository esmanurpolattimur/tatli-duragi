import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/save_store.dart';
import '../domain/content.dart';
import '../domain/save_data.dart';

/// Game content, loaded once in `main` and injected with an override.
final contentProvider = Provider<Content>((ref) => throw UnimplementedError('contentProvider must be overridden'));

/// Device storage; null means nothing is persisted (most tests).
final saveStoreProvider = Provider<SaveStore?>((ref) => null);

/// The progress the game starts from: the stored save, or a new game.
final initialSaveProvider = Provider<SaveData>((ref) {
  final content = ref.watch(contentProvider);
  return ref.watch(saveStoreProvider)?.load(content) ?? SaveData.fresh(content);
});

/// Ingredients the player owns. Kept apart from the game state so the
/// kitchen can depend on it while the game state talks to the kitchen.
/// The game sets it when a save is loaded; the shop (stage 5) will add to it.
class OwnedIngredients extends Notifier<Set<String>> {
  @override
  Set<String> build() => {...ref.watch(initialSaveProvider).ownedIngredients};

  void set(Set<String> ids) => state = {...ids};
}

final ownedIngredientsProvider = NotifierProvider<OwnedIngredients, Set<String>>(OwnedIngredients.new);
