import 'dart:io';

import 'package:tatli_duragi/data/content_parser.dart';
import 'package:tatli_duragi/domain/content.dart';

/// Loads the real game content from assets/data (tests run from the project root).
Content loadContent() => parseContent(
      ingredientsJson: File('assets/data/ingredients.json').readAsStringSync(),
      recipesJson: File('assets/data/recipes.json').readAsStringSync(),
      customersJson: File('assets/data/customers.json').readAsStringSync(),
      furnitureJson: File('assets/data/furniture.json').readAsStringSync(),
      dialogueJson: File('assets/data/dialogue.json').readAsStringSync(),
    );
