import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'app/art.dart';
import 'app/audio.dart';
import 'data/content_parser.dart';
import 'data/save_store.dart';
import 'state/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final content = parseContent(
    ingredientsJson: await rootBundle.loadString('assets/data/ingredients.json'),
    recipesJson: await rootBundle.loadString('assets/data/recipes.json'),
    customersJson: await rootBundle.loadString('assets/data/customers.json'),
    furnitureJson: await rootBundle.loadString('assets/data/furniture.json'),
    dialogueJson: await rootBundle.loadString('assets/data/dialogue.json'),
  );
  final store = await SaveStore.open();
  runApp(ProviderScope(
    overrides: [
      contentProvider.overrideWithValue(content),
      saveStoreProvider.overrideWithValue(store),
      audioProvider.overrideWithValue(PlayerAudio()),
    ],
    child: const TatliDuragiApp(),
  ));
  // Drawn art arrives in the background; placeholders show until then.
  ArtCatalog.instance.loadAll(rootBundle);
}
